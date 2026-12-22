import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pocketbase/pocketbase.dart';
import '../constants/app_constants.dart';
import '../models/chore.dart';
import '../models/chore_snapshot.dart';
import '../models/due_state.dart';
import '../models/pending_completion.dart';
import '../services/chore_service.dart';
import '../services/offline_store.dart';
import '../services/pocketbase_service.dart';
import '../utils/calendar.dart';
import '../utils/connection.dart';

/// Photos are too large to keep on the device, so they need a connection.
class PhotoNeedsConnection implements Exception {
  const PhotoNeedsConnection();
}

class CompletionResult {
  const CompletionResult(this.logId, {required this.isQueued});

  final String logId;

  /// Saved on this device, and sent once the server can be reached.
  final bool isQueued;
}

class ChoreProvider extends ChangeNotifier {
  ChoreProvider(this._choreService);

  static const _requestTimeout = Duration(seconds: 20);
  static const _realtimeDebounce = Duration(milliseconds: 400);
  static const _retryDelay = Duration(seconds: 30);

  final ChoreService _choreService;

  List<Chore> _chores = [];
  Map<String, DateTime> _serverCompletions = {};
  List<PendingCompletion> _pending = [];
  int _rejectedCompletions = 0;
  bool _hasLoaded = false;
  Object? _error;
  int _dataVersion = 0;

  OfflineStore? _store;
  String _currentUserId = '';
  // Incremented by [reset] so results of an earlier session are discarded.
  int _session = 0;
  Future<void>? _activeRefresh;
  bool _refreshQueued = false;
  Timer? _realtimeTimer;
  Timer? _retryTimer;
  UnsubscribeFunc? _unsubscribeChores;
  UnsubscribeFunc? _unsubscribeLogs;

  /// False until there is something to show, from the server or the device.
  bool get hasLoaded => _hasLoaded;

  /// Why the last refresh failed, or null when the list is up to date.
  Object? get error => _error;

  /// Changes whenever new chore data was loaded.
  int get dataVersion => _dataVersion;

  /// Completions that still have to be sent.
  int get pendingCount => _pending.length;

  /// Number of offline completions the server refused, for example because the
  /// chore was deleted. Reading it resets the count.
  int takeRejectedCompletions() {
    final count = _rejectedCompletions;
    _rejectedCompletions = 0;
    return count;
  }

  /// Latest completion per chore, including the ones not sent yet.
  Map<String, DateTime> get completions =>
      _completions ??= Map.unmodifiable(_mergeCompletions());
  Map<String, DateTime>? _completions;

  Map<String, DateTime> _mergeCompletions() {
    final result = {..._serverCompletions};
    for (final item in _pending) {
      final known = result[item.choreId];
      if (known == null || known.isBefore(item.completedAt)) {
        result[item.choreId] = item.completedAt;
      }
    }
    return result;
  }

  /// Chores to do in the current season. Finished one-off chores are left out.
  List<Chore> get chores {
    final season = seasonOf(DateTime.now());
    final done = completions;
    return _chores
        .where((c) => c.oneOff ? !done.containsKey(c.id) : c.isInSeason(season))
        .toList();
  }

  /// Chores that are paused until their season starts.
  List<Chore> get outOfSeasonChores {
    final season = seasonOf(DateTime.now());
    return _chores.where((c) => !c.oneOff && !c.isInSeason(season)).toList();
  }

  Chore? choreById(String id) {
    for (final chore in _chores) {
      if (chore.id == id) return chore;
    }
    return null;
  }

  ChoreStatus status(Chore chore) => choreStatus(chore, completions[chore.id]);

  /// Shows the chores saved on this device, so the app is useful right away
  /// and without a connection.
  Future<void> openOffline(String userId) async {
    final session = _session;
    _currentUserId = userId;
    final store = _store = OfflineStore(
      serverUrl: PocketBaseService().client.baseURL,
      userId: userId,
    );
    final pending = await store.loadPending();
    final json = await store.loadSnapshot();
    if (session != _session) return;
    _pending = pending;
    _completions = null;
    if (json != null && !_hasLoaded) {
      try {
        _show(ChoreSnapshot.fromJson(json));
      } catch (_) {
        // Written by another app version. The server has the real data.
      }
    }
    notifyListeners();
  }

  Future<void> initRealtime(String userId) async {
    _currentUserId = userId;
    final session = _session;
    await _cancelSubscriptions();
    final pb = PocketBaseService().client;
    final chores = await pb
        .collection(Collections.chores)
        .subscribe('*', _onRealtimeEvent);
    final logs = await pb
        .collection(Collections.choreLogs)
        .subscribe('*', _onRealtimeEvent);
    if (session != _session) {
      // Signed out while subscribing.
      await chores();
      await logs();
      return;
    }
    _unsubscribeChores = chores;
    _unsubscribeLogs = logs;
  }

  // One completion triggers several events, so wait for them to settle.
  void _onRealtimeEvent(RecordSubscriptionEvent event) {
    _realtimeTimer?.cancel();
    _realtimeTimer = Timer(_realtimeDebounce, () => refresh(_currentUserId));
  }

  Future<void> _cancelSubscriptions() async {
    final unsubscribe = [_unsubscribeChores, _unsubscribeLogs];
    _unsubscribeChores = null;
    _unsubscribeLogs = null;
    for (final cancel in unsubscribe) {
      try {
        await cancel?.call();
      } catch (_) {
        // The server may already be unreachable or the session gone.
      }
    }
  }

  /// Forgets all data of the signed-in user. Call when signing out or
  /// switching houses.
  void reset() {
    _session++;
    _realtimeTimer?.cancel();
    _retryTimer?.cancel();
    unawaited(_cancelSubscriptions());
    unawaited(_store?.clearSnapshot());
    _store = null;
    _chores = [];
    _serverCompletions = {};
    _pending = [];
    _completions = null;
    _rejectedCompletions = 0;
    _hasLoaded = false;
    _error = null;
    _currentUserId = '';
  }

  @override
  void dispose() {
    _session++;
    _realtimeTimer?.cancel();
    _retryTimer?.cancel();
    unawaited(_cancelSubscriptions());
    super.dispose();
  }

  /// Reloads the chores. Calls during a running refresh are combined into one
  /// follow-up refresh, so no change is missed.
  Future<void> refresh(String currentUserId) {
    _currentUserId = currentUserId;
    final running = _activeRefresh;
    if (running != null) {
      _refreshQueued = true;
      return running;
    }
    return _activeRefresh = _refreshUntilCurrent().whenComplete(
      () => _activeRefresh = null,
    );
  }

  Future<void> _refreshUntilCurrent() async {
    do {
      _refreshQueued = false;
      await _load();
    } while (_refreshQueued);
  }

  Future<void> _load() async {
    final session = _session;
    _retryTimer?.cancel();

    try {
      await _sendPending(session);
      final snapshot = await _choreService.fetchSnapshot().timeout(
        _requestTimeout,
      );
      if (session != _session) return;
      _show(snapshot);
      _error = null;
      unawaited(_store?.saveSnapshot(snapshot.toJson()));
    } catch (e) {
      if (session != _session) return;
      _error = e;
      if (isConnectionError(e)) {
        _retryTimer = Timer(_retryDelay, () => refresh(_currentUserId));
      }
    }
    notifyListeners();
  }

  void _show(ChoreSnapshot snapshot) {
    _serverCompletions = snapshot.completions;
    _completions = null;
    _chores = [...snapshot.chores]..sort(_compare);
    _hasLoaded = true;
    _dataVersion++;
  }

  // Own chores first, then what is late or never done, then by day.
  int _compare(Chore a, Chore b) {
    final aIsMine = a.activeAssigneeId == _currentUserId;
    final bIsMine = b.activeAssigneeId == _currentUserId;
    if (aIsMine != bIsMine) return aIsMine ? -1 : 1;
    final aDue = status(a).due;
    final bDue = status(b).due;
    if (aDue == null || bDue == null) {
      if (aDue == null && bDue == null) return a.title.compareTo(b.title);
      return aDue == null ? -1 : 1;
    }
    final byDay = aDue.compareTo(bDue);
    return byDay != 0 ? byDay : a.title.compareTo(b.title);
  }

  Future<void> _sendPending(int session) async {
    for (final item in [..._pending]) {
      try {
        await _choreService.sendCompletion(item).timeout(_requestTimeout);
      } on ClientException catch (e) {
        if (isConnectionError(e) ||
            e.statusCode == 401 ||
            e.statusCode == 429) {
          rethrow;
        }
        if (session == _session) _rejectedCompletions++;
      }
      if (session != _session) return;
      await _setPending([..._pending]..removeWhere((p) => p.id == item.id));
    }
  }

  Future<void> _setPending(List<PendingCompletion> pending) async {
    _pending = pending;
    _completions = null;
    await _store?.savePending(pending);
  }

  static String _newId() {
    const alphabet = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final random = Random.secure();
    return String.fromCharCodes([
      for (var i = 0; i < 15; i++)
        alphabet.codeUnitAt(random.nextInt(alphabet.length)),
    ]);
  }

  /// [completedBy] defaults to [currentUserId] but can be any user ID
  /// when marking a chore done on behalf of someone else.
  ///
  /// Without a connection the completion is kept on the device and sent later.
  Future<CompletionResult> completeChore(
    String choreId,
    String currentUserId, {
    String? completedBy,
    XFile? photoBefore,
    XFile? photoAfter,
    String notes = '',
  }) async {
    final completion = PendingCompletion(
      id: _newId(),
      choreId: choreId,
      completedBy: completedBy ?? currentUserId,
      completedAt: DateTime.now(),
      notes: notes,
    );
    final hasPhotos = photoBefore != null || photoAfter != null;

    try {
      final request = _choreService.sendCompletion(
        completion,
        photoBefore: photoBefore,
        photoAfter: photoAfter,
      );
      await (hasPhotos ? request : request.timeout(_requestTimeout));
    } catch (e) {
      if (!isConnectionError(e)) rethrow;
      if (hasPhotos) throw const PhotoNeedsConnection();
      await _setPending([..._pending, completion]);
      _dataVersion++;
      _error = e;
      _retryTimer?.cancel();
      _retryTimer = Timer(_retryDelay, () => refresh(_currentUserId));
      notifyListeners();
      return CompletionResult(completion.id, isQueued: true);
    }
    await refresh(currentUserId);
    return CompletionResult(completion.id, isQueued: false);
  }

  /// Removes a completion again. The server puts the chore back as it was.
  Future<void> undoCompletion(String logId, String currentUserId) async {
    if (_pending.any((item) => item.id == logId)) {
      await _setPending([..._pending]..removeWhere((p) => p.id == logId));
      _dataVersion++;
      notifyListeners();
      return;
    }
    await _choreService.deleteLog(logId);
    await refresh(currentUserId);
  }

  /// Puts a chore off until [day], or ends the snooze when null.
  Future<void> snoozeChore(
    String choreId,
    DateTime? day,
    String currentUserId,
  ) async {
    await _choreService.snoozeChore(choreId, day);
    await refresh(currentUserId);
  }

  Future<void> deleteChore(String choreId, String currentUserId) async {
    await _choreService.deleteChore(choreId);
    await refresh(currentUserId);
  }
}

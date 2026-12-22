import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pocketbase/pocketbase.dart';
import '../constants/app_constants.dart';
import '../models/chore.dart';
import '../models/due_state.dart';
import '../services/chore_service.dart';
import '../services/pocketbase_service.dart';

class ChoreProvider extends ChangeNotifier {
  ChoreProvider(this._choreService);

  static const _requestTimeout = Duration(seconds: 20);
  static const _realtimeDebounce = Duration(milliseconds: 400);

  final ChoreService _choreService;

  List<Chore> _chores = [];
  Map<String, DateTime> _dueDates = {};
  Map<String, DateTime> _maxDueDates = {};
  bool _hasLoaded = false;
  Object? _error;
  int _dataVersion = 0;

  String _currentUserId = '';
  // Incremented by [reset] so results of an earlier session are discarded.
  int _session = 0;
  Future<void>? _activeRefresh;
  bool _refreshQueued = false;
  Timer? _realtimeTimer;
  UnsubscribeFunc? _unsubscribeChores;
  UnsubscribeFunc? _unsubscribeLogs;

  /// False until the first successful load, so later refreshes can keep
  /// showing the current list.
  bool get hasLoaded => _hasLoaded;
  Object? get error => _error;

  /// Changes whenever new chore data was loaded.
  int get dataVersion => _dataVersion;

  /// Chores that apply in the current season.
  List<Chore> get chores =>
      _chores.where((c) => c.isInSeason(currentSeason())).toList();

  /// Chores that are paused until their season starts.
  List<Chore> get outOfSeasonChores =>
      _chores.where((c) => !c.isInSeason(currentSeason())).toList();

  Chore? choreById(String id) {
    for (final chore in _chores) {
      if (chore.id == id) return chore;
    }
    return null;
  }

  /// Null when the chore was never completed.
  DateTime? dueDate(String choreId) => _dueDates[choreId];
  DateTime? maxDueDate(String choreId) => _maxDueDates[choreId];
  Map<String, DateTime> get dueDates => Map.unmodifiable(_dueDates);
  Map<String, DateTime> get maxDueDates => Map.unmodifiable(_maxDueDates);

  DueState dueState(String choreId) =>
      dueStateFor(_dueDates[choreId], _maxDueDates[choreId]);

  static String currentSeason() {
    final month = DateTime.now().month;
    if (month >= 3 && month <= 5) return 'Spring';
    if (month >= 6 && month <= 8) return 'Summer';
    if (month >= 9 && month <= 11) return 'Autumn';
    return 'Winter';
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
    unawaited(_cancelSubscriptions());
    _chores = [];
    _dueDates = {};
    _maxDueDates = {};
    _hasLoaded = false;
    _error = null;
    _currentUserId = '';
  }

  @override
  void dispose() {
    _session++;
    _realtimeTimer?.cancel();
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
    final userId = _currentUserId;

    try {
      final chores = await _choreService.fetchChores().timeout(_requestTimeout);
      final completions = await _choreService.fetchLatestCompletions().timeout(
        _requestTimeout,
      );
      if (session != _session) return;

      final dueDates = <String, DateTime>{};
      final maxDueDates = <String, DateTime>{};
      final activeSeason = currentSeason();

      for (final chore in chores) {
        final completed = completions[chore.id];
        if (completed == null) continue;
        dueDates[chore.id] = chore.nextDueDate(completed, activeSeason);
        maxDueDates[chore.id] = chore.maxDueDate(completed);
      }

      // Own chores first, then never completed, then by due date.
      chores.sort((a, b) {
        final aIsMine = a.activeAssigneeId == userId;
        final bIsMine = b.activeAssigneeId == userId;
        if (aIsMine != bIsMine) return aIsMine ? -1 : 1;
        final aDue = dueDates[a.id];
        final bDue = dueDates[b.id];
        if (aDue == null || bDue == null) {
          if (aDue == null && bDue == null) return a.title.compareTo(b.title);
          return aDue == null ? -1 : 1;
        }
        return aDue.compareTo(bDue);
      });

      _chores = chores;
      _dueDates = dueDates;
      _maxDueDates = maxDueDates;
      _hasLoaded = true;
      _error = null;
      _dataVersion++;
    } catch (e) {
      if (session != _session) return;
      _error = e;
    }
    notifyListeners();
  }

  /// [completedBy] defaults to [currentUserId] but can be any user ID
  /// when marking a chore done on behalf of someone else.
  /// Returns the log ID, which [undoCompletion] accepts.
  Future<String> completeChore(
    String choreId,
    String currentUserId, {
    String? completedBy,
    XFile? photoBefore,
    XFile? photoAfter,
    String notes = '',
  }) async {
    final logId = await _choreService.completeChore(
      choreId,
      completedBy: completedBy ?? currentUserId,
      photoBefore: photoBefore,
      photoAfter: photoAfter,
      notes: notes,
      clearOneTimeAssignee: choreById(choreId)?.hasOneTimeOverride ?? true,
    );
    await refresh(currentUserId);
    return logId;
  }

  /// Removes a completion again. [chore] is the chore as it was before, so a
  /// one-time assignee can be put back.
  Future<void> undoCompletion(
    String logId,
    Chore chore,
    String currentUserId, {
    required bool canEditChore,
  }) async {
    await _choreService.deleteLog(logId);
    final oneTime = chore.onetimeOnlyAssignee;
    if (oneTime != null && canEditChore) {
      await _choreService.updateChore(chore.id, {
        'onetimeonly_assignee': oneTime.id,
      });
    }
    await refresh(currentUserId);
  }

  Future<void> deleteChore(String choreId, String currentUserId) async {
    await _choreService.deleteChore(choreId);
    await refresh(currentUserId);
  }
}

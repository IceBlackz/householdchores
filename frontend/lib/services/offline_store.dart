import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/pending_completion.dart';

/// Keeps the last known chores and unsent completions on the device, separate
/// for every server and user.
class OfflineStore {
  OfflineStore({required String serverUrl, required String userId})
    : _snapshotKey = 'offline.snapshot:$serverUrl:$userId',
      _pendingKey = 'offline.pending:$serverUrl:$userId';

  final String _snapshotKey;
  final String _pendingKey;

  Future<Map<String, dynamic>?> loadSnapshot() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_snapshotKey);
    if (json == null) return null;
    try {
      return jsonDecode(json) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveSnapshot(Map<String, dynamic> snapshot) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_snapshotKey, jsonEncode(snapshot));
  }

  /// Removes the readable copy of the household data. Unsent completions stay,
  /// and are sent after the next login.
  Future<void> clearSnapshot() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_snapshotKey);
  }

  Future<List<PendingCompletion>> loadPending() async {
    final prefs = await SharedPreferences.getInstance();
    final result = <PendingCompletion>[];
    for (final json in prefs.getStringList(_pendingKey) ?? const <String>[]) {
      try {
        result.add(
          PendingCompletion.fromJson(jsonDecode(json) as Map<String, dynamic>),
        );
      } catch (_) {
        // Skip a damaged entry instead of blocking the rest.
      }
    }
    return result;
  }

  Future<void> savePending(List<PendingCompletion> pending) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_pendingKey, [
      for (final item in pending) jsonEncode(item.toJson()),
    ]);
  }
}

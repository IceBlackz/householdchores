import 'dart:convert';
import 'package:pocketbase/pocketbase.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import '../models/home_assistant_settings.dart';
import '../models/notification_settings.dart';
import '../utils/connection.dart';
import 'pocketbase_service.dart';

class SettingsService {
  RecordService get _settings =>
      PocketBaseService().client.collection(Collections.appSettings);

  Future<RecordModel?> _find(String key) async {
    final records = await _settings.getList(
      perPage: 1,
      skipTotal: true,
      filter: 'key="$key"',
    );
    return records.items.firstOrNull;
  }

  Future<Map<String, dynamic>> _read(String key) async {
    final value = (await _find(key))?.data['value'];
    return value is Map<String, dynamic> ? value : const {};
  }

  Future<void> _write(String key, Map<String, dynamic> value) async {
    final record = await _find(key);
    final body = {'key': key, 'value': value};
    await (record == null
        ? _settings.create(body: body)
        : _settings.update(record.id, body: body));
  }

  /// Falls back to the last known settings without a connection, so reminders
  /// of chores completed offline can still be removed.
  Future<NotificationSettings> fetchNotificationSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final cacheKey = 'offline.settings:${PocketBaseService().client.baseURL}';
    try {
      final value = await _read(
        NotificationSettings.settingsKey,
      ).timeout(const Duration(seconds: 10));
      await prefs.setString(cacheKey, jsonEncode(value));
      return NotificationSettings.fromMap(value);
    } catch (e) {
      final cached = prefs.getString(cacheKey);
      if (!isConnectionError(e) || cached == null) rethrow;
      return NotificationSettings.fromMap(
        jsonDecode(cached) as Map<String, dynamic>,
      );
    }
  }

  Future<void> saveNotificationSettings(NotificationSettings settings) =>
      _write(NotificationSettings.settingsKey, settings.toMap());

  Future<HomeAssistantSettings> fetchHomeAssistantSettings() async =>
      HomeAssistantSettings.fromMap(
        await _read(HomeAssistantSettings.settingsKey),
      );

  Future<void> saveHomeAssistantSettings(HomeAssistantSettings settings) =>
      _write(HomeAssistantSettings.settingsKey, settings.toMap());
}

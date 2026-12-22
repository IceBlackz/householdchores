import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../l10n/app_localizations.dart';
import '../models/notification_settings.dart';
import 'reminder_planner.dart';

@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) {
  // Actions open the app, so they arrive through the foreground callback or
  // the launch details. The plugin still requires this handler.
}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const _channelId = 'householdchores_due';
  static const _completeActionId = 'complete';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final StreamController<String> _completeActions =
      StreamController<String>.broadcast();

  Future<void>? _initialization;
  // Scheduling runs one at a time; overlapping runs would cancel each other.
  Future<void> _queue = Future.value();
  String? _pendingChoreId;

  /// Chore IDs whose "Complete" button was tapped while the app was running.
  Stream<String> get completeActions => _completeActions.stream;

  bool get _supportsLocalNotifications {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
  }

  Future<void> initialize(AppLocalizations l10n) {
    if (!_supportsLocalNotifications) return Future.value();
    return _initialization ??= _initialize(l10n);
  }

  Future<void> _initialize(AppLocalizations l10n) async {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(_deviceLocation());

    final darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
      notificationCategories: [
        DarwinNotificationCategory(
          'chore_actions',
          actions: [
            DarwinNotificationAction.plain(
              _completeActionId,
              l10n.complete,
              options: {DarwinNotificationActionOption.foreground},
            ),
          ],
        ),
      ],
    );

    await _plugin.initialize(
      settings: InitializationSettings(
        android: const AndroidInitializationSettings('ic_notification'),
        iOS: darwin,
        macOS: darwin,
      ),
      onDidReceiveNotificationResponse: _handleResponse,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );

    // When the button starts the app, the tap is only in the launch details.
    final launch = await _plugin.getNotificationAppLaunchDetails();
    final response = launch?.notificationResponse;
    if (launch?.didNotificationLaunchApp == true &&
        response?.actionId == _completeActionId) {
      _pendingChoreId = _choreIdFromPayload(response?.payload);
    }
  }

  Future<void> _requestPermission() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
    await _plugin
        .resolvePlatformSpecificImplementation<
          MacOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  /// The chore whose "Complete" button started the app, if any.
  String? takePendingCompleteAction() {
    final choreId = _pendingChoreId;
    _pendingChoreId = null;
    return choreId;
  }

  /// Replaces all scheduled reminders with [reminders].
  Future<void> schedule(
    List<PlannedReminder> reminders, {
    required NotificationSettings settings,
    required AppLocalizations l10n,
  }) {
    if (!_supportsLocalNotifications) return Future.value();
    return _enqueue(() async {
      await initialize(l10n);
      await _plugin.cancelAllPendingNotifications();
      if (!settings.mobileNotificationsEnabled) return;

      await _requestPermission();
      for (final reminder in reminders) {
        await _plugin.zonedSchedule(
          id: reminder.id,
          title: reminder.title,
          body: reminder.body,
          scheduledDate: tz.TZDateTime.from(reminder.at, tz.local),
          notificationDetails: _details(settings, l10n),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: reminder.repeatsDaily
              ? DateTimeComponents.time
              : null,
          payload: 'chore:${reminder.choreId}',
        );
      }
    });
  }

  /// Removes scheduled and visible reminders, for example after signing out.
  Future<void> cancelAll(AppLocalizations l10n) {
    if (!_supportsLocalNotifications) return Future.value();
    return _enqueue(() async {
      await initialize(l10n);
      await _plugin.cancelAll();
    });
  }

  Future<void> _enqueue(Future<void> Function() task) {
    return _queue = _queue.catchError((Object _) {}).then((_) => task());
  }

  NotificationDetails _details(
    NotificationSettings settings,
    AppLocalizations l10n,
  ) {
    final darwin = DarwinNotificationDetails(
      categoryIdentifier: settings.actionButtonsEnabled
          ? 'chore_actions'
          : null,
    );
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        l10n.reminderChannelName,
        channelDescription: l10n.reminderChannelDescription,
        importance: Importance.high,
        priority: Priority.high,
        actions: settings.actionButtonsEnabled
            ? [
                AndroidNotificationAction(
                  _completeActionId,
                  l10n.complete,
                  showsUserInterface: true,
                ),
              ]
            : null,
      ),
      iOS: darwin,
      macOS: darwin,
    );
  }

  void _handleResponse(NotificationResponse response) {
    if (response.actionId != _completeActionId) return;
    final choreId = _choreIdFromPayload(response.payload);
    if (choreId == null) return;
    if (_completeActions.hasListener) {
      _completeActions.add(choreId);
    } else {
      _pendingChoreId = choreId;
    }
  }

  static String? _choreIdFromPayload(String? payload) {
    if (payload == null || !payload.startsWith('chore:')) return null;
    return payload.substring('chore:'.length);
  }

  /// Finds a time zone with the same offsets as the device through the year.
  /// Dart does not expose the zone name, and daily reminders in UTC would move
  /// by an hour when daylight saving time changes.
  static tz.Location _deviceLocation() {
    final year = DateTime.now().year;
    final probes = [
      for (var month = 1; month <= 12; month++)
        for (final day in const [1, 15]) DateTime.utc(year, month, day),
    ];
    final offsets = [
      for (final probe in probes) probe.toLocal().timeZoneOffset.inMilliseconds,
    ];
    for (final location in tz.timeZoneDatabase.locations.values) {
      var matches = true;
      for (var i = 0; i < probes.length && matches; i++) {
        final zoned = tz.TZDateTime.from(probes[i], location);
        matches = zoned.timeZoneOffset.inMilliseconds == offsets[i];
      }
      if (matches) return location;
    }
    return tz.UTC;
  }
}

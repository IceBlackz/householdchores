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

enum ReminderActionType { complete, snooze }

class ReminderAction {
  const ReminderAction(this.type, this.choreId);

  final ReminderActionType type;
  final String choreId;
}

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const _channelId = 'householdchores_due';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final StreamController<ReminderAction> _actions =
      StreamController<ReminderAction>.broadcast();

  Future<void>? _initialization;
  // Scheduling runs one at a time; overlapping runs would cancel each other.
  Future<void> _queue = Future.value();
  ReminderAction? _pendingAction;

  /// Reminder buttons tapped while the app was running.
  Stream<ReminderAction> get actions => _actions.stream;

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
            for (final (type, label) in _buttons(l10n))
              DarwinNotificationAction.plain(
                type.name,
                label,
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
    if (launch?.didNotificationLaunchApp == true && response != null) {
      _pendingAction = _parse(response);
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

  /// The reminder button that started the app, if any.
  ReminderAction? takePendingAction() {
    final action = _pendingAction;
    _pendingAction = null;
    return action;
  }

  static List<(ReminderActionType, String)> _buttons(AppLocalizations l10n) => [
    (ReminderActionType.complete, l10n.complete),
    (ReminderActionType.snooze, l10n.notToday),
  ];

  /// Replaces all scheduled reminders with [reminders].
  Future<void> schedule(
    List<PlannedReminder> reminders, {
    required NotificationSettings settings,
    required AppLocalizations l10n,
  }) {
    if (!_supportsLocalNotifications) return Future.value();
    return _enqueue(() async {
      await initialize(l10n);
      if (!settings.mobileNotificationsEnabled) {
        await _plugin.cancelAllPendingNotifications();
        return;
      }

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

      // Remove outdated reminders last. Android can stop the app at any time,
      // and cancelling everything first could then leave no reminders at all.
      final planned = {for (final reminder in reminders) reminder.id};
      for (final pending in await _plugin.pendingNotificationRequests()) {
        if (!planned.contains(pending.id)) await _plugin.cancel(id: pending.id);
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
                for (final (type, label) in _buttons(l10n))
                  AndroidNotificationAction(
                    type.name,
                    label,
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
    final action = _parse(response);
    if (action == null) return;
    if (_actions.hasListener) {
      _actions.add(action);
    } else {
      _pendingAction = action;
    }
  }

  static ReminderAction? _parse(NotificationResponse response) {
    final type = ReminderActionType.values.asNameMap()[response.actionId];
    final payload = response.payload;
    if (type == null || payload == null || !payload.startsWith('chore:')) {
      return null;
    }
    return ReminderAction(type, payload.substring('chore:'.length));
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

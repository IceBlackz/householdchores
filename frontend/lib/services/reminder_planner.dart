import '../l10n/app_localizations.dart';
import '../models/chore.dart';
import '../models/due_state.dart';
import '../models/notification_settings.dart';
import '../utils/calendar.dart';

class PlannedReminder {
  const PlannedReminder({
    required this.id,
    required this.choreId,
    required this.at,
    required this.title,
    required this.body,
    this.repeatsDaily = false,
  });

  final int id;
  final String choreId;
  final DateTime at;
  final String title;
  final String body;
  final bool repeatsDaily;
}

/// Decides which reminders to schedule. Kept free of plugins so it can be
/// tested.
class ReminderPlanner {
  const ReminderPlanner({
    required this.settings,
    required this.l10n,
    required this.currentUserId,
  });

  /// iOS keeps at most 64 pending notifications per app.
  static const maxReminders = 60;

  /// How far ahead reminders are planned if the app is not opened.
  static const horizonDays = 30;

  /// Reminders for a chore that becomes due later: the due day and the two
  /// days after it.
  static const _upcomingDays = 3;

  final NotificationSettings settings;
  final AppLocalizations l10n;
  final String currentUserId;

  List<PlannedReminder> plan({
    required List<Chore> chores,
    required Map<String, DateTime> completions,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    final reminders = <PlannedReminder>[];

    for (final chore in chores) {
      if (settings.notifyOnlyMine && chore.activeAssigneeId != currentUserId) {
        continue;
      }

      final completed = completions[chore.id];
      final status = choreStatus(chore, completed, now: current);

      // Already late or never done: repeat every day until it is completed.
      if (status.needsAttention && status.state != DueState.dueToday) {
        final at = _nextReminderAfter(current);
        final reminder = _build(chore, completed, at, 0, repeatsDaily: true);
        if (reminder != null) reminders.add(reminder);
        continue;
      }

      // Otherwise plan ahead, so reminders arrive without opening the app.
      final due = status.due;
      if (due == null || daysBetween(current, due) > horizonDays) continue;
      for (var i = 0; i < _upcomingDays; i++) {
        final at = _reminderOn(addDays(dateOnly(due), i));
        if (!at.isAfter(current)) continue;
        final reminder = _build(chore, completed, at, i);
        if (reminder != null) reminders.add(reminder);
      }
    }

    reminders.sort((a, b) => a.at.compareTo(b.at));
    return reminders.take(maxReminders).toList();
  }

  PlannedReminder? _build(
    Chore chore,
    DateTime? completed,
    DateTime at,
    int slot, {
    bool repeatsDaily = false,
  }) {
    final status = choreStatus(chore, completed, now: at);
    final state = status.state;
    final escalated =
        state == DueState.overdue &&
        daysBetween(status.due!, at) >= settings.escalationDays;

    final (bool allowed, String title) = switch (state) {
      DueState.neverCompleted => (
        settings.includeOverdue,
        l10n.reminderNeverCompleted(chore.title),
      ),
      DueState.overdue when escalated => (
        settings.includeOverdue || settings.includeCritical,
        l10n.reminderUrgent(chore.title),
      ),
      DueState.overdue => (
        settings.includeOverdue,
        l10n.reminderOverdue(chore.title),
      ),
      DueState.dueToday => (
        settings.includeDueToday,
        l10n.reminderDueToday(chore.title),
      ),
      DueState.critical => (
        settings.includeCritical,
        l10n.reminderCritical(chore.title),
      ),
      DueState.upcoming || DueState.snoozed || DueState.anytime => (false, ''),
    };
    if (!allowed) return null;

    return PlannedReminder(
      id: _notificationId('${chore.id}:$slot'),
      choreId: chore.id,
      at: at,
      title: title,
      body: l10n.reminderAssignee(
        chore.activeAssignee?.displayName ?? l10n.unassigned,
      ),
      repeatsDaily: repeatsDaily,
    );
  }

  static int _notificationId(String key) {
    return key.codeUnits.fold<int>(17, (value, unit) {
      return (value * 31 + unit) & 0x7fffffff;
    });
  }

  DateTime _nextReminderAfter(DateTime now) {
    final today = _reminderOn(dateOnly(now));
    return today.isAfter(now) ? today : _reminderOn(addDays(dateOnly(now), 1));
  }

  /// The reminder time on [day], moved to the end of quiet hours if needed.
  DateTime _reminderOn(DateTime day) {
    final minutes = _minutes(settings.reminderTime, 8 * 60);
    if (!settings.quietHoursEnabled) return _at(day, minutes);

    final start = _minutes(settings.quietHoursStart, 22 * 60);
    final end = _minutes(settings.quietHoursEnd, 7 * 60);
    final isQuiet = start <= end
        ? minutes >= start && minutes < end
        : minutes >= start || minutes < end;
    if (!isQuiet) return _at(day, minutes);
    return _at(minutes >= end ? addDays(day, 1) : day, end);
  }

  static DateTime _at(DateTime day, int minutes) =>
      DateTime(day.year, day.month, day.day, minutes ~/ 60, minutes % 60);

  static int _minutes(String hhmm, int fallback) {
    final parts = hhmm.split(':');
    if (parts.length != 2) return fallback;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    return hour == null || minute == null ? fallback : hour * 60 + minute;
  }
}

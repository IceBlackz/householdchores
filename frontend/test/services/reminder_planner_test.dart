import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/l10n/app_localizations.dart';
import 'package:frontend/models/chore.dart';
import 'package:frontend/models/notification_settings.dart';
import 'package:frontend/services/reminder_planner.dart';

import '../helpers/chores.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  final now = DateTime(2026, 5, 10, 12);

  List<PlannedReminder> plan(
    Chore chore, {
    DateTime? completed,
    NotificationSettings settings = const NotificationSettings(),
  }) {
    return ReminderPlanner(
      settings: settings,
      l10n: l10n,
      currentUserId: 'alice',
    ).plan(chores: [chore], completions: {chore.id: ?completed}, now: now);
  }

  test('plans ahead for a chore that is not due yet', () {
    final reminders = plan(testChore(), completed: DateTime(2026, 5, 7, 20));

    expect(reminders.map((r) => r.at), [
      DateTime(2026, 5, 14, 8),
      DateTime(2026, 5, 15, 8),
      DateTime(2026, 5, 16, 8),
    ]);
    expect(reminders.map((r) => r.title), [
      'Due today: Vacuum',
      'Overdue: Vacuum',
      'Urgent: Vacuum',
    ]);
    expect(reminders.any((r) => r.repeatsDaily), isFalse);
    expect(reminders.map((r) => r.id).toSet(), hasLength(3));
  });

  test('repeats daily for late and never completed chores', () {
    final late = plan(testChore(), completed: DateTime(2026, 4, 24)).single;
    expect(late.repeatsDaily, isTrue);
    expect(late.at, DateTime(2026, 5, 11, 8));
    expect(late.title, 'Past deadline: Vacuum');

    final never = plan(testChore()).single;
    expect(never.repeatsDaily, isTrue);
    expect(never.title, 'Not done yet: Vacuum');
  });

  test('skips a due-today reminder whose time has passed', () {
    final reminders = plan(testChore(), completed: DateTime(2026, 5, 3));
    expect(reminders.first.at, DateTime(2026, 5, 11, 8));
    expect(reminders.first.title, 'Overdue: Vacuum');
  });

  test('respects assignee and trigger settings', () {
    expect(plan(testChore(assignee: bob)), isEmpty);
    expect(plan(testChore(assignee: bob, oneTime: alice)), isNotEmpty);
    expect(
      plan(
        testChore(assignee: bob),
        settings: const NotificationSettings(notifyOnlyMine: false),
      ),
      isNotEmpty,
    );
    expect(
      plan(
        testChore(),
        settings: const NotificationSettings(includeOverdue: false),
      ),
      isEmpty,
    );
  });

  test('moves reminders out of quiet hours', () {
    DateTime at(String time) => plan(
      testChore(),
      settings: NotificationSettings(reminderTime: time),
    ).single.at;

    expect(at('06:00'), DateTime(2026, 5, 11, 7));
    expect(at('23:00'), DateTime(2026, 5, 11, 7));
    expect(at('21:59'), DateTime(2026, 5, 10, 21, 59));
  });

  test('never plans more than the iOS limit', () {
    final chores = [for (var i = 0; i < 90; i++) testChore(id: 'chore$i')];
    final reminders = ReminderPlanner(
      settings: const NotificationSettings(),
      l10n: l10n,
      currentUserId: 'alice',
    ).plan(chores: chores, completions: {}, now: now);
    expect(reminders, hasLength(ReminderPlanner.maxReminders));
  });

  test('a snoozed chore is quiet until its day', () {
    final reminders = plan(
      testChore(snoozedUntil: DateTime(2026, 5, 13)),
      completed: DateTime(2026, 4, 1),
    );
    expect(reminders.first.at, DateTime(2026, 5, 13, 8));
    expect(reminders.first.title, 'Past deadline: Vacuum');
  });

  test('one-off chores remind on their date, and never without one', () {
    final dated = plan(testChore(oneOff: true, dueDate: DateTime(2026, 5, 20)));
    expect(dated.first.at, DateTime(2026, 5, 20, 8));
    expect(plan(testChore(oneOff: true)), isEmpty);
  });
}

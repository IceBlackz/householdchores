import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/constants/app_constants.dart';
import 'package:frontend/models/due_state.dart';
import 'package:frontend/utils/calendar.dart';

import '../helpers/chores.dart';

void main() {
  final now = DateTime(2026, 5, 10, 23, 30);

  test('classifies chores by calendar day, not by hour', () {
    // Due after 7 days, deadline after 14.
    DueState after(DateTime? completed) =>
        choreStatus(testChore(), completed, now: now).state;

    expect(after(null), DueState.neverCompleted);
    expect(after(DateTime(2026, 5, 4, 0, 5)), DueState.upcoming);
    expect(after(DateTime(2026, 5, 3, 1)), DueState.dueToday);
    expect(after(DateTime(2026, 5, 2, 23)), DueState.overdue);
    expect(after(DateTime(2026, 4, 26)), DueState.overdue);
    expect(after(DateTime(2026, 4, 25)), DueState.critical);
  });

  test('a long seasonal interval is not critical before it is due', () {
    final status = choreStatus(
      testChore(desired: 7, max: 14, winterOverride: 30),
      DateTime(2026, 1, 1),
      now: DateTime(2026, 1, 20),
    );
    expect(status.state, DueState.upcoming);
  });

  test('snooze hides a late chore until its day', () {
    final chore = testChore(snoozedUntil: DateTime(2026, 5, 12));
    final late = DateTime(2026, 1, 1);

    final snoozed = choreStatus(chore, late, now: now);
    expect(snoozed.state, DueState.snoozed);
    expect(snoozed.due, DateTime(2026, 5, 12));
    expect(snoozed.group(now: now), ChoreGroup.thisWeek);
    expect(
      choreStatus(chore, late, now: DateTime(2026, 5, 12)).state,
      DueState.critical,
    );
  });

  test('one-off chores use their date, or none', () {
    DueState on(DateTime? date) => choreStatus(
      testChore(oneOff: true, dueDate: date),
      null,
      now: now,
    ).state;

    expect(on(null), DueState.anytime);
    expect(on(DateTime(2026, 5, 11)), DueState.upcoming);
    expect(on(DateTime(2026, 5, 10)), DueState.dueToday);
    expect(on(DateTime(2026, 5, 1)), DueState.overdue);
  });

  test('groups by how soon a chore needs attention', () {
    ChoreGroup due(int days) => choreStatus(
      testChore(oneOff: true, dueDate: addDays(now, days)),
      null,
      now: now,
    ).group(now: now);

    expect(due(-3), ChoreGroup.today);
    expect(due(0), ChoreGroup.today);
    expect(due(7), ChoreGroup.thisWeek);
    expect(due(8), ChoreGroup.later);
  });

  test('counts days correctly when the clocks change', () {
    // 23-hour and 25-hour days in most of Europe.
    expect(daysBetween(DateTime(2026, 3, 28), DateTime(2026, 3, 30)), 2);
    expect(daysBetween(DateTime(2026, 3, 29), DateTime(2026, 3, 30)), 1);
    expect(daysBetween(DateTime(2026, 10, 25), DateTime(2026, 10, 26)), 1);
  });

  test('month intervals stay within the target month', () {
    expect(addMonths(DateTime(2026, 1, 31), 1), DateTime(2026, 2, 28));
    expect(addMonths(DateTime(2028, 2, 29), 12), DateTime(2029, 2, 28));
    expect(addMonths(DateTime(2026, 11, 15), 3), DateTime(2027, 2, 15));
  });

  test('due dates follow the local calendar of a UTC completion', () {
    final completedUtc = DateTime(2026, 5, 10, 0, 30).toUtc();
    final due = testChore(
      desired: 1,
      unit: IntervalUnits.weeks,
    ).nextDueDate(completedUtc, 'Spring');

    expect(dateOnly(due), DateTime(2026, 5, 17));
  });

  test('server days round-trip and reject nonsense', () {
    expect(isoDay(DateTime(2026, 1, 5)), '2026-01-05');
    expect(parseIsoDay('2026-01-05'), DateTime(2026, 1, 5));
    expect(parseIsoDay(''), isNull);
    expect(parseIsoDay('tomorrow'), isNull);
  });
}

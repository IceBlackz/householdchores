import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/constants/app_constants.dart';
import 'package:frontend/models/due_state.dart';
import 'package:frontend/utils/calendar.dart';

import '../helpers/chores.dart';

void main() {
  final now = DateTime(2026, 5, 10, 23, 30);

  test('classifies chores by calendar day, not by hour', () {
    DueState state(DateTime? due, DateTime? max) =>
        dueStateFor(due, max, now: now);

    expect(state(null, null), DueState.neverCompleted);
    expect(
      state(DateTime(2026, 5, 11, 0, 5), DateTime(2026, 5, 20)),
      DueState.upcoming,
    );
    expect(
      state(DateTime(2026, 5, 10, 1), DateTime(2026, 5, 20)),
      DueState.dueToday,
    );
    expect(
      state(DateTime(2026, 5, 9), DateTime(2026, 5, 10)),
      DueState.overdue,
    );
    expect(
      state(DateTime(2026, 5, 1), DateTime(2026, 5, 9)),
      DueState.critical,
    );
  });

  test('a long seasonal interval is not critical before it is due', () {
    final chore = testChore(desired: 7, max: 14, winterOverride: 30);
    final completed = DateTime(2026, 1, 1);

    expect(
      dueStateFor(
        chore.nextDueDate(completed, 'Winter'),
        chore.maxDueDate(completed),
        now: DateTime(2026, 1, 20),
      ),
      DueState.upcoming,
    );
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
}

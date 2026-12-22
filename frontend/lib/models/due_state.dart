import '../utils/calendar.dart';
import 'chore.dart';

/// Where a chore stands today.
enum DueState {
  neverCompleted,
  critical,
  overdue,
  dueToday,
  upcoming,

  /// Put off to a later day.
  snoozed,

  /// A one-off chore without a date.
  anytime;

  bool get needsAttention => switch (this) {
    neverCompleted || critical || overdue || dueToday => true,
    upcoming || snoozed || anytime => false,
  };
}

/// Sections of the dashboard list.
enum ChoreGroup { today, thisWeek, later, anytime }

class ChoreStatus {
  const ChoreStatus(this.state, {this.due, this.deadline});

  final DueState state;

  /// The day the chore needs attention. Null when there is none.
  final DateTime? due;
  final DateTime? deadline;

  bool get needsAttention => state.needsAttention;

  ChoreGroup group({DateTime? now}) {
    if (needsAttention) return ChoreGroup.today;
    if (due == null) return ChoreGroup.anytime;
    return daysBetween(now ?? DateTime.now(), due!) <= 7
        ? ChoreGroup.thisWeek
        : ChoreGroup.later;
  }
}

/// The only place that decides how urgent a chore is. [completed] is the last
/// completion, or null when there is none.
ChoreStatus choreStatus(Chore chore, DateTime? completed, {DateTime? now}) {
  final today = now ?? DateTime.now();

  final snoozed = chore.snoozedUntil;
  if (snoozed != null && daysBetween(today, snoozed) > 0) {
    return ChoreStatus(DueState.snoozed, due: snoozed);
  }

  if (chore.oneOff) {
    final due = chore.dueDate;
    return due == null
        ? const ChoreStatus(DueState.anytime)
        : _classify(due, null, today);
  }

  if (completed == null) return const ChoreStatus(DueState.neverCompleted);
  return _classify(
    chore.nextDueDate(completed, seasonOf(today)),
    chore.maxDueDate(completed),
    today,
  );
}

ChoreStatus _classify(DateTime due, DateTime? deadline, DateTime today) {
  final daysUntilDue = daysBetween(today, due);
  // A seasonal interval can be longer than the hard deadline, so a chore that
  // is not due yet is never critical.
  final state = daysUntilDue > 0
      ? DueState.upcoming
      : deadline != null && daysBetween(today, deadline) < 0
      ? DueState.critical
      : daysUntilDue < 0
      ? DueState.overdue
      : DueState.dueToday;
  return ChoreStatus(state, due: due, deadline: deadline);
}

import '../utils/calendar.dart';

/// Where a chore stands relative to its due date and hard deadline.
enum DueState {
  neverCompleted,
  critical,
  overdue,
  dueToday,
  upcoming;

  bool get needsAttention => this != DueState.upcoming;
}

/// A null [dueDate] means the chore was never completed.
DueState dueStateFor(DateTime? dueDate, DateTime? maxDueDate, {DateTime? now}) {
  if (dueDate == null) return DueState.neverCompleted;

  final today = now ?? DateTime.now();
  final daysUntilDue = daysBetween(today, dueDate);
  // A seasonal interval can be longer than the hard deadline, so a chore that
  // is not due yet is never critical.
  if (daysUntilDue > 0) return DueState.upcoming;
  if (maxDueDate != null && daysBetween(today, maxDueDate) < 0) {
    return DueState.critical;
  }
  return daysUntilDue < 0 ? DueState.overdue : DueState.dueToday;
}

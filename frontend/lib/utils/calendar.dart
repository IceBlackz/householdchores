/// Calendar helpers that count days, not hours, so daylight saving changes and
/// UTC timestamps never shift a due date by a day.
library;

DateTime dateOnly(DateTime value) {
  final local = value.toLocal();
  return DateTime(local.year, local.month, local.day);
}

/// Whole calendar days from [from] to [to]. Negative when [to] is earlier.
int daysBetween(DateTime from, DateTime to) {
  final a = from.toLocal();
  final b = to.toLocal();
  return DateTime.utc(
    b.year,
    b.month,
    b.day,
  ).difference(DateTime.utc(a.year, a.month, a.day)).inDays;
}

DateTime addDays(DateTime base, int days) =>
    DateTime(base.year, base.month, base.day + days, base.hour, base.minute);

/// Adds months, clamping to the last day: 31 January + 1 month = 28 February.
DateTime addMonths(DateTime base, int months) {
  final lastDay = DateTime(base.year, base.month + months + 1, 0).day;
  final day = base.day > lastDay ? lastDay : base.day;
  return DateTime(base.year, base.month + months, day, base.hour, base.minute);
}

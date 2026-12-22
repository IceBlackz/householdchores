import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import '../constants/app_constants.dart';
import '../l10n/app_localizations.dart';

String seasonLabel(AppLocalizations l10n, String season) => switch (season) {
  'Spring' => l10n.spring,
  'Summer' => l10n.summer,
  'Autumn' => l10n.autumn,
  'Winter' => l10n.winter,
  _ => l10n.allSeasonsOption,
};

String intervalUnitLabel(AppLocalizations l10n, String unit) => switch (unit) {
  IntervalUnits.weeks => l10n.intervalWeeks,
  IntervalUnits.months => l10n.intervalMonths,
  IntervalUnits.quarters => l10n.intervalQuarters,
  IntervalUnits.years => l10n.intervalYears,
  _ => l10n.intervalDays,
};

/// For example "Every 2 weeks".
String everyIntervalLabel(AppLocalizations l10n, int count, String unit) =>
    switch (unit) {
      IntervalUnits.weeks => l10n.everyWeeks(count),
      IntervalUnits.months => l10n.everyMonths(count),
      IntervalUnits.quarters => l10n.everyQuarters(count),
      IntervalUnits.years => l10n.everyYears(count),
      _ => l10n.everyDays(count),
    };

/// A calendar day in the app language, such as "di 22 dec".
String dayLabel(BuildContext context, DateTime day) {
  final locale = Localizations.localeOf(context).toString();
  return DateFormat('EEE d MMM', locale).format(day);
}

/// Date and time in the app language, such as "22 dec 2026 14:05".
String dateTimeLabel(BuildContext context, DateTime value) {
  final locale = Localizations.localeOf(context).toString();
  return DateFormat('d MMM y HH:mm', locale).format(value.toLocal());
}

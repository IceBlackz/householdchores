class AppConstants {
  // Chore form field defaults
  static const int defaultDesiredIntervalDays = 7;
  static const int defaultMaxIntervalDays = 14;

  // Season values — single source of truth shared by UI and schema
  static const List<String> seasons = [
    'All',
    'Spring',
    'Summer',
    'Autumn',
    'Winter',
  ];
}

/// PocketBase collection names.
class Collections {
  static const String users = 'users';
  static const String chores = 'chores';
  static const String choreLogs = 'chore_logs';
  static const String choreLatestLogs = 'chore_latest_logs';
  static const String appSettings = 'app_settings';
  static const String rooms = 'rooms';
}

/// Allowed values for the chore interval_unit field.
class IntervalUnits {
  static const String days = 'days';
  static const String weeks = 'weeks';
  static const String months = 'months';
  static const String quarters = 'quarters';
  static const String years = 'years';

  static const List<String> all = [days, weeks, months, quarters, years];
}

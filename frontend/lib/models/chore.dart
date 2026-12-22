import 'package:pocketbase/pocketbase.dart';
import 'app_user.dart';
import '../constants/app_constants.dart';
import '../utils/calendar.dart';
import 'room.dart';

class Chore {
  const Chore({
    required this.id,
    required this.title,
    required this.description,
    required this.intervalDesiredDays,
    required this.intervalMaxDays,
    required this.intervalUnit,
    required this.season,
    required this.created,
    this.cleanerEnabled = false,
    this.seasonSpringOverride,
    this.seasonSummerOverride,
    this.seasonAutumnOverride,
    this.seasonWinterOverride,
    this.defaultAssignee,
    this.onetimeOnlyAssignee,
    this.room,
    this.oneOff = false,
    this.dueDate,
    this.snoozedUntil,
    this.rotation = const [],
  });

  final String id;
  final String title;
  final String description;
  final int intervalDesiredDays;
  final int intervalMaxDays;
  final String intervalUnit;
  final String season;
  final DateTime created;
  final bool cleanerEnabled;

  final int? seasonSpringOverride;
  final int? seasonSummerOverride;
  final int? seasonAutumnOverride;
  final int? seasonWinterOverride;

  final AppUser? defaultAssignee;
  final AppUser? onetimeOnlyAssignee;
  final Room? room;

  /// Done once and then gone, instead of repeating.
  final bool oneOff;

  /// Only used by one-off chores.
  final DateTime? dueDate;
  final DateTime? snoozedUntil;

  /// User IDs that take turns, in order. Fewer than two means no rotation.
  final List<String> rotation;

  bool get hasRotation => rotation.length > 1;

  bool get hasOneTimeOverride => onetimeOnlyAssignee != null;
  AppUser? get activeAssignee => onetimeOnlyAssignee ?? defaultAssignee;
  String get activeAssigneeId => activeAssignee?.id ?? '';

  bool isInSeason(String activeSeason) =>
      season.isEmpty || season == 'All' || season == activeSeason;

  int? seasonOverride(String season) {
    int? v;
    switch (season) {
      case 'Spring':
        v = seasonSpringOverride;
        break;
      case 'Summer':
        v = seasonSummerOverride;
        break;
      case 'Autumn':
        v = seasonAutumnOverride;
        break;
      case 'Winter':
        v = seasonWinterOverride;
        break;
    }
    return (v != null && v > 0) ? v : null;
  }

  /// Desired due date — uses season overrides and interval unit.
  DateTime nextDueDate(DateTime lastCompleted, String activeSeason) {
    final override = seasonOverride(activeSeason);
    final value = override ?? intervalDesiredDays;
    return _addInterval(lastCompleted, value, intervalUnit);
  }

  /// Hard deadline — uses intervalMaxDays with no season overrides.
  DateTime maxDueDate(DateTime lastCompleted) {
    return _addInterval(lastCompleted, intervalMaxDays, intervalUnit);
  }

  static DateTime _addInterval(DateTime completed, int value, String unit) {
    // PocketBase timestamps are UTC; due dates follow the local calendar.
    final base = completed.toLocal();
    switch (unit) {
      case IntervalUnits.weeks:
        return addDays(base, value * 7);
      case IntervalUnits.months:
        return addMonths(base, value);
      case IntervalUnits.quarters:
        return addMonths(base, value * 3);
      case IntervalUnits.years:
        return addMonths(base, value * 12);
      default:
        return addDays(base, value);
    }
  }

  factory Chore.fromRecord(RecordModel record) {
    AppUser? defaultAssignee;
    AppUser? onetimeOnlyAssignee;

    try {
      final def = record.get<RecordModel?>('expand.default_assignee');
      if (def != null) defaultAssignee = AppUser.fromRecord(def);
    } catch (_) {}

    try {
      final oto = record.get<RecordModel?>('expand.onetimeonly_assignee');
      if (oto != null) onetimeOnlyAssignee = AppUser.fromRecord(oto);
    } catch (_) {}

    Room? room;
    try {
      final expandedRoom = record.get<RecordModel?>('expand.room');
      if (expandedRoom != null) room = Room.fromRecord(expandedRoom);
    } catch (_) {}

    final createdStr = record.getStringValue('created');
    final created = createdStr.isNotEmpty
        ? DateTime.parse(createdStr)
        : DateTime.now();

    int? nullIfZero(int v) => v > 0 ? v : null;

    return Chore(
      id: record.id,
      title: record.getStringValue('title'),
      description: record.getStringValue('description'),
      intervalDesiredDays: record.getIntValue('interval_desired_days'),
      intervalMaxDays: record.getIntValue('interval_max_days'),
      intervalUnit: record.getStringValue('interval_unit').isNotEmpty
          ? record.getStringValue('interval_unit')
          : IntervalUnits.days,
      season: record.getStringValue('season'),
      created: created,
      cleanerEnabled: record.getBoolValue('cleaner_enabled'),
      seasonSpringOverride: nullIfZero(
        record.getIntValue('season_spring_override'),
      ),
      seasonSummerOverride: nullIfZero(
        record.getIntValue('season_summer_override'),
      ),
      seasonAutumnOverride: nullIfZero(
        record.getIntValue('season_autumn_override'),
      ),
      seasonWinterOverride: nullIfZero(
        record.getIntValue('season_winter_override'),
      ),
      defaultAssignee: defaultAssignee,
      onetimeOnlyAssignee: onetimeOnlyAssignee,
      room: room,
      oneOff: record.getBoolValue('one_off'),
      dueDate: parseIsoDay(record.getStringValue('due_date')),
      snoozedUntil: parseIsoDay(record.getStringValue('snoozed_until')),
      rotation: record.getListValue<String>('rotation'),
    );
  }
}

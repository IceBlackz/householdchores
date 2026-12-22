import 'package:frontend/constants/app_constants.dart';
import 'package:frontend/models/app_user.dart';
import 'package:frontend/models/chore.dart';

const alice = AppUser(id: 'alice', name: 'Alice', email: 'a@home.local');
const bob = AppUser(id: 'bob', name: 'Bob', email: 'b@home.local');

Chore testChore({
  String id = 'chore1',
  String title = 'Vacuum',
  int desired = 7,
  int max = 14,
  String unit = IntervalUnits.days,
  String season = 'All',
  int? winterOverride,
  AppUser? assignee = alice,
  AppUser? oneTime,
  bool oneOff = false,
  DateTime? dueDate,
  DateTime? snoozedUntil,
}) {
  return Chore(
    id: id,
    title: title,
    description: '',
    intervalDesiredDays: desired,
    intervalMaxDays: max,
    intervalUnit: unit,
    season: season,
    created: DateTime(2026),
    seasonWinterOverride: winterOverride,
    defaultAssignee: assignee,
    onetimeOnlyAssignee: oneTime,
    oneOff: oneOff,
    dueDate: dueDate,
    snoozedUntil: snoozedUntil,
  );
}

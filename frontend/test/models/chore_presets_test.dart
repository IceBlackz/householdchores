import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/constants/app_constants.dart';
import 'package:frontend/l10n/app_localizations.dart';
import 'package:frontend/models/chore_presets.dart';
import 'package:frontend/models/room.dart';

Room _room(String name, {String icon = ''}) =>
    Room(id: 'room1', name: name, icon: icon, created: DateTime(2026));

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final nl = lookupAppLocalizations(const Locale('nl'));

  Set<String> ids(Room room) =>
      ChorePresets.forRoom(room, en).map((s) => s.id).toSet();

  test('always includes basic room maintenance', () {
    expect(ids(_room('Hallway')), containsAll(['floor', 'windows', 'dust']));
    expect(ids(_room('Hallway')), isNot(contains('toilet')));
  });

  test('adds specific chores for English and Dutch room names', () {
    expect(ids(_room('Downstairs toilet')), contains('toilet'));
    expect(ids(_room('Badkamer')), contains('sink_mirror'));
    expect(ids(_room('Keuken')), contains('fridge'));
    expect(ids(_room('Slaapkamer')), contains('bedding'));
  });

  test('the chosen icon wins over the name', () {
    expect(ids(_room('Upstairs', icon: 'kitchen')), contains('fridge'));
  });

  test('presets are translated and convert to a chore body', () {
    final preset = ChorePresets.forRoom(_room('Keuken'), nl).first;
    final body = preset.toChoreBody('room1');

    expect(body['title'], 'Vloer schoonmaken');
    expect(body['room'], 'room1');
    expect(body['season'], 'All');
    expect(body['interval_unit'], isIn(IntervalUnits.all));
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/l10n/app_localizations.dart';
import 'package:frontend/models/app_user.dart';
import 'package:frontend/models/chore.dart';
import 'package:frontend/models/room.dart';
import 'package:frontend/screens/add_chore/add_chore_screen.dart';
import 'package:frontend/screens/dashboard/widgets/chore_list_tile.dart';
import 'package:frontend/services/chore_service.dart';
import 'package:frontend/widgets/error_snack_bar.dart';
import 'package:provider/provider.dart';

import '../helpers/chores.dart';

class _FakeService extends ChoreService {
  final created = <Map<String, dynamic>>[];

  @override
  Future<List<AppUser>> fetchUsers() async => const [alice, bob];

  @override
  Future<List<Room>> fetchRooms() async => const [];

  @override
  Future<void> createChore(Map<String, dynamic> body) async =>
      created.add(body);
}

Widget _app(
  Widget home, {
  ChoreService? service,
  String locale = 'en',
  Brightness brightness = Brightness.light,
}) {
  return Provider<ChoreService>.value(
    value: service ?? _FakeService(),
    child: MaterialApp(
      locale: Locale(locale),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: brightness,
        ),
      ),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );
}

Widget _tile(Chore chore, {DateTime? due, bool outOfSeason = false}) {
  return Scaffold(
    body: ChoreListTile(
      chore: chore,
      dueDate: due,
      maxDueDate: due?.add(const Duration(days: 7)),
      currentUserId: 'alice',
      outOfSeason: outOfSeason,
      onTap: () {},
      onQuickComplete: () {},
      onEdit: () {},
    ),
  );
}

void main() {
  testWidgets('tile fits a narrow phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      _app(
        _tile(
          testChore(
            title: 'Take out bins and recycling before collection day',
            oneTime: bob,
          ),
          due: DateTime.now().subtract(const Duration(days: 120)),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('tile is translated and shows the season', (tester) async {
    await tester.pumpWidget(
      _app(
        _tile(testChore(season: 'Summer', assignee: null), outOfSeason: true),
        locale: 'nl',
      ),
    );
    expect(find.text('Zomer'), findsOneWidget);
    expect(find.text('Niet toegewezen'), findsOneWidget);
  });

  testWidgets('add chore rejects bad intervals and applies templates', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(500, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final service = _FakeService();
    await tester.pumpWidget(_app(const AddChoreScreen(), service: service));
    await tester.pumpAndSettle();

    Finder field(String label) => find.widgetWithText(TextFormField, label);
    await tester.enterText(field('Chore Title (e.g. Clean Toilet)'), 'Test');
    await tester.enterText(field('Repeat every'), '20');
    await tester.enterText(field('Deadline'), '5');
    await tester.tap(find.text('Save Chore'));
    await tester.pumpAndSettle();
    expect(find.text('Must be at least the interval'), findsOneWidget);

    await tester.enterText(field('Deadline'), '0');
    await tester.tap(find.text('Save Chore'));
    await tester.pumpAndSettle();
    expect(find.text('Enter 1 or more'), findsOneWidget);
    expect(service.created, isEmpty);

    await tester.tap(find.text('Common chores'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Take out bins and recycling').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Chore'));
    await tester.pumpAndSettle();
    expect(service.created.single['title'], 'Take out bins and recycling');
    expect(service.created.single['interval_unit'], 'weeks');
  });

  for (final brightness in Brightness.values) {
    testWidgets('tiles and errors are accessible in ${brightness.name} mode', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final now = DateTime.now();
      for (final due in [
        null,
        now.add(const Duration(days: 5)),
        now,
        now.subtract(const Duration(days: 3)),
        now.subtract(const Duration(days: 30)),
      ]) {
        await tester.pumpWidget(
          _app(
            _tile(testChore(oneTime: bob), due: due),
            brightness: brightness,
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      }

      ScaffoldMessenger.of(
        tester.element(find.byType(ChoreListTile)),
      ).showSnackBar(errorSnackBar('Something went wrong'));
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });
  }
}

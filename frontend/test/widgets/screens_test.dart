import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/config/localizations.dart';
import 'package:frontend/l10n/app_localizations.dart';
import 'package:frontend/models/app_user.dart';
import 'package:frontend/models/chore.dart';
import 'package:frontend/models/due_state.dart';
import 'package:frontend/models/room.dart';
import 'package:frontend/screens/add_chore/add_chore_screen.dart';
import 'package:frontend/screens/dashboard/widgets/chore_list_tile.dart';
import 'package:frontend/services/chore_service.dart';
import 'package:frontend/utils/calendar.dart';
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
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );
}

Widget _tile(
  Chore chore, {
  ChoreStatus status = const ChoreStatus(DueState.neverCompleted),
  bool outOfSeason = false,
}) {
  return Scaffold(
    body: ChoreListTile(
      chore: chore,
      status: status,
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
          status: ChoreStatus(
            DueState.critical,
            due: addDays(DateTime.now(), -120),
            deadline: addDays(DateTime.now(), -113),
          ),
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

  testWidgets('a one-off chore with a rotation is saved correctly', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(500, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final service = _FakeService();
    await tester.pumpWidget(_app(const AddChoreScreen(), service: service));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Chore Title (e.g. Clean Toilet)'),
      'Dishes',
    );
    await tester.tap(find.widgetWithText(FilterChip, 'Bob'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'Alice'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save Chore'));
    await tester.pumpAndSettle();
    expect(service.created.single['rotation'], ['bob', 'alice']);
    expect(service.created.single['default_assignee'], 'bob');

    // The form closed itself, so start with a fresh app.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_app(const AddChoreScreen(), service: service));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Chore Title (e.g. Clean Toilet)'),
      'Fix tap',
    );
    await tester.tap(find.text('One-off chore'));
    await tester.pumpAndSettle();
    expect(find.text('Repeat every'), findsNothing);
    await tester.tap(find.text('Save Chore'));
    await tester.pumpAndSettle();
    expect(service.created.last['one_off'], isTrue);
    expect(service.created.last['due_date'], '');
    expect(service.created.last['rotation'], isEmpty);
  });

  for (final brightness in Brightness.values) {
    testWidgets('tiles and errors are accessible in ${brightness.name} mode', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final now = DateTime.now();
      for (final state in DueState.values) {
        final day = addDays(now, 3);
        await tester.pumpWidget(
          _app(
            _tile(
              testChore(oneTime: bob),
              status: ChoreStatus(state, due: day, deadline: day),
            ),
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

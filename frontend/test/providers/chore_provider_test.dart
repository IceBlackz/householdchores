import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/models/chore.dart';
import 'package:frontend/models/chore_snapshot.dart';
import 'package:frontend/models/due_state.dart';
import 'package:frontend/models/pending_completion.dart';
import 'package:frontend/providers/chore_provider.dart';
import 'package:frontend/services/chore_service.dart';
import 'package:frontend/services/pocketbase_service.dart';
import 'package:frontend/utils/calendar.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pocketbase/pocketbase.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/chores.dart';

class _FakeService extends ChoreService {
  List<Chore> chores = [];
  Map<String, DateTime> completions = {};
  Object? failure;
  Object? sendFailure;
  final sent = <PendingCompletion>[];
  final deleted = <String>[];
  int loads = 0;
  Completer<void>? gate;

  void goOffline() => failure = sendFailure = ClientException();
  void goOnline() => failure = sendFailure = null;

  @override
  Future<ChoreSnapshot> fetchSnapshot() async {
    loads++;
    final result = ChoreSnapshot(
      chores: [...chores],
      completions: {...completions},
    );
    await gate?.future;
    if (failure != null) throw failure!;
    return result;
  }

  @override
  Future<void> sendCompletion(
    PendingCompletion completion, {
    XFile? photoBefore,
    XFile? photoAfter,
  }) async {
    if (sendFailure != null) throw sendFailure!;
    sent.add(completion);
    completions[completion.choreId] = completion.completedAt;
  }

  @override
  Future<void> deleteLog(String logId) async => deleted.add(logId);
}

void main() {
  late _FakeService service;
  late ChoreProvider provider;
  final otherSeason = seasonOf(DateTime.now()) == 'Summer'
      ? 'Winter'
      : 'Summer';

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PocketBaseService().init('http://test');
    service = _FakeService();
    provider = ChoreProvider(service);
  });

  tearDown(() => provider.dispose());

  test('sorts own chores first and never completed before dated', () async {
    service.chores = [
      testChore(id: 'bobs', assignee: bob),
      testChore(id: 'done'),
      testChore(id: 'never'),
    ];
    service.completions = {'done': DateTime.now()};
    await provider.refresh('alice');

    expect(provider.chores.map((c) => c.id), ['never', 'done', 'bobs']);
  });

  test('sets aside out-of-season and finished one-off chores', () async {
    service.chores = [
      testChore(id: 'now'),
      testChore(id: 'later', season: otherSeason),
      testChore(id: 'todo', oneOff: true),
      testChore(id: 'finished', oneOff: true),
    ];
    service.completions = {'finished': DateTime.now()};
    await provider.refresh('alice');

    expect(provider.chores.map((c) => c.id), unorderedEquals(['now', 'todo']));
    expect(provider.outOfSeasonChores.single.id, 'later');
  });

  test('a change during a refresh triggers one follow-up', () async {
    service.gate = Completer();
    final first = provider.refresh('alice');
    service.chores = [testChore(id: 'new')];
    unawaited(provider.refresh('alice'));
    final last = provider.refresh('alice');
    service.gate!.complete();
    await Future.wait([first, last]);

    expect(service.loads, 2);
    expect(provider.chores.single.id, 'new');
  });

  test('keeps showing the list when a refresh fails', () async {
    service.chores = [testChore()];
    await provider.refresh('alice');
    service.failure = Exception('broken');
    await provider.refresh('alice');

    expect(provider.error, isNotNull);
    expect(provider.hasLoaded, isTrue);
    expect(provider.chores, hasLength(1));
  });

  test('discards results that arrive after signing out', () async {
    service.chores = [testChore()];
    service.gate = Completer();
    final refresh = provider.refresh('alice');
    provider.reset();
    service.gate!.complete();
    await refresh;

    expect(provider.hasLoaded, isFalse);
    expect(provider.chores, isEmpty);
  });

  group('offline', () {
    setUp(() async {
      service.chores = [testChore()];
      await provider.openOffline('alice');
      await provider.refresh('alice');
      service.goOffline();
    });

    test('a completion counts at once and is sent later, once', () async {
      final before = DateTime.now();
      final result = await provider.completeChore('chore1', 'alice');
      expect(result.isQueued, isTrue);
      expect(provider.pendingCount, 1);
      expect(provider.status(provider.chores.single).state, DueState.upcoming);

      // Survives closing the app.
      final reopened = ChoreProvider(service);
      addTearDown(reopened.dispose);
      await reopened.openOffline('alice');
      expect(reopened.pendingCount, 1);

      service.goOnline();
      await reopened.refresh('alice');
      await reopened.refresh('alice');
      expect(service.sent.single.id, result.logId);
      expect(service.sent.single.completedAt.isBefore(before), isFalse);
      expect(reopened.pendingCount, 0);
      expect(reopened.error, isNull);
    });

    test('can be undone before it is sent', () async {
      final result = await provider.completeChore('chore1', 'alice');
      await provider.undoCompletion(result.logId, 'alice');
      service.goOnline();
      await provider.refresh('alice');

      expect(service.sent, isEmpty);
      expect(service.deleted, isEmpty);
    });

    test('a refused completion does not block the others', () async {
      await provider.completeChore('chore1', 'alice');
      service
        ..failure = null
        ..sendFailure = ClientException(statusCode: 400);
      await provider.refresh('alice');

      expect(provider.pendingCount, 0);
      expect(provider.takeRejectedCompletions(), 1);
      expect(provider.takeRejectedCompletions(), 0);
    });

    test('photos are never dropped silently', () async {
      await expectLater(
        provider.completeChore('chore1', 'alice', photoBefore: XFile('a.jpg')),
        throwsA(isA<PhotoNeedsConnection>()),
      );
      expect(provider.pendingCount, 0);
    });

    test('another user on the same phone sees nothing of it', () async {
      await provider.completeChore('chore1', 'alice');
      final other = ChoreProvider(service);
      addTearDown(other.dispose);
      await other.openOffline('bob');
      expect(other.pendingCount, 0);
      expect(other.hasLoaded, isFalse);
    });
  });

  test('the saved list survives storage', () {
    final snapshot = ChoreSnapshot.fromRecords(
      [
        RecordModel.fromJson({
          'id': 'c1',
          'title': 'Fix tap',
          'one_off': true,
          'due_date': '2026-05-10',
          'rotation': ['alice', 'bob'],
          'expand': {
            'default_assignee': {'id': 'alice', 'name': 'Alice'},
          },
        }),
      ],
      {'c1': DateTime.utc(2026, 5, 1)},
    );
    final restored = ChoreSnapshot.fromJson(snapshot.toJson());
    final chore = restored.chores.single;

    expect(chore.title, 'Fix tap');
    expect(chore.dueDate, DateTime(2026, 5, 10));
    expect(chore.rotation, ['alice', 'bob']);
    expect(chore.activeAssignee?.name, 'Alice');
    expect(restored.completions['c1'], DateTime.utc(2026, 5, 1));
  });
}

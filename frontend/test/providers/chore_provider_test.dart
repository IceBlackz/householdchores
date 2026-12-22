import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/models/chore.dart';
import 'package:frontend/models/due_state.dart';
import 'package:frontend/providers/chore_provider.dart';
import 'package:frontend/services/chore_service.dart';

import '../helpers/chores.dart';

class _FakeService extends ChoreService {
  List<Chore> chores = [];
  Map<String, DateTime> completions = {};
  Object? failure;
  int loads = 0;
  Completer<void>? gate;

  @override
  Future<List<Chore>> fetchChores() async {
    loads++;
    final result = [...chores];
    await gate?.future;
    if (failure != null) throw failure!;
    return result;
  }

  @override
  Future<Map<String, DateTime>> fetchLatestCompletions() async => completions;
}

void main() {
  late _FakeService service;
  late ChoreProvider provider;
  final otherSeason = ChoreProvider.currentSeason() == 'Summer'
      ? 'Winter'
      : 'Summer';

  setUp(() {
    service = _FakeService();
    provider = ChoreProvider(service);
  });

  test('sorts own chores first and never completed before dated', () async {
    service.chores = [
      testChore(id: 'bobs', assignee: bob),
      testChore(id: 'done'),
      testChore(id: 'never'),
    ];
    service.completions = {'done': DateTime.now()};
    await provider.refresh('alice');

    expect(provider.chores.map((c) => c.id), ['never', 'done', 'bobs']);
    expect(provider.dueState('never'), DueState.neverCompleted);
    expect(provider.dueState('done'), DueState.upcoming);
  });

  test('keeps out-of-season chores reachable', () async {
    service.chores = [
      testChore(id: 'now'),
      testChore(id: 'later', season: otherSeason),
    ];
    await provider.refresh('alice');

    expect(provider.chores.single.id, 'now');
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
    service.failure = Exception('offline');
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
}

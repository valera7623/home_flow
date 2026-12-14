import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/core/models/routine.dart';
import 'package:home_flow/core/providers/home_flow.dart';
import 'package:home_flow/core/storage/home_store.dart';

void main() {
  late MemoryHomeStore store;
  late ProviderContainer container;

  setUp(() {
    store = MemoryHomeStore();
    container = ProviderContainer(
      overrides: [homeStoreProvider.overrideWithValue(store)],
    );
  });

  tearDown(() => container.dispose());

  test(
    'правка рутины сохраняет отметку, порядок и пишется в хранилище',
    () async {
      final flow = container.read(homeFlowProvider.notifier);
      final before = container.read(homeFlowProvider).morning;
      final first = before.items.first;
      final secondTitle = before.items[1].title.ru;

      flow.toggleRoutineItem(RoutineType.morning, first.id);
      final completedOn = container
          .read(homeFlowProvider)
          .morning
          .items
          .first
          .completedOn;

      flow.updateRoutineItem('morning', 0, '  Другое название  ');

      final morning = container.read(homeFlowProvider).morning;
      expect(morning.items.first.title.resolve('ru'), 'Другое название');
      expect(morning.items.first.title.resolve('en'), 'Другое название');
      expect(morning.items.first.isDone, isTrue);
      expect(morning.items.first.id, first.id);
      expect(morning.items.first.order, 0);
      expect(morning.items.first.completedOn, completedOn);
      expect(morning.items[1].title.ru, secondTitle);
      expect(morning.items[1].order, 1);
      expect(morning.items, hasLength(before.items.length));

      flow.updateRoutineItem('morning', 0, '   ');
      flow.updateRoutineItem('noon', 0, 'Не то');
      expect(
        container
            .read(homeFlowProvider)
            .morning
            .items
            .first
            .title
            .resolve('ru'),
        'Другое название',
      );

      await Future<void>.delayed(Duration.zero);
      final stored = store.load();
      expect(stored.morning.items.first.title.ru, 'Другое название');
      expect(stored.morning.items.first.isDone, isTrue);
      expect(stored.evening.items, hasLength(before.items.length));
    },
  );

  test('правка задачи зоны не сдвигает соседей и не снимает отметку', () async {
    final flow = container.read(homeFlowProvider.notifier);
    final kitchen = container
        .read(homeFlowProvider)
        .zones
        .firstWhere((zone) => zone.id == 'kitchen');
    final target = kitchen.tasks[1];

    flow.toggleTask('kitchen', target.id);
    flow.updateZoneTask('kitchen', 1, 'Протереть только край');

    final tasks = container
        .read(homeFlowProvider)
        .zones
        .firstWhere((zone) => zone.id == 'kitchen')
        .tasks;
    expect(tasks[1].title.resolve('en'), 'Протереть только край');
    expect(tasks[1].isDone, isTrue);
    expect(tasks[1].id, target.id);
    expect(tasks[1].zoneId, 'kitchen');
    expect(tasks[1].order, 1);
    expect(tasks[0].title.ru, kitchen.tasks[0].title.ru);
    expect(tasks[0].isDone, isFalse);
    expect(tasks[2].order, 2);
    expect(tasks, hasLength(kitchen.tasks.length));

    flow.updateZoneTask('kitchen', 99, 'Мимо');
    flow.updateZoneTask('missing', 0, 'Мимо');
    expect(
      container
          .read(homeFlowProvider)
          .zones
          .firstWhere((zone) => zone.id == 'kitchen')
          .tasks[1]
          .title
          .ru,
      'Протереть только край',
    );

    await Future<void>.delayed(Duration.zero);
    final stored = store.load().zones.firstWhere(
      (zone) => zone.id == 'kitchen',
    );
    expect(stored.tasks[1].title.ru, 'Протереть только край');
    expect(stored.tasks[1].isDone, isTrue);
    expect(stored.tasks[0].order, 0);
  });
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/core/logic/day_flow.dart';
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

  HomeFlow flow() => container.read(homeFlowProvider.notifier);

  test('новая зона встаёт в конец без задач и сразу пишется', () async {
    final notifier = flow();
    expect(notifier.addZone('   '), isNull);
    expect(container.read(homeFlowProvider).zones, hasLength(5));

    final id = notifier.addZone('  Балкон  ');
    final zones = container.read(homeFlowProvider).zones;
    expect(zones, hasLength(6));
    expect(zones.last.id, id);
    expect(zones.last.name.ru, 'Балкон');
    expect(zones.last.name.en, 'Балкон');
    expect(zones.last.tasks, isEmpty);
    expect(zones.last.isActive, isFalse);
    expect(zones.first.isActive, isTrue);

    await Future<void>.delayed(Duration.zero);
    final stored = store.load().zones;
    expect(stored.last.name.ru, 'Балкон');
    expect(stored.last.tasks, isEmpty);
  });

  test('переименование не трогает задачи и отметку', () async {
    final notifier = flow();
    notifier.toggleTask('kitchen', 'kitchen-1');
    notifier.renameZone('kitchen', '  ');
    notifier.renameZone('kitchen', ' Кухня у окна ');
    notifier.renameZone('missing', 'Никуда');

    final kitchen = container
        .read(homeFlowProvider)
        .zones
        .firstWhere((zone) => zone.id == 'kitchen');
    expect(kitchen.name.ru, 'Кухня у окна');
    expect(kitchen.name.en, 'Кухня у окна');
    expect(kitchen.isActive, isFalse);
    expect(kitchen.tasks.first.isDone, isTrue);
    expect(kitchen.tasks, hasLength(4));

    await Future<void>.delayed(Duration.zero);
    final stored = store.load().zones.firstWhere(
      (zone) => zone.id == 'kitchen',
    );
    expect(stored.name.ru, 'Кухня у окна');
    expect(stored.tasks.first.isDone, isTrue);
  });

  test(
    'удаление активной зоны включает соседнюю и забирает её задачи',
    () async {
      final notifier = flow();
      notifier.toggleTask('entry', 'entry-1');
      notifier.deleteZone('entry');

      final zones = container.read(homeFlowProvider).zones;
      expect(zones.map((zone) => zone.id), [
        'kitchen',
        'bathroom',
        'bedroom',
        'living',
      ]);
      expect(zones.where((zone) => zone.isActive).map((zone) => zone.id), [
        'kitchen',
      ]);
      expect(zones.any((zone) => zone.id == 'entry'), isFalse);

      await Future<void>.delayed(Duration.zero);
      expect(store.load().zones.any((zone) => zone.id == 'entry'), isFalse);
    },
  );

  test('если активная была последней, фокус переходит к первой', () {
    final notifier = flow();
    notifier.setActiveZone('living');
    notifier.deleteZone('living');

    final zones = container.read(homeFlowProvider).zones;
    expect(zones.map((zone) => zone.id), [
      'entry',
      'kitchen',
      'bathroom',
      'bedroom',
    ]);
    expect(zones.first.isActive, isTrue);
    expect(zones.where((zone) => zone.isActive), hasLength(1));
  });

  test('последнюю зону удалить нельзя', () {
    final notifier = flow();
    for (final id in ['kitchen', 'bathroom', 'bedroom', 'living']) {
      notifier.deleteZone(id);
    }
    final only = container.read(homeFlowProvider).zones.single;
    expect(only.id, 'entry');
    expect(only.isActive, isTrue);

    notifier.deleteZone('entry');
    expect(container.read(homeFlowProvider).zones.single.id, 'entry');
  });

  test('новый порядок сохраняется, и автосмена идёт по нему', () async {
    final notifier = flow();
    final monday = DateTime(2026, 12, 7);
    final nextMonday = DateTime(2026, 12, 14);
    notifier.reorderZones(const [
      'entry',
      'bathroom',
      'bedroom',
      'living',
      'kitchen',
    ]);
    notifier.reorderZones(const ['kitchen']);
    notifier.reorderZones(const [
      'entry',
      'entry',
      'bathroom',
      'bedroom',
      'living',
    ]);

    expect(container.read(homeFlowProvider).zones.map((zone) => zone.id), [
      'entry',
      'bathroom',
      'bedroom',
      'living',
      'kitchen',
    ]);
    expect(container.read(homeFlowProvider).activeZone?.id, 'entry');

    await Future<void>.delayed(Duration.zero);
    expect(store.load().zones.map((zone) => zone.id), [
      'entry',
      'bathroom',
      'bedroom',
      'living',
      'kitchen',
    ]);

    notifier.checkAndRotateZoneIfNeeded(monday);
    expect(notifier.checkAndRotateZoneIfNeeded(nextMonday)?.id, 'bathroom');
    expect(weekKey(nextMonday), '2026-12-14');
  });

  test('ручной выбор новой зоны держится до следующего понедельника', () {
    final notifier = flow();
    final wednesday = DateTime(2026, 12, 9);
    final nextMonday = DateTime(2026, 12, 14);
    notifier.checkAndRotateZoneIfNeeded(wednesday);
    final id = notifier.addZone('Балкон');
    notifier.setActiveZone(id!, wednesday);

    expect(container.read(homeFlowProvider).activeZone?.id, id);
    expect(notifier.checkAndRotateZoneIfNeeded(wednesday), isNull);
    expect(notifier.checkAndRotateZoneIfNeeded(nextMonday)?.id, 'entry');
  });
}

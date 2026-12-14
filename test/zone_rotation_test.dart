import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/core/logic/day_flow.dart';
import 'package:home_flow/core/models/app_settings.dart';
import 'package:home_flow/core/models/routine.dart';
import 'package:home_flow/core/providers/home_flow.dart';
import 'package:home_flow/core/storage/home_store.dart';

void main() {
  final monday = DateTime(2026, 12, 7);
  final wednesday = DateTime(2026, 12, 9);
  final nextMonday = DateTime(2026, 12, 14);
  final mondayAfter = DateTime(2026, 12, 21);

  late MemoryHomeStore store;
  late ProviderContainer container;

  setUp(() {
    expect(monday.weekday, DateTime.monday);
    expect(nextMonday.weekday, DateTime.monday);
    store = MemoryHomeStore();
    container = ProviderContainer(
      overrides: [homeStoreProvider.overrideWithValue(store)],
    );
  });

  tearDown(() => container.dispose());

  HomeFlow flow() => container.read(homeFlowProvider.notifier);

  String activeId() => container.read(homeFlowProvider).activeZone!.id;

  test('круг идёт к следующей зоне и замыкается, задачи остаются', () async {
    final notifier = flow();
    notifier.toggleTask('entry', 'entry-1');

    expect(notifier.rotateToNextZone(monday)?.id, 'kitchen');
    expect(notifier.rotateToNextZone(monday)?.id, 'bathroom');
    expect(activeId(), 'bathroom');

    final entry = container
        .read(homeFlowProvider)
        .zones
        .firstWhere((zone) => zone.id == 'entry');
    expect(entry.tasks.first.isDone, isTrue);
    expect(entry.isActive, isFalse);

    notifier.setActiveZone('living', monday);
    expect(notifier.rotateToNextZone(monday)?.id, 'entry');

    await Future<void>.delayed(Duration.zero);
    final stored = store.load();
    expect(stored.activeZone?.id, 'entry');
    expect(stored.zones.first.tasks.first.isDone, isTrue);
    expect(stored.morning.items.first.isDone, isFalse);
  });

  test('в ту же неделю автосмена не повторяется', () {
    final notifier = flow();
    expect(notifier.checkAndRotateZoneIfNeeded(monday), isNull);
    expect(activeId(), 'entry');
    expect(
      container.read(homeFlowProvider).settings.zoneRotationWeek,
      weekKey(monday),
    );

    final rotated = notifier.checkAndRotateZoneIfNeeded(nextMonday);
    expect(rotated?.id, 'kitchen');
    expect(activeId(), 'kitchen');

    expect(notifier.checkAndRotateZoneIfNeeded(DateTime(2026, 12, 16)), isNull);
    expect(activeId(), 'kitchen');
    expect(
      container.read(homeFlowProvider).settings.zoneRotationWeek,
      weekKey(nextMonday),
    );
  });

  test('ручной выбор держится до следующего понедельника', () {
    final notifier = flow();
    notifier.checkAndRotateZoneIfNeeded(monday);
    notifier.setActiveZone('living', wednesday);

    expect(notifier.checkAndRotateZoneIfNeeded(DateTime(2026, 12, 10)), isNull);
    expect(activeId(), 'living');

    expect(notifier.checkAndRotateZoneIfNeeded(nextMonday)?.id, 'entry');
    expect(activeId(), 'entry');

    notifier.enableAutoZoneRotation(false, nextMonday);
    expect(notifier.checkAndRotateZoneIfNeeded(mondayAfter), isNull);
    expect(activeId(), 'entry');

    notifier.enableAutoZoneRotation(true, mondayAfter);
    expect(notifier.checkAndRotateZoneIfNeeded(mondayAfter), isNull);
    expect(activeId(), 'entry');
    expect(
      container.read(homeFlowProvider).settings.zoneRotationWeek,
      weekKey(mondayAfter),
    );
  });

  test(
    'смена зоны не сбрасывает рутину, а новый день сбрасывает только её',
    () {
      final notifier = flow();
      final morningId = container.read(homeFlowProvider).morning.items.first.id;
      notifier.toggleRoutineItem(RoutineType.morning, morningId);
      notifier.toggleTask('entry', 'entry-1');
      notifier.checkAndRotateZoneIfNeeded(monday);
      notifier.checkAndRotateZoneIfNeeded(nextMonday);

      expect(activeId(), 'kitchen');
      expect(
        container.read(homeFlowProvider).morning.items.first.isDone,
        isTrue,
      );

      notifier.syncDay(DateTime(2026, 12, 15));
      expect(
        container.read(homeFlowProvider).morning.items.first.isDone,
        isFalse,
      );
      expect(activeId(), 'kitchen');
      expect(
        container.read(homeFlowProvider).zones.first.tasks.first.isDone,
        isTrue,
      );

      final restored = AppSettings.fromJson({
        'theme': 'dark',
        'languageCode': 'en',
      });
      expect(restored.autoZoneRotation, isTrue);
      expect(restored.zoneRotationWeek, isEmpty);
      expect(
        AppSettings.fromJson(
          restored.copyWith(autoZoneRotation: false).toJson(),
        ).autoZoneRotation,
        isFalse,
      );
    },
  );
}

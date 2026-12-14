import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/core/desk/desk_widget_payload.dart';
import 'package:home_flow/core/logic/day_flow.dart';
import 'package:home_flow/core/models/routine.dart';
import 'package:home_flow/core/providers/home_flow.dart';
import 'package:home_flow/core/storage/home_store.dart';

void main() {
  test('виджет берёт зону и шаги дня на языке приложения', () {
    final container = ProviderContainer(
      overrides: [homeStoreProvider.overrideWithValue(MemoryHomeStore())],
    );
    addTearDown(container.dispose);
    final now = DateTime.now();
    final flow = container.read(homeFlowProvider.notifier);

    final empty = deskWidgetPayload(container.read(homeFlowProvider), now);
    expect(empty.zoneName, 'Прихожая');
    expect(empty.caption, 'Зона недели');
    expect(empty.stepsLabel, '0 из 5');
    expect(empty.stepsZero, '0 из 5');
    expect(empty.progress, 0);
    expect(empty.timerLabel, '15 минут');
    expect(empty.dayKey, dayKey(now));

    final morningId = container.read(homeFlowProvider).morning.items.first.id;
    flow.toggleRoutineItem(RoutineType.morning, morningId);
    final one = deskWidgetPayload(container.read(homeFlowProvider), now);
    expect(one.stepsLabel, '1 из 5');
    expect(one.progress, 20);

    flow.setLanguage('en');
    flow.setActiveZone('kitchen');
    final english = deskWidgetPayload(container.read(homeFlowProvider), now);
    expect(english.zoneName, 'Kitchen');
    expect(english.caption, 'Zone of the week');
    expect(english.stepsLabel, '1 of 5');
    expect(english.timerLabel, '15 min');
    expect(english.stepsZero, '0 of 5');
  });

  test('пять шагов заполняют полоску, шестой не растягивает подпись', () {
    final container = ProviderContainer(
      overrides: [homeStoreProvider.overrideWithValue(MemoryHomeStore())],
    );
    addTearDown(container.dispose);
    final flow = container.read(homeFlowProvider.notifier);
    final now = DateTime.now();
    for (final item in container.read(homeFlowProvider).morning.items) {
      flow.toggleRoutineItem(RoutineType.morning, item.id);
    }
    flow.toggleTask('entry', 'entry-1');

    final payload = deskWidgetPayload(container.read(homeFlowProvider), now);
    expect(payload.stepsLabel, '5 из 5');
    expect(payload.progress, 100);
  });

  test('нажатие ведёт на таймер или на сегодня', () {
    expect(
      deskWidgetLocation(Uri.parse('homeflow://timer')),
      '/timer?minutes=15',
    );
    expect(deskWidgetLocation(Uri.parse('homeflow://home')), '/');
    expect(deskWidgetLocation(Uri.parse('https://example.com')), isNull);
    expect(deskWidgetLocation(null), isNull);
  });
}

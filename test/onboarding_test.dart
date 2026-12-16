import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/app.dart';
import 'package:home_flow/core/onboarding/onboarding_store.dart';
import 'package:home_flow/core/providers/home_flow.dart';
import 'package:home_flow/core/storage/home_store.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('онбординг только при первом запуске, пропуск ведёт на сегодня', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final seen = MemoryOnboardingStore();
    final store = MemoryHomeStore();
    await tester.pumpWidget(_app(seen, store));
    await tester.pumpAndSettle();

    expect(find.text('Тихий дом'), findsWidgets);
    expect(find.text('Пропустить'), findsOneWidget);

    await tester.tap(find.text('Пропустить'));
    await tester.pumpAndSettle();

    expect(find.text('Утренняя рутина'), findsOneWidget);
    expect(find.text('Пропустить'), findsNothing);
    expect(seen.seen, isTrue);

    await tester.pumpWidget(_app(seen, store));
    await tester.pumpAndSettle();
    expect(find.text('Пропустить'), findsNothing);
    expect(find.text('Утренняя рутина'), findsOneWidget);
  });

  testWidgets('пропуск оставляет рабочий демо-дом', (tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final seen = MemoryOnboardingStore();
    final store = MemoryHomeStore();
    await tester.pumpWidget(_app(seen, store));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Пропустить'));
    await tester.pumpAndSettle();

    final home = store.load();
    expect(home.zones, isNotEmpty);
    expect(home.activeZone, isNotNull);
    expect(home.morning.items, isNotEmpty);
    expect(home.evening.items, isNotEmpty);
    expect(find.text('Прихожая'), findsWidgets);
  });

  testWidgets('зоны из онбординга сохраняются после завершения', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final seen = MemoryOnboardingStore();
    final store = MemoryHomeStore();
    await tester.pumpWidget(_app(seen, store));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Начать'));
    await tester.pumpAndSettle();
    expect(find.text('Ваши зоны'), findsOneWidget);

    // Переименовываем первую зону через HomeFlow — UI диалога на узком списке
    // в тесте легко промахивается по hit-test; сохранение всё равно через тот же API.
    final container = ProviderScope.containerOf(
      tester.element(find.text('Ваши зоны')),
    );
    final firstId = container.read(homeFlowProvider).zones.first.id;
    container.read(homeFlowProvider.notifier).renameZone(firstId, 'Моя кухня');
    await tester.pumpAndSettle();
    expect(find.text('Моя кухня'), findsOneWidget);

    await tester.tap(find.text('Дальше'));
    await tester.pumpAndSettle();
    expect(find.text('Рутины'), findsOneWidget);

    // Отключаем вечер — пункты очищаются сразу в снимке.
    final eveningSwitch = find.byType(Switch).at(1);
    await tester.ensureVisible(eveningSwitch);
    await tester.tap(eveningSwitch);
    await tester.pumpAndSettle();
    expect(container.read(homeFlowProvider).evening.items, isEmpty);

    await tester.tap(find.text('Дальше'));
    await tester.pumpAndSettle();
    expect(find.text('Напоминания'), findsOneWidget);

    await tester.tap(find.text('Дальше'));
    await tester.pumpAndSettle();
    expect(find.text('Дом готов'), findsOneWidget);

    await tester.tap(find.text('Перейти к сегодня'));
    await tester.pumpAndSettle();

    expect(seen.seen, isTrue);
    expect(find.text('Утренняя рутина'), findsOneWidget);
    final saved = store.load();
    expect(saved.zones.first.name.ru, 'Моя кухня');
    expect(saved.evening.items, isEmpty);
    expect(saved.morning.items, isNotEmpty);

    await tester.pumpWidget(_app(seen, store));
    await tester.pumpAndSettle();
    expect(find.text('Пропустить'), findsNothing);
    expect(find.text('Моя кухня'), findsWidgets);
  });
}

Widget _app(OnboardingStore onboarding, HomeStore store) {
  return ProviderScope(
    overrides: [
      homeStoreProvider.overrideWithValue(store),
      onboardingStoreProvider.overrideWithValue(onboarding),
    ],
    child: const HomeFlowApp(),
  );
}

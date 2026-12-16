import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:home_flow/app.dart';
import 'package:home_flow/core/providers/home_flow.dart';
import 'package:home_flow/core/storage/home_store.dart';

void main() {
  testWidgets('сегодня открывается, отметка шага считается, зоны на месте', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [homeStoreProvider.overrideWithValue(MemoryHomeStore())],
        child: const HomeFlowApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Пропустить'));
    await tester.pumpAndSettle();

    expect(find.text('Утренняя рутина'), findsOneWidget);
    expect(find.text('15 минут'), findsOneWidget);
    expect(find.text('Пока ни одного шага'), findsOneWidget);

    await tester.ensureVisible(find.text('Заправить кровать'));
    await tester.tap(find.text('Заправить кровать'));
    await tester.pumpAndSettle();

    expect(find.text('1 маленький шаг'), findsOneWidget);

    await tester.tap(find.text('15 минут'));
    await tester.pumpAndSettle();
    expect(find.text('15:00'), findsOneWidget);
    expect(find.text('5 мин'), findsOneWidget);

    await tester.tap(find.text('Начать'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Пауза'), findsOneWidget);

    await tester.tap(find.text('Пауза'));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Зоны'));
    await tester.pumpAndSettle();
    expect(find.text('Кухня'), findsOneWidget);
    expect(find.text('Прихожая'), findsOneWidget);
    expect(find.text('Сейчас'), findsOneWidget);

    await tester.tap(find.text('Настройки'));
    await tester.pumpAndSettle();
    expect(find.text('English'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Добавить виджет'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Добавить виджет'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Сбросить прогресс').first,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Сбросить прогресс'), findsWidgets);
  });
}

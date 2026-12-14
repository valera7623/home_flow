import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/app.dart';
import 'package:home_flow/core/onboarding/onboarding_store.dart';
import 'package:home_flow/core/providers/home_flow.dart';
import 'package:home_flow/core/storage/home_store.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('вступление можно пропустить, и оно больше не открывается', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final seen = MemoryOnboardingStore();
    await tester.pumpWidget(_app(seen));
    await tester.pumpAndSettle();

    expect(find.text('Одна зона в фокусе'), findsOneWidget);
    expect(find.text('Пропустить'), findsOneWidget);

    await tester.tap(find.text('Дальше'));
    await tester.pumpAndSettle();
    expect(find.text('15 минут — и достаточно'), findsOneWidget);

    await tester.tap(find.text('Пропустить'));
    await tester.pumpAndSettle();

    expect(find.text('Утренняя рутина'), findsOneWidget);
    expect(find.text('Пропустить'), findsNothing);
    expect(seen.seen, isTrue);

    await tester.pumpWidget(_app(seen));
    await tester.pumpAndSettle();
    expect(find.text('Пропустить'), findsNothing);
    expect(find.text('Утренняя рутина'), findsOneWidget);
  });
}

Widget _app(OnboardingStore store) {
  return ProviderScope(
    overrides: [
      homeStoreProvider.overrideWithValue(MemoryHomeStore()),
      onboardingStoreProvider.overrideWithValue(store),
    ],
    child: const HomeFlowApp(),
  );
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/app.dart';
import 'package:home_flow/core/constants/app_info.dart';
import 'package:home_flow/core/onboarding/onboarding_store.dart';
import 'package:home_flow/core/providers/home_flow.dart';
import 'package:home_flow/core/storage/home_store.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('из настроек открывается политика данных', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeStoreProvider.overrideWithValue(MemoryHomeStore()),
          onboardingStoreProvider.overrideWithValue(
            MemoryOnboardingStore(seen: true),
          ),
        ],
        child: const HomeFlowApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Настройки'));
    await tester.pumpAndSettle();
    final policy = find.widgetWithText(ListTile, 'Политика данных');
    await tester.scrollUntilVisible(
      policy,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(policy);
    await tester.pumpAndSettle();

    expect(find.text('Кто обрабатывает данные'), findsOneWidget);
    expect(find.text(AppInfo.privacyContactEmail), findsOneWidget);
    expect(find.text('Открыть в браузере'), findsOneWidget);
  });
}

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/app.dart';
import 'package:home_flow/core/constants/app_info.dart';
import 'package:home_flow/core/onboarding/onboarding_store.dart';
import 'package:home_flow/core/providers/home_flow.dart';
import 'package:home_flow/core/storage/home_store.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final launched = <String>[];

  setUp(() {
    launched.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/url_launcher'),
      (call) async {
        if (call.method == 'launch' || call.method == 'launchUrl') {
          final args = call.arguments;
          if (args is Map && args['url'] is String) {
            launched.add(args['url'] as String);
          }
          return true;
        }
        if (call.method == 'canLaunch' || call.method == 'canLaunchUrl') {
          return true;
        }
        return null;
      },
    );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/url_launcher'),
      null,
    );
  });

  testWidgets('политика данных из настроек открывается в браузере', (
    tester,
  ) async {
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

    expect(launched, contains(AppInfo.privacyPolicyUrl));
    // Короткое нажатие не уводит на внутренний экран — только браузер.
    expect(find.text('Кто обрабатывает данные'), findsNothing);
  });
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/onboarding/onboarding_store.dart';
import 'core/providers/home_flow.dart';
import 'core/reminders/reminder_scheduler.dart';
import 'core/storage/home_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = await HiveHomeStore.open();
  final reminders = PluginReminderScheduler();
  // Часовой пояс и канал уведомлений. Разрешение пока не спрашиваем.
  await reminders.prepare();
  runApp(
    ProviderScope(
      overrides: [
        homeStoreProvider.overrideWithValue(store),
        onboardingStoreProvider.overrideWithValue(
          HiveOnboardingStore(store.box),
        ),
        reminderSchedulerProvider.overrideWithValue(reminders),
      ],
      child: const HomeFlowApp(),
    ),
  );
}

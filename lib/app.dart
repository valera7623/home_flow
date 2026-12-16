import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_flow/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'core/desk/desk_widget.dart';
import 'core/onboarding/onboarding_gate.dart';
import 'core/providers/home_flow.dart';
import 'core/reminders/reminder_binder.dart';
import 'core/storage/recovery_notice.dart';
import 'core/sync/sync_controller.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/timer/completion_feedback.dart';
import 'features/timer/timer_provider.dart';

class HomeFlowApp extends ConsumerWidget {
  const HomeFlowApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final settings = ref.watch(
      homeFlowProvider.select((state) => state.settings),
    );

    // Звук и вибрация живут здесь, а не на экране таймера:
    // круг может закончиться, даже если человек уже ушёл на «Сегодня».
    ref.listen(focusTimerProvider, (previous, next) {
      final justFinished = next.finished && previous?.finished != true;
      if (justFinished) {
        unawaited(playCompletionFeedback());
      }
    });

    return MaterialApp.router(
      builder: (context, child) => SyncBinder(
        child: ReminderBinder(
          child: DeskWidgetBinder(
            child: RecoveryNotice(
              child: OnboardingGate(child: child ?? const SizedBox.shrink()),
            ),
          ),
        ),
      ),
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      routerConfig: router,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: AppTheme.themeModeOf(settings.theme),
      locale: Locale(settings.languageCode),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      debugShowCheckedModeBanner: false,
    );
  }
}

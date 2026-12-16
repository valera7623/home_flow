import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/home_flow.dart';
import 'reminder_plan.dart';
import 'reminder_scheduler.dart';

/// План пересчитывается, когда меняются настройки, язык или имя активной зоны.
final reminderPlanProvider = Provider<ReminderPlan>((ref) {
  final settings = ref.watch(
    homeFlowProvider.select((state) => state.settings),
  );
  final zoneName = ref.watch(
    homeFlowProvider.select((state) {
      final zone = state.activeZone;
      return zone?.name.resolve(state.settings.languageCode) ?? '';
    }),
  );
  return ReminderPlan(settings: settings, zoneName: zoneName);
});

/// Следит за планом и просит планировщик поставить или снять уведомления.
/// После долгого сна, смены пояса или ручного времени — ставит заново.
class ReminderBinder extends ConsumerStatefulWidget {
  const ReminderBinder({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<ReminderBinder> createState() => _ReminderBinderState();
}

class _ReminderBinderState extends ConsumerState<ReminderBinder>
    with WidgetsBindingObserver {
  ReminderPlan? _applied;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // День мог смениться, пока приложение спало несколько суток.
      ref.read(homeFlowProvider.notifier).syncDay();
      unawaited(_resync(force: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ReminderPlan>(
      reminderPlanProvider,
      (previous, next) => unawaited(_resync()),
    );
    final plan = ref.watch(reminderPlanProvider);
    // Первый кадр listen не получает: ставим план один раз после сборки.
    if (_applied != plan) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_resync());
      });
    }
    return widget.child;
  }

  Future<void> _resync({bool force = false}) async {
    if (!mounted) {
      return;
    }
    final plan = ref.read(reminderPlanProvider);
    if (!force && _applied == plan) {
      return;
    }
    _applied = plan;
    final scheduler = ref.read(reminderSchedulerProvider);
    try {
      await scheduler.refreshTimezone();
      await scheduler.sync(plan);
    } on Object {
      // Ошибка уже в логе планировщика. Дом на экране остаётся.
    }
  }
}

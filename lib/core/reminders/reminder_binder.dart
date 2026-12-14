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
/// Сам ничего не рисует поверх экрана.
class ReminderBinder extends ConsumerStatefulWidget {
  const ReminderBinder({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<ReminderBinder> createState() => _ReminderBinderState();
}

class _ReminderBinderState extends ConsumerState<ReminderBinder> {
  ReminderPlan? _applied;

  @override
  Widget build(BuildContext context) {
    ref.listen<ReminderPlan>(
      reminderPlanProvider,
      (previous, next) => _push(next),
    );
    final plan = ref.watch(reminderPlanProvider);
    // Первый кадр listen не получает: ставим план один раз после сборки.
    if (_applied != plan) {
      final initial = plan;
      WidgetsBinding.instance.addPostFrameCallback((_) => _push(initial));
    }
    return widget.child;
  }

  void _push(ReminderPlan plan) {
    if (!mounted || _applied == plan) {
      return;
    }
    _applied = plan;
    unawaited(ref.read(reminderSchedulerProvider).sync(plan));
  }
}

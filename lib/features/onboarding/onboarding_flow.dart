import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_flow/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/calm_motion.dart';
import 'steps/done_step.dart';
import 'steps/reminders_step.dart';
import 'steps/routines_step.dart';
import 'steps/welcome_step.dart';
import 'steps/zones_step.dart';

/// Пять спокойных шагов первого запуска. Пропуск на любом экране оставляет
/// уже сохранённые правки и демо-дом в остальном.
class OnboardingFlow extends ConsumerStatefulWidget {
  const OnboardingFlow({required this.onDone, super.key});

  final VoidCallback onDone;

  static const stepCount = 5;

  @override
  ConsumerState<OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends ConsumerState<OnboardingFlow> {
  final _pages = PageController();
  var _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    _pages.animateToPage(
      index,
      duration: calmEnter,
      curve: Curves.easeOutCubic,
    );
  }

  void _next() {
    if (_index >= OnboardingFlow.stepCount - 1) {
      widget.onDone();
      return;
    }
    _goTo(_index + 1);
  }

  void _back() {
    if (_index <= 0) {
      return;
    }
    _goTo(_index - 1);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final last = _index >= OnboardingFlow.stepCount - 1;
    final first = _index == 0;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
          child: Column(
            children: [
              Row(
                children: [
                  if (!first)
                    TextButton(
                      onPressed: _back,
                      child: Text(l10n.onboardingBack),
                    )
                  else
                    const SizedBox(width: 88),
                  const Spacer(),
                  if (!last)
                    TextButton(
                      onPressed: widget.onDone,
                      child: Text(l10n.onboardingSkip),
                    )
                  else
                    const SizedBox(width: 88),
                ],
              ),
              const SizedBox(height: 4),
              _StepProgress(
                index: _index,
                total: OnboardingFlow.stepCount,
                label: l10n.onboardingStepOf(
                  _index + 1,
                  OnboardingFlow.stepCount,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: PageView(
                  controller: _pages,
                  onPageChanged: (index) => setState(() => _index = index),
                  children: [
                    WelcomeStep(onStart: _next),
                    const ZonesStep(),
                    const RoutinesStep(),
                    const RemindersStep(),
                    DoneStep(onFinish: widget.onDone),
                  ],
                ),
              ),
              if (!first && !last) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _next,
                    child: Text(l10n.onboardingNext),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StepProgress extends StatelessWidget {
  const _StepProgress({
    required this.index,
    required this.total,
    required this.label,
  });

  final int index;
  final int total;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final progress = (index + 1) / total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          textAlign: TextAlign.center,
          style: text.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 4,
            backgroundColor: scheme.surfaceContainerHighest,
            color: scheme.primary,
          ),
        ),
      ],
    );
  }
}

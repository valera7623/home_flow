import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_flow/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/logic/day_flow.dart';
import '../../core/widgets/calm_card.dart';
import '../../core/widgets/soft_progress.dart';
import 'timer_provider.dart';

class TimerScreen extends ConsumerStatefulWidget {
  const TimerScreen({required this.requestedMinutes, super.key});

  final int requestedMinutes;

  @override
  ConsumerState<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends ConsumerState<TimerScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(focusTimerProvider.notifier)
          .adoptRequest(widget.requestedMinutes);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final timer = ref.watch(focusTimerProvider);
    final scheme = Theme.of(context).colorScheme;
    final notifier = ref.read(focusTimerProvider.notifier);
    final locked = timer.isRunning || (!timer.pristine && !timer.finished);
    final hint = timer.finished
        ? l10n.enoughBody
        : timer.isRunning
        ? l10n.timerRunningHint
        : timer.pristine
        ? l10n.timerIdleHint
        : l10n.timerPausedHint;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.timer)),
      body: SafeArea(
        top: false,
        child: CalmWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final minutes in const [5, 10, 15])
                    ChoiceChip(
                      label: Text(l10n.minutesChip(minutes)),
                      selected: timer.totalMinutes == minutes,
                      onSelected: locked
                          ? null
                          : (_) => notifier.selectMinutes(minutes),
                    ),
                ],
              ),
              const SizedBox(height: 28),
              Center(
                child: SoftRing(
                  value: timer.remainingFraction,
                  size: 260,
                  stroke: 14,
                  // Пока круг идёт, дуга догоняет тики почти линейно.
                  duration: timer.isRunning
                      ? const Duration(milliseconds: 140)
                      : const Duration(milliseconds: 420),
                  curve: timer.isRunning ? Curves.linear : Curves.easeOutCubic,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      formatClock(timer.displaySeconds),
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                        color: scheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              if (timer.finished)
                Text(
                  l10n.enoughTitle,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              if (timer.finished) const SizedBox(height: 6),
              Text(
                timer.finished ? l10n.enoughBody : hint,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () {
                  if (timer.finished) {
                    notifier.discard();
                  } else if (timer.isRunning) {
                    notifier.pause();
                  } else {
                    notifier.start();
                  }
                },
                child: Text(
                  timer.finished
                      ? l10n.anotherRound
                      : timer.isRunning
                      ? l10n.pause
                      : timer.pristine
                      ? l10n.start
                      : l10n.resume,
                ),
              ),
              if (timer.isRunning || (!timer.pristine && !timer.finished))
                Center(
                  child: TextButton(
                    onPressed: () => _askToStop(context, ref),
                    child: Text(l10n.stop),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _StopChoice { mark, leave }

Future<void> _askToStop(BuildContext context, WidgetRef ref) async {
  ref.read(focusTimerProvider.notifier).pause();
  final l10n = AppLocalizations.of(context);
  final choice = await showDialog<_StopChoice>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(l10n.stopTitle),
        content: Text(l10n.stopBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, _StopChoice.leave),
            child: Text(l10n.leaveQuietly),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, _StopChoice.mark),
            child: Text(l10n.markDone),
          ),
        ],
      );
    },
  );
  if (!context.mounted || choice == null) {
    return;
  }
  if (choice == _StopChoice.mark) {
    ref.read(focusTimerProvider.notifier).markPartial();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.stepSaved)));
  } else {
    ref.read(focusTimerProvider.notifier).discard();
  }
  context.pop();
}

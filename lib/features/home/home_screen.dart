import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_flow/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/logic/day_flow.dart';
import '../../core/models/routine.dart';
import '../../core/models/zone.dart';
import '../../core/providers/home_flow.dart';
import '../../core/widgets/calm_card.dart';
import '../../core/widgets/calm_motion.dart';
import '../../core/widgets/soft_progress.dart';
import '../../core/widgets/step_tile.dart';
import '../../core/zone_icons.dart';
import '../timer/timer_provider.dart';
import '../zones/zones_provider.dart';
import 'home_providers.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _catchUp());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Если приложение открыли уже на следующий день — рутины тихо обновятся.
    if (state == AppLifecycleState.resumed) {
      _catchUp();
    }
  }

  /// Новый день сбрасывает рутины. Новый понедельник может сменить зону.
  void _catchUp() {
    final flow = ref.read(homeFlowProvider.notifier);
    flow.syncDay();
    final rotated = flow.checkAndRotateZoneIfNeeded();
    if (rotated == null || !mounted) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.newZoneWeek(rotated.name.resolve(language)))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final steps = ref.watch(dayStepsProvider);
    final morning = ref.watch(
      homeFlowProvider.select((state) => state.morning),
    );
    final evening = ref.watch(
      homeFlowProvider.select((state) => state.evening),
    );
    final zone = ref.watch(activeZoneProvider);
    final autoZone = ref.watch(
      homeFlowProvider.select((state) => state.settings.autoZoneRotation),
    );
    final timer = ref.watch(focusTimerProvider);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: CalmWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 36),
            children: [
              Text(
                l10n.appTitle,
                style: Theme.of(context).textTheme.labelLarge
                    ?.copyWith(color: scheme.primary),
              ),
              const SizedBox(height: 10),
              Text(
                _greeting(l10n, DateTime.now()),
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 10),
              Text(
                l10n.homeLead,
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 24),
              CalmAppear(child: _DayCard(steps: steps)),
              if (!timer.pristine && !timer.finished) ...[
                const SizedBox(height: 14),
                CalmAppear(
                  child: _TimerBanner(time: formatClock(timer.displaySeconds)),
                ),
              ],
              const SizedBox(height: 18),
              CalmAppear(
                index: 1,
                child: CalmPress(
                  scale: 1.02,
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => context.push('/timer?minutes=15'),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.timer_outlined),
                          const SizedBox(width: 10),
                          Flexible(child: Text(l10n.minutesButton)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                l10n.timerFocus,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              SectionLabel(l10n.morningRoutine),
              CalmAppear(
                index: 2,
                child: _RoutinePreview(
                  routine: morning,
                  language: language,
                  onOpen: () => context.push('/routine/morning'),
                  onToggle: (id) => ref
                      .read(homeFlowProvider.notifier)
                      .toggleRoutineItem(RoutineType.morning, id),
                ),
              ),
              SectionLabel(l10n.eveningRoutine),
              CalmAppear(
                index: 3,
                child: _RoutinePreview(
                  routine: evening,
                  language: language,
                  onOpen: () => context.push('/routine/evening'),
                  onToggle: (id) => ref
                      .read(homeFlowProvider.notifier)
                      .toggleRoutineItem(RoutineType.evening, id),
                ),
              ),
              SectionLabel(l10n.zoneOfWeek),
              if (zone != null)
                CalmAppear(
                  index: 4,
                  child: AnimatedSwitcher(
                    duration: calmEnter,
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: KeyedSubtree(
                      key: ValueKey(zone.id),
                      child: _ZonePreview(
                        zone: zone,
                        language: language,
                        showNextChange: autoZone,
                        onOpen: () => context.push('/zone/${zone.id}'),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

String _greeting(AppLocalizations l10n, DateTime now) {
  final hour = now.hour;
  if (hour < 5 || hour >= 22) {
    return l10n.goodNight;
  }
  if (hour < 12) {
    return l10n.goodMorning;
  }
  if (hour < 17) {
    return l10n.goodAfternoon;
  }
  return l10n.goodEvening;
}

String _mood(AppLocalizations l10n, int steps) {
  if (steps <= 0) {
    return l10n.dayZero;
  }
  if (dayFill(steps) >= 1) {
    return l10n.dayFull;
  }
  if (steps == 1) {
    return l10n.dayOne;
  }
  if (steps < 4) {
    return l10n.dayFew;
  }
  return l10n.dayMany;
}

class _DayCard extends StatelessWidget {
  const _DayCard({required this.steps});

  final int steps;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return CalmCard(
      child: Row(
        children: [
          SoftRing(
            value: dayFill(steps),
            child: Icon(
              steps == 0 ? Icons.spa_outlined : Icons.spa_rounded,
              color: scheme.primary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.dayProgress,
                  style: Theme.of(context).textTheme.labelLarge
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.stepsCount(steps),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  _mood(l10n, steps),
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TimerBanner extends StatelessWidget {
  const _TimerBanner({required this.time});

  final String time;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return CalmPress(
      child: Material(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/timer'),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Icon(Icons.timelapse_rounded, color: scheme.onPrimaryContainer),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l10n.timerBanner(time),
                    style: Theme.of(context).textTheme.bodyLarge
                        ?.copyWith(color: scheme.onPrimaryContainer),
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: scheme.onPrimaryContainer,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoutinePreview extends StatelessWidget {
  const _RoutinePreview({
    required this.routine,
    required this.language,
    required this.onOpen,
    required this.onToggle,
  });

  final Routine routine;
  final String language;
  final VoidCallback onOpen;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final visible = routine.items.take(3).toList();
    final hidden = routine.items.length - visible.length;

    return CalmCard(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (routine.items.isEmpty)
            InkWell(
              onTap: onOpen,
              borderRadius: BorderRadius.circular(16),
              child: CalmEmpty(
                title: l10n.emptyTitle,
                body: l10n.emptySteps,
                compact: true,
              ),
            )
          else ...[
            InkWell(
              onTap: onOpen,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 4, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.doneOf(routine.doneCount, routine.items.length),
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              child: SoftBar(value: routine.progress),
            ),
            for (final item in visible)
              StepTile(
                title: item.title.resolve(language),
                done: item.isDone,
                onChanged: (_) => onToggle(item.id),
              ),
            if (hidden > 0)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: onOpen,
                  child: Text(l10n.moreItems(hidden)),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _ZonePreview extends StatelessWidget {
  const _ZonePreview({
    required this.zone,
    required this.language,
    required this.showNextChange,
    required this.onOpen,
  });

  final Zone zone;
  final String language;
  final bool showNextChange;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final note = zone.tasks.isEmpty
        ? l10n.emptySteps
        : zone.doneCount == 0
        ? l10n.zoneStart
        : zone.doneCount == zone.tasks.length
        ? l10n.zoneCalm
        : l10n.zoneKeep;

    return CalmCard(
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(zoneIcon(zone.id), color: scheme.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  zone.name.resolve(language),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (zone.tasks.isNotEmpty)
                Text(
                  l10n.doneOf(zone.doneCount, zone.tasks.length),
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
            ],
          ),
          const SizedBox(height: 12),
          SoftBar(value: zone.progress),
          const SizedBox(height: 10),
          Text(
            note,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
          if (showNextChange) ...[
            const SizedBox(height: 6),
            Text(
              l10n.nextZoneChange,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}

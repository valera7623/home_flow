import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_flow/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/models/routine.dart';
import '../../../core/providers/home_flow.dart';
import '../../../core/widgets/calm_card.dart';

/// Утро и вечер можно оставить или мягко отключить (очистить список пунктов).
/// Включённые обратно пункты возвращаются из локального кэша шага.
class RoutinesStep extends ConsumerStatefulWidget {
  const RoutinesStep({super.key});

  @override
  ConsumerState<RoutinesStep> createState() => _RoutinesStepState();
}

class _RoutinesStepState extends ConsumerState<RoutinesStep> {
  List<RoutineItem>? _morningKept;
  List<RoutineItem>? _eveningKept;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final home = ref.watch(homeFlowProvider);
    final language = home.settings.languageCode;
    final morningOn = home.morning.items.isNotEmpty;
    final eveningOn = home.evening.items.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.onboardingRoutinesTitle, style: text.headlineSmall),
        const SizedBox(height: 8),
        Text(
          l10n.onboardingRoutinesBody,
          style: text.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView(
            children: [
              _RoutineCard(
                title: l10n.morningRoutine,
                enabled: morningOn,
                keepLabel: l10n.onboardingRoutineKeep,
                offLabel: l10n.onboardingRoutineOff,
                preview: [
                  for (final item in home.morning.items.take(3))
                    item.title.resolve(language),
                ],
                onChanged: (enabled) => _setRoutine(
                  RoutineType.morning,
                  enabled: enabled,
                  current: home.morning.items,
                  cache: _morningKept,
                  storeCache: (items) => _morningKept = items,
                ),
              ),
              const SizedBox(height: 12),
              _RoutineCard(
                title: l10n.eveningRoutine,
                enabled: eveningOn,
                keepLabel: l10n.onboardingRoutineKeep,
                offLabel: l10n.onboardingRoutineOff,
                preview: [
                  for (final item in home.evening.items.take(3))
                    item.title.resolve(language),
                ],
                onChanged: (enabled) => _setRoutine(
                  RoutineType.evening,
                  enabled: enabled,
                  current: home.evening.items,
                  cache: _eveningKept,
                  storeCache: (items) => _eveningKept = items,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _setRoutine(
    RoutineType type, {
    required bool enabled,
    required List<RoutineItem> current,
    required List<RoutineItem>? cache,
    required void Function(List<RoutineItem>?) storeCache,
  }) {
    final flow = ref.read(homeFlowProvider.notifier);
    if (!enabled) {
      if (current.isNotEmpty) {
        storeCache([...current]);
      }
      flow.setRoutineItems(type, const []);
      return;
    }
    final restore = cache ?? current;
    if (restore.isEmpty) {
      return;
    }
    flow.setRoutineItems(type, restore);
  }
}

class _RoutineCard extends StatelessWidget {
  const _RoutineCard({
    required this.title,
    required this.enabled,
    required this.keepLabel,
    required this.offLabel,
    required this.preview,
    required this.onChanged,
  });

  final String title;
  final bool enabled;
  final String keepLabel;
  final String offLabel;
  final List<String> preview;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return CalmCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: text.titleMedium)),
              Switch(value: enabled, onChanged: onChanged),
            ],
          ),
          Text(
            enabled ? keepLabel : offLabel,
            style: text.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
          ),
          if (enabled && preview.isNotEmpty) ...[
            const SizedBox(height: 10),
            for (final line in preview)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '· $line',
                  style: text.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

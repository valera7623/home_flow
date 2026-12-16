import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_flow/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers/home_flow.dart';
import '../../../core/widgets/calm_card.dart';
import '../../../core/widgets/edit_step_dialog.dart';
import '../../zones/zone_dialogs.dart';

/// Демо-зоны с лёгкой правкой: имя, удаление, добавление, выбор первой недели.
class ZonesStep extends ConsumerWidget {
  const ZonesStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final home = ref.watch(homeFlowProvider);
    final language = home.settings.languageCode;
    final flow = ref.read(homeFlowProvider.notifier);
    final canDelete = home.zones.length > 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.onboardingZonesTitle, style: text.headlineSmall),
        const SizedBox(height: 8),
        Text(
          l10n.onboardingZonesBody,
          style: text.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.onboardingZonesActiveHint,
          style: text.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ListView.separated(
            itemCount: home.zones.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final zone = home.zones[index];
              final name = zone.name.resolve(language);
              final active = zone.isActive;
              return CalmCard(
                padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
                onTap: () => flow.setActiveZone(zone.id),
                child: Row(
                  children: [
                    Icon(
                      active
                          ? Icons.check_circle_rounded
                          : Icons.circle_outlined,
                      color: active ? scheme.primary : scheme.outline,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(name, style: text.titleMedium),
                    ),
                    // Без Tooltip: онбординг живёт в builder MaterialApp без
                    // своего Overlay, а RawTooltip требует Overlay-предка.
                    IconButton(
                      onPressed: () => showEditStepDialog(
                        context,
                        initial: name,
                        title: l10n.renameZone,
                        hint: l10n.zoneNameHint,
                        onSave: (value) => flow.renameZone(zone.id, value),
                      ),
                      icon: Icon(
                        Icons.edit_outlined,
                        size: 20,
                        semanticLabel: l10n.renameZone,
                      ),
                    ),
                    if (canDelete)
                      IconButton(
                        onPressed: () async {
                          final ok = await confirmDeleteZone(context, name);
                          if (ok) {
                            flow.deleteZone(zone.id);
                          }
                        },
                        icon: Icon(
                          Icons.delete_outline,
                          size: 20,
                          semanticLabel: l10n.deleteZone,
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () async {
            final draft = await showAddZoneDialog(context);
            if (draft == null) {
              return;
            }
            final id = flow.addZone(draft.name);
            if (id != null && draft.makeActive) {
              flow.setActiveZone(id);
            }
          },
          icon: const Icon(Icons.add),
          label: Text(l10n.addZone),
        ),
      ],
    );
  }
}

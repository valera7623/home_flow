import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_flow/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/zone.dart';
import '../../core/providers/home_flow.dart';
import '../../core/widgets/calm_card.dart';
import '../../core/widgets/edit_step_dialog.dart';
import '../../core/widgets/soft_progress.dart';
import '../../core/zone_icons.dart';
import 'zone_dialogs.dart';
import 'zones_provider.dart';

class ZonesScreen extends ConsumerWidget {
  const ZonesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final zones = ref.watch(zonesProvider);
    final settings = ref.watch(
      homeFlowProvider.select((state) => state.settings),
    );
    final active = zones.where((zone) => zone.isActive).firstOrNull;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: CalmWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.zones,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.zonesLead,
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    if (active != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        l10n.autoZoneNow(active.name.resolve(language)),
                        style: Theme.of(context).textTheme.bodyLarge
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                    if (settings.autoZoneRotation) ...[
                      const SizedBox(height: 4),
                      Text(
                        l10n.nextZoneChange,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ReorderableListView.builder(
                  buildDefaultDragHandles: false,
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
                  itemCount: zones.length,
                  onReorderItem: (oldIndex, newIndex) {
                    final ids = [for (final zone in zones) zone.id];
                    final moved = ids.removeAt(oldIndex);
                    ids.insert(newIndex, moved);
                    ref.read(homeFlowProvider.notifier).reorderZones(ids);
                  },
                  proxyDecorator: (child, index, animation) {
                    return Material(
                      color: scheme.surfaceContainerLowest,
                      elevation: 1,
                      borderRadius: BorderRadius.circular(24),
                      child: child,
                    );
                  },
                  itemBuilder: (context, index) {
                    final zone = zones[index];
                    return Padding(
                      key: ValueKey(zone.id),
                      padding: const EdgeInsets.only(bottom: 14),
                      child: _ZoneCard(
                        zone: zone,
                        language: language,
                        canDrag: zones.length > 1,
                        index: index,
                        onOpen: () => context.push('/zone/${zone.id}'),
                        onRename: () => _renameZone(context, ref, zone.id),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: OutlinedButton(
                  onPressed: () => _addZone(context, ref),
                  child: Text(l10n.addZone),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ZoneCard extends StatelessWidget {
  const _ZoneCard({
    required this.zone,
    required this.language,
    required this.canDrag,
    required this.index,
    required this.onOpen,
    required this.onRename,
  });

  final Zone zone;
  final String language;
  final bool canDrag;
  final int index;
  final VoidCallback onOpen;
  final VoidCallback onRename;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return CalmCard(
      onTap: onOpen,
      onLongPress: onRename,
      padding: const EdgeInsets.fromLTRB(8, 14, 8, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (canDrag)
                ReorderableDragStartListener(
                  index: index,
                  child: Tooltip(
                    message: l10n.move,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Icon(
                        Icons.drag_handle_rounded,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              Icon(zoneIcon(zone.id), color: scheme.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  zone.name.resolve(language),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              if (zone.isActive)
                _Pill(label: l10n.activeNow)
              else if (zone.tasks.isNotEmpty)
                Text(
                  l10n.doneOf(zone.doneCount, zone.tasks.length),
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              IconButton(
                onPressed: onRename,
                tooltip: l10n.renameZone,
                icon: Icon(Icons.edit_outlined, color: scheme.onSurfaceVariant),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: SoftBar(value: zone.progress),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: scheme.onPrimaryContainer,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

Future<void> _addZone(BuildContext context, WidgetRef ref) async {
  final draft = await showAddZoneDialog(context);
  if (draft == null) {
    return;
  }
  final flow = ref.read(homeFlowProvider.notifier);
  final id = flow.addZone(draft.name);
  if (id != null && draft.makeActive) {
    flow.setActiveZone(id);
  }
}

Future<void> _renameZone(
  BuildContext context,
  WidgetRef ref,
  String zoneId,
) async {
  final l10n = AppLocalizations.of(context);
  final language = Localizations.localeOf(context).languageCode;
  final zone = ref
      .read(zonesProvider)
      .where((item) => item.id == zoneId)
      .firstOrNull;
  if (zone == null) {
    return;
  }
  await showEditStepDialog(
    context,
    initial: zone.name.resolve(language),
    title: l10n.renameZone,
    hint: l10n.zoneNameHint,
    onSave: (title) {
      ref.read(homeFlowProvider.notifier).renameZone(zoneId, title);
    },
  );
}

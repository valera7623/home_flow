import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_flow/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/zone.dart';
import '../../core/providers/home_flow.dart';
import '../../core/widgets/add_step_bar.dart';
import '../../core/widgets/calm_card.dart';
import '../../core/widgets/edit_step_dialog.dart';
import '../../core/widgets/step_list.dart';
import '../../core/zone_icons.dart';
import 'zone_dialogs.dart';
import 'zones_provider.dart';

class ZoneDetailScreen extends ConsumerWidget {
  const ZoneDetailScreen({required this.zoneId, super.key});

  final String zoneId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final zones = ref.watch(zonesProvider);
    final matches = zones.where((zone) => zone.id == zoneId);
    if (matches.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l10n.zoneMissing)),
      );
    }

    final zone = matches.first;
    final flow = ref.read(homeFlowProvider.notifier);
    final scheme = Theme.of(context).colorScheme;
    final note = zone.tasks.isEmpty
        ? l10n.emptySteps
        : zone.doneCount == 0
        ? l10n.zoneStart
        : zone.doneCount == zone.tasks.length
        ? l10n.zoneCalm
        : l10n.zoneKeep;

    return Scaffold(
      appBar: AppBar(
        title: Text(zone.name.resolve(language)),
        actions: [
          IconButton(
            tooltip: l10n.renameZone,
            onPressed: () => _renameZone(context, ref, zone.id),
            icon: const Icon(Icons.edit_outlined),
          ),
          if (zones.length > 1)
            IconButton(
              tooltip: l10n.deleteZone,
              onPressed: () => _deleteZone(context, ref, zone),
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: CalmWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(zoneIcon(zone.id), color: scheme.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            zone.isActive ? l10n.weeklyZoneHint : note,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ),
                      ],
                    ),
                    if (!zone.isActive)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: () => flow.setActiveZone(zone.id),
                          child: Text(l10n.makeActive),
                        ),
                      )
                    else
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          note,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: StepList(
                  entries: [
                    for (final task in zone.tasks)
                      StepListEntry(
                        id: task.id,
                        title: task.title.resolve(language),
                        done: task.isDone,
                      ),
                  ],
                  onToggle: (id) => flow.toggleTask(zone.id, id),
                  onDelete: (id) => flow.deleteTask(zone.id, id),
                  onReorder: (oldIndex, newIndex) =>
                      flow.reorderTasks(zone.id, oldIndex, newIndex),
                  onEdit: (index) => _editTask(context, ref, zone.id, index),
                  deleteLabel: l10n.delete,
                  editLabel: l10n.edit,
                  moveLabel: l10n.move,
                  emptyLabel: l10n.emptySteps,
                  emptyTitle: l10n.emptyTitle,
                ),
              ),
              AddStepBar(
                hint: l10n.newStepHint,
                actionLabel: l10n.addStep,
                onSubmit: (title) => flow.addTask(zone.id, title),
              ),
            ],
          ),
        ),
      ),
    );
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

Future<void> _deleteZone(BuildContext context, WidgetRef ref, Zone zone) async {
  final language = Localizations.localeOf(context).languageCode;
  final confirmed = await confirmDeleteZone(
    context,
    zone.name.resolve(language),
  );
  if (!confirmed || !context.mounted) {
    return;
  }
  ref.read(homeFlowProvider.notifier).deleteZone(zone.id);
  if (context.mounted) {
    context.pop();
  }
}

Future<void> _editTask(
  BuildContext context,
  WidgetRef ref,
  String zoneId,
  int index,
) async {
  final language = Localizations.localeOf(context).languageCode;
  final zones = ref.read(zonesProvider);
  final zone = zones.where((item) => item.id == zoneId).firstOrNull;
  if (zone == null || index < 0 || index >= zone.tasks.length) {
    return;
  }
  final id = zone.tasks[index].id;
  await showEditStepDialog(
    context,
    initial: zone.tasks[index].title.resolve(language),
    onSave: (title) {
      final freshZone = ref
          .read(zonesProvider)
          .where((item) => item.id == zoneId)
          .firstOrNull;
      final fresh = freshZone?.tasks.indexWhere((task) => task.id == id) ?? -1;
      if (fresh < 0) {
        return;
      }
      ref.read(homeFlowProvider.notifier).updateZoneTask(zoneId, fresh, title);
    },
  );
}

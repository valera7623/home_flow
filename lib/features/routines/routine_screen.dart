import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_flow/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/routine.dart';
import '../../core/providers/home_flow.dart';
import '../../core/widgets/add_step_bar.dart';
import '../../core/widgets/calm_card.dart';
import '../../core/widgets/edit_step_dialog.dart';
import '../../core/widgets/step_list.dart';
import 'routines_provider.dart';

class RoutineScreen extends ConsumerWidget {
  const RoutineScreen({required this.type, super.key});

  final RoutineType type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final routine = ref.watch(routineProvider(type));
    final flow = ref.read(homeFlowProvider.notifier);
    final title = type == RoutineType.morning
        ? l10n.morningRoutine
        : l10n.eveningRoutine;
    final lead = type == RoutineType.morning
        ? l10n.morningLead
        : l10n.eveningLead;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        top: false,
        child: CalmWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Text(
                  lead,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Expanded(
                child: StepList(
                  entries: [
                    for (final item in routine.items)
                      StepListEntry(
                        id: item.id,
                        title: item.title.resolve(language),
                        done: item.isDone,
                      ),
                  ],
                  onToggle: (id) => flow.toggleRoutineItem(type, id),
                  onDelete: (id) => flow.deleteRoutineItem(type, id),
                  onReorder: (oldIndex, newIndex) =>
                      flow.reorderRoutine(type, oldIndex, newIndex),
                  onEdit: (index) => _editItem(context, ref, type, index),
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
                onSubmit: (title) => flow.addRoutineItem(type, title),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _editItem(
  BuildContext context,
  WidgetRef ref,
  RoutineType type,
  int index,
) async {
  final language = Localizations.localeOf(context).languageCode;
  final items = ref.read(routineProvider(type)).items;
  if (index < 0 || index >= items.length) {
    return;
  }
  final id = items[index].id;
  await showEditStepDialog(
    context,
    initial: items[index].title.resolve(language),
    onSave: (title) {
      // Индекс берём заново: пока диалог открыт, список могли переставить.
      final fresh = ref
          .read(routineProvider(type))
          .items
          .indexWhere((item) => item.id == id);
      if (fresh < 0) {
        return;
      }
      ref
          .read(homeFlowProvider.notifier)
          .updateRoutineItem(
            type == RoutineType.evening ? 'evening' : 'morning',
            fresh,
            title,
          );
    },
  );
}

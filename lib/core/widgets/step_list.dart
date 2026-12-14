import 'package:material_ui/material_ui.dart';

import 'calm_card.dart';
import 'step_tile.dart';

class StepListEntry {
  const StepListEntry({
    required this.id,
    required this.title,
    required this.done,
  });

  final String id;
  final String title;
  final bool done;
}

/// Чек-лист: отметить, переименовать, удалить, поменять порядок.
class StepList extends StatelessWidget {
  const StepList({
    required this.entries,
    required this.onToggle,
    required this.onDelete,
    required this.onReorder,
    required this.deleteLabel,
    required this.moveLabel,
    required this.emptyLabel,
    this.emptyTitle,
    this.onEdit,
    this.editLabel,
    super.key,
  });

  final List<StepListEntry> entries;
  final ValueChanged<String> onToggle;
  final ValueChanged<String> onDelete;
  final void Function(int oldIndex, int newIndex) onReorder;
  final void Function(int index)? onEdit;
  final String deleteLabel;
  final String moveLabel;
  final String emptyLabel;
  final String? emptyTitle;
  final String? editLabel;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return Center(
        child: CalmEmpty(
          title: emptyTitle ?? emptyLabel,
          body: emptyTitle == null ? '' : emptyLabel,
        ),
      );
    }

    final scheme = Theme.of(context).colorScheme;
    final canDrag = entries.length > 1;
    return ReorderableListView.builder(
      buildDefaultDragHandles: false,
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      itemCount: entries.length,
      onReorderItem: onReorder,
      proxyDecorator: (child, index, animation) {
        return Material(
          color: scheme.surfaceContainerLowest,
          elevation: 1,
          borderRadius: BorderRadius.circular(16),
          child: child,
        );
      },
      itemBuilder: (context, index) {
        final entry = entries[index];
        return StepTile(
          key: ValueKey(entry.id),
          title: entry.title,
          done: entry.done,
          onChanged: (_) => onToggle(entry.id),
          onDelete: () => onDelete(entry.id),
          deleteLabel: deleteLabel,
          onEdit: onEdit == null ? null : () => onEdit!(index),
          editLabel: editLabel,
          dragIndex: canDrag ? index : null,
          moveLabel: moveLabel,
        );
      },
    );
  }
}

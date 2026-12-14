import 'package:material_ui/material_ui.dart';

import 'calm_motion.dart';

/// Строка чек-листа. Отмеченное не зачёркивается — просто становится тише.
class StepTile extends StatelessWidget {
  const StepTile({
    required this.title,
    required this.done,
    required this.onChanged,
    this.onDelete,
    this.deleteLabel,
    this.onEdit,
    this.editLabel,
    this.dragIndex,
    this.moveLabel,
    super.key,
  });

  final String title;
  final bool done;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onDelete;
  final String? deleteLabel;
  final VoidCallback? onEdit;
  final String? editLabel;
  final int? dragIndex;
  final String? moveLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme.bodyLarge
        ?.copyWith(color: done ? scheme.onSurfaceVariant : scheme.onSurface);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          if (!done) {
            calmHaptic();
          }
          onChanged(!done);
        },
        onLongPress: onEdit,
        borderRadius: BorderRadius.circular(16),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Row(
              children: [
                if (dragIndex != null)
                  ReorderableDragStartListener(
                    index: dragIndex!,
                    child: Tooltip(
                      message: moveLabel ?? '',
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(
                          Icons.drag_handle_rounded,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                _RoundCheck(done: done),
                const SizedBox(width: 12),
                Expanded(child: Text(title, style: text)),
                if (onEdit != null)
                  IconButton(
                    onPressed: onEdit,
                    tooltip: editLabel,
                    icon: Icon(
                      Icons.edit_outlined,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                if (onDelete != null)
                  IconButton(
                    onPressed: onDelete,
                    tooltip: deleteLabel,
                    icon: Icon(
                      Icons.close_rounded,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundCheck extends StatelessWidget {
  const _RoundCheck({required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedContainer(
      duration: calmExit,
      curve: Curves.easeOutCubic,
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? scheme.primary : Colors.transparent,
        border: Border.all(
          color: done ? scheme.primary : scheme.outline,
          width: 1.6,
        ),
      ),
      child: AnimatedScale(
        scale: done ? 1 : 0.5,
        duration: calmExit,
        curve: Curves.easeOutCubic,
        child: Icon(
          Icons.check_rounded,
          size: 18,
          color: done ? scheme.onPrimary : Colors.transparent,
        ),
      ),
    );
  }
}

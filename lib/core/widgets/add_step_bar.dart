import 'package:material_ui/material_ui.dart';

class AddStepBar extends StatefulWidget {
  const AddStepBar({
    required this.hint,
    required this.actionLabel,
    required this.onSubmit,
    super.key,
  });

  final String hint;
  final String actionLabel;
  final ValueChanged<String> onSubmit;

  @override
  State<AddStepBar> createState() => _AddStepBarState();
}

class _AddStepBarState extends State<AddStepBar> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      return;
    }
    widget.onSubmit(text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(hintText: widget.hint),
              ),
            ),
            const SizedBox(width: 4),
            IconButton.filledTonal(
              onPressed: _submit,
              tooltip: widget.actionLabel,
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

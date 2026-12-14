import 'package:home_flow/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Простой диалог смены формулировки. Пустой текст не возвращает.
Future<void> showEditStepDialog(
  BuildContext context, {
  required String initial,
  required ValueChanged<String> onSave,
  String? title,
  String? hint,
}) async {
  final result = await showDialog<String>(
    context: context,
    builder: (context) =>
        _EditStepDialog(initial: initial, title: title, hint: hint),
  );
  if (result == null || !context.mounted) {
    return;
  }
  final text = result.trim();
  if (text.isEmpty) {
    return;
  }
  onSave(text);
}

class _EditStepDialog extends StatefulWidget {
  const _EditStepDialog({required this.initial, this.title, this.hint});

  final String initial;
  final String? title;
  final String? hint;

  @override
  State<_EditStepDialog> createState() => _EditStepDialogState();
}

class _EditStepDialogState extends State<_EditStepDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void initState() {
    super.initState();
    _controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: widget.initial.length,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => Navigator.pop(context, _controller.text);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title ?? l10n.editStepTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(hintText: widget.hint ?? l10n.newStepHint),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(l10n.save)),
      ],
    );
  }
}

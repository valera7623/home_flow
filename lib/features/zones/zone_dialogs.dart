import 'package:home_flow/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Имя и желание сразу сделать зону активной. Пустое имя не возвращается.
class NewZoneDraft {
  const NewZoneDraft({required this.name, required this.makeActive});

  final String name;
  final bool makeActive;
}

Future<NewZoneDraft?> showAddZoneDialog(BuildContext context) {
  return showDialog<NewZoneDraft>(
    context: context,
    builder: (context) => const _AddZoneDialog(),
  );
}

class _AddZoneDialog extends StatefulWidget {
  const _AddZoneDialog();

  @override
  State<_AddZoneDialog> createState() => _AddZoneDialogState();
}

class _AddZoneDialogState extends State<_AddZoneDialog> {
  final TextEditingController _controller = TextEditingController();
  var _makeActive = false;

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
    Navigator.pop(context, NewZoneDraft(name: text, makeActive: _makeActive));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canSave = _controller.text.trim().isNotEmpty;
    return AlertDialog(
      title: Text(l10n.addZone),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(hintText: l10n.zoneNameHint),
          ),
          const SizedBox(height: 8),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _makeActive,
            onChanged: (value) => setState(() => _makeActive = value ?? false),
            title: Text(l10n.makeActive),
            controlAffinity: ListTileControlAffinity.leading,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: canSave ? _submit : null,
          child: Text(l10n.addStep),
        ),
      ],
    );
  }
}

/// Подтверждение. Задачи зоны уходят вместе с ней.
Future<bool> confirmDeleteZone(BuildContext context, String name) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(l10n.deleteZoneTitle),
        content: Text(l10n.deleteZoneBody(name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      );
    },
  );
  return confirmed == true;
}

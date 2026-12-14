import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_flow/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/providers/home_flow.dart';
import '../../core/storage/home_backup.dart';

/// Отдаёт JSON системному окну «поделиться». Отмена листа ничего не пишет.
Future<void> exportHomeFile(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final now = DateTime.now();
  final name = backupFileName(now);
  final bytes = utf8.encode(encodeHomeBackup(ref.read(homeFlowProvider), now));
  try {
    final result = await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(bytes, mimeType: 'application/json', name: name),
        ],
        fileNameOverrides: [name],
        subject: name,
      ),
    );
    if (!context.mounted || result.status == ShareResultStatus.dismissed) {
      return;
    }
    _snack(context, l10n.homeExported);
  } on Object {
    if (!context.mounted) {
      return;
    }
    _snack(context, l10n.backupShareFailed);
  }
}

/// Выбор файла, спокойный отказ, если это не дом, и замена только после согласия.
Future<void> importHomeFile(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  List<PlatformFile> picked;
  try {
    picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
  } on Object {
    if (context.mounted) {
      _snack(context, l10n.backupRejected);
    }
    return;
  }
  if (picked.isEmpty || !context.mounted) {
    return;
  }

  String text;
  try {
    text = utf8.decode(await picked.first.readAsBytes());
  } on Object {
    if (context.mounted) {
      _snack(context, l10n.backupRejected);
    }
    return;
  }
  final home = decodeHomeBackup(text);
  if (!context.mounted) {
    return;
  }
  if (home == null) {
    _snack(context, l10n.backupRejected);
    return;
  }

  final replace = await showDialog<bool>(
    context: context,
    builder: (context) {
      final dialogL10n = AppLocalizations.of(context);
      return AlertDialog(
        title: Text(dialogL10n.importTitle),
        content: Text(dialogL10n.importBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(dialogL10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(dialogL10n.importConfirm),
          ),
        ],
      );
    },
  );
  if (replace != true || !context.mounted) {
    return;
  }
  ref.read(homeFlowProvider.notifier).importBackup(home);
  _snack(context, l10n.homeImported);
}

void _snack(BuildContext context, String text) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

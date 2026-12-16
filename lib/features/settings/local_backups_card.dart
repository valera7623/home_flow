import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_flow/l10n/generated/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/providers/home_flow.dart';
import '../../core/storage/home_store.dart';
import '../../core/widgets/calm_card.dart';

/// Локальные копии в Hive. Не путать с файлом «Экспортировать дом».
class LocalBackupsCard extends ConsumerStatefulWidget {
  const LocalBackupsCard({super.key});

  @override
  ConsumerState<LocalBackupsCard> createState() => _LocalBackupsCardState();
}

class _LocalBackupsCardState extends ConsumerState<LocalBackupsCard> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final backups = ref.read(homeStoreProvider).listBackups();
    final language = Localizations.localeOf(context).toString();
    final format = DateFormat.yMMMd(language).add_Hm();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(l10n.localBackups),
        CalmCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.localBackupsLead,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _create,
                child: Text(l10n.createLocalBackup),
              ),
              if (backups.isEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.localBackupsEmpty,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ] else ...[
                const SizedBox(height: 8),
                for (final item in backups)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.localBackupSlot(item.index)),
                    subtitle: Text(
                      item.savedAt.millisecondsSinceEpoch == 0
                          ? l10n.localBackupUnknownTime
                          : format.format(item.savedAt),
                    ),
                    trailing: TextButton(
                      onPressed: () => _restore(item),
                      child: Text(l10n.restoreLocalBackup),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _create() async {
    final l10n = AppLocalizations.of(context);
    final ok = await ref.read(homeFlowProvider.notifier).createLocalBackup();
    if (!mounted) {
      return;
    }
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok ? l10n.localBackupCreated : l10n.localBackupCreateFailed,
        ),
      ),
    );
  }

  Future<void> _restore(SnapshotBackupInfo item) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        final dialog = AppLocalizations.of(context);
        return AlertDialog(
          title: Text(dialog.restoreLocalTitle),
          content: Text(dialog.restoreLocalBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(dialog.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(dialog.restoreLocalConfirm),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) {
      return;
    }
    final ok = await ref
        .read(homeFlowProvider.notifier)
        .restoreFromBackup(item.index);
    if (!mounted) {
      return;
    }
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok ? l10n.localBackupRestored : l10n.localBackupRestoreFailed,
        ),
      ),
    );
  }
}

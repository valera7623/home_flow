import 'package:home_flow/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_info.dart';
import '../../core/system/open_url.dart';

/// Спокойный экран политики: краткий текст и кнопка во внешний браузер
/// (как в семейном бюджете / ЖКХ / авто-учёте).
class DataPolicyScreen extends StatelessWidget {
  const DataPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasUrl = AppInfo.privacyPolicyUrl.trim().isNotEmpty;
    final sections = [
      (l10n.dataPolicyWhoTitle, l10n.dataPolicyWhoBody),
      (l10n.dataPolicyWhatTitle, l10n.dataPolicyWhatBody),
      (l10n.dataPolicyPermissionsTitle, l10n.dataPolicyPermissionsBody),
      (l10n.dataPolicyShareTitle, l10n.dataPolicyShareBody),
      (l10n.dataPolicyRetentionTitle, l10n.dataPolicyRetentionBody),
      (l10n.dataPolicyLimitTitle, l10n.dataPolicyLimitBody),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.dataPolicy)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(
            l10n.dataPolicyUpdated(AppInfo.privacyPolicyUpdated),
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          if (hasUrl) ...[
            FilledButton.tonal(
              key: const Key('open-privacy-url'),
              onPressed: () => _openBrowser(context, l10n),
              child: Text(l10n.dataPolicyOpenUrl),
            ),
            const SizedBox(height: 8),
            Text(
              AppInfo.privacyPolicyUrl,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
          ],
          for (final section in sections) ...[
            Text(section.$1, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(section.$2, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 20),
          ],
          Text(l10n.dataPolicyContact, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          const SelectableText(AppInfo.privacyContactEmail),
          const SizedBox(height: 16),
          OutlinedButton(
            key: const Key('write-privacy-email'),
            onPressed: () => openExternalUrl(
              'mailto:${AppInfo.privacyContactEmail}?subject=${Uri.encodeComponent(l10n.dataPolicyMailSubject)}',
            ),
            child: Text(l10n.dataPolicyWrite),
          ),
        ],
      ),
    );
  }

  Future<void> _openBrowser(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final opened = await openPrivacyPolicyInBrowser();
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.dataPolicyOpenFailed)),
      );
    }
  }
}

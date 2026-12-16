import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_flow/l10n/generated/app_localizations.dart';
import 'package:home_widget/home_widget.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/desk/desk_widget.dart';

import '../../core/models/app_settings.dart';
import '../../core/models/zone.dart';
import '../../core/providers/home_flow.dart';
import '../../core/models/home_reminder.dart';
import '../../core/reminders/reminder_scheduler.dart';
import '../../core/system/android_system.dart';
import '../../core/system/open_url.dart';
import 'home_backup_actions.dart';
import 'local_backups_card.dart';
import 'reminder_editor.dart';
import 'stability_card.dart';
import '../../core/widgets/calm_card.dart';
import '../zones/zones_provider.dart';
import 'sync_card.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final settings = ref.watch(
      homeFlowProvider.select((state) => state.settings),
    );
    final zones = ref.watch(zonesProvider);
    final flow = ref.read(homeFlowProvider.notifier);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: CalmWidth(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 36),
            children: [
              Text(
                l10n.settings,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.settingsLead,
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              SectionLabel(l10n.activeZone),
              CalmCard(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    for (final zone in zones)
                      ListTile(
                        title: Text(zone.name.resolve(language)),
                        trailing: zone.isActive
                            ? Icon(Icons.check_rounded, color: scheme.primary)
                            : null,
                        onTap: () => flow.setActiveZone(zone.id),
                      ),
                    ListTile(
                      title: Text(l10n.autoZoneRotation),
                      subtitle: Text(
                        settings.autoZoneRotation
                            ? '${l10n.autoZoneNow(_activeName(zones, language))}\n${l10n.nextZoneChange}'
                            : l10n.autoZoneNow(_activeName(zones, language)),
                      ),
                      trailing: Switch(
                        value: settings.autoZoneRotation,
                        onChanged: (value) =>
                            flow.enableAutoZoneRotation(value),
                      ),
                    ),
                  ],
                ),
              ),
              SectionLabel(l10n.appearance),
              CalmCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.theme,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChoiceChip(
                          label: Text(l10n.themeLight),
                          selected: settings.theme == AppThemePref.light,
                          onSelected: (_) => flow.setTheme(AppThemePref.light),
                        ),
                        ChoiceChip(
                          label: Text(l10n.themeDark),
                          selected: settings.theme == AppThemePref.dark,
                          onSelected: (_) => flow.setTheme(AppThemePref.dark),
                        ),
                        ChoiceChip(
                          label: Text(l10n.themeSystem),
                          selected: settings.theme == AppThemePref.system,
                          onSelected: (_) => flow.setTheme(AppThemePref.system),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      l10n.language,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChoiceChip(
                          label: Text(l10n.russian),
                          selected: settings.languageCode == 'ru',
                          onSelected: (_) => flow.setLanguage('ru'),
                        ),
                        ChoiceChip(
                          label: Text(l10n.english),
                          selected: settings.languageCode == 'en',
                          onSelected: (_) => flow.setLanguage('en'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SectionLabel(l10n.reminders),
              CalmCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.remindersLead,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 4),
                    for (final reminder in settings.reminders)
                      _ReminderTile(
                        title: reminderListTitle(reminder, l10n),
                        subtitle:
                            '${reminderDaysLabel(l10n, reminder.weekdays)} · ${_clock(context, reminder.hour, reminder.minute)}',
                        enabled: reminder.enabled,
                        onChanged: (value) => _toggleReminder(
                          context,
                          ref,
                          value,
                          (enabled) => flow.updateReminder(
                            reminder.copyWith(enabled: enabled),
                          ),
                        ),
                        onOpen: () => openReminderEditor(
                          context,
                          ref,
                          existing: reminder,
                        ),
                      ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: () {
                        if (settings.reminders.length >=
                            HomeReminder.maxCount) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.reminderLimit)),
                          );
                          return;
                        }
                        openReminderEditor(context, ref);
                      },
                      child: Text(l10n.addReminder),
                    ),
                  ],
                ),
              ),
              const StabilityCard(),
              SectionLabel(l10n.deskWidget),
              CalmCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.deskWidgetLead,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.deskWidgetHint,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => _pinDeskWidget(context),
                      child: Text(l10n.addDeskWidget),
                    ),
                  ],
                ),
              ),
              const SyncCard(),
              const LocalBackupsCard(),
              SectionLabel(l10n.data),
              CalmCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.backupLead,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => exportHomeFile(context, ref),
                      child: Text(l10n.exportHome),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton(
                      onPressed: () => importHomeFile(context, ref),
                      child: Text(l10n.importHome),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      l10n.resetProgress,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.resetBody,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => _confirmReset(context, ref),
                      child: Text(l10n.resetProgress),
                    ),
                    const SizedBox(height: 20),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.privacy_tip_outlined),
                      title: Text(l10n.dataPolicy),
                      subtitle: Text(l10n.dataPolicyLead),
                      trailing: const Icon(Icons.open_in_browser_outlined),
                      // Как ожидает модерация: публичная HTML-страница во внешнем браузере.
                      onTap: () => _openDataPolicy(context),
                      onLongPress: () => context.push('/data-policy'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Короткое нажатие — браузер; долгое — локальный текст на экране.
Future<void> _openDataPolicy(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final opened = await openPrivacyPolicyInBrowser();
  if (!opened && context.mounted) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.dataPolicyOpenFailed),
        action: SnackBarAction(
          label: l10n.dataPolicy,
          onPressed: () => context.push('/data-policy'),
        ),
      ),
    );
  }
}

String _clock(BuildContext context, int hour, int minute) {
  return MaterialLocalizations.of(context).formatTimeOfDay(
    TimeOfDay(hour: hour, minute: minute),
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
}

/// Включение спрашивает разрешение. Без него переключатель не включаем.
Future<void> _toggleReminder(
  BuildContext context,
  WidgetRef ref,
  bool enabled,
  ValueChanged<bool> save,
) async {
  if (enabled) {
    final scheduler = ref.read(reminderSchedulerProvider);
    final allowed = await scheduler.requestPermission();
    if (!allowed) {
      if (context.mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.reminderPermission),
            action: SnackBarAction(
              label: l10n.openAppSettings,
              onPressed: () {
                // На оболочках разрешение часто прячется в карточке приложения.
                androidSystem.openAppSettings();
              },
            ),
          ),
        );
      }
      return;
    }
    // Точные будильники не обязательны: без них сигнал может прийти чуть позже.
    await scheduler.requestExactAlarms();
  }
  if (!context.mounted) {
    return;
  }
  save(enabled);
}

class _ReminderTile extends StatelessWidget {
  const _ReminderTile({
    required this.title,
    required this.subtitle,
    required this.enabled,
    required this.onChanged,
    required this.onOpen,
  });

  final String title;
  final String subtitle;
  final bool enabled;
  final ValueChanged<bool> onChanged;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: scheme.onSurfaceVariant),
      ),
      trailing: Switch(value: enabled, onChanged: onChanged),
      onTap: onOpen,
    );
  }
}

Future<void> _pinDeskWidget(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  try {
    final supported = await HomeWidget.isRequestPinWidgetSupported();
    if (supported == true) {
      await HomeWidget.requestPinWidget(
        qualifiedAndroidName: deskWidgetAndroidName,
      );
      return;
    }
  } catch (_) {
    // На рабочем столе без поддержки закрепления остаётся ручной путь.
  }
  if (!context.mounted) {
    return;
  }
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(l10n.deskWidgetHint)));
}

String _activeName(List<Zone> zones, String language) {
  for (final zone in zones) {
    if (zone.isActive) {
      return zone.name.resolve(language);
    }
  }
  return '';
}

Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(l10n.resetTitle),
        content: Text(l10n.resetBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.resetConfirm),
          ),
        ],
      );
    },
  );
  if (confirmed != true || !context.mounted) {
    return;
  }
  ref.read(homeFlowProvider.notifier).resetProgress();
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(l10n.progressCleared)));
}

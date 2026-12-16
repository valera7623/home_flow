import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_flow/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/reminders/reminder_scheduler.dart';
import '../../../core/system/android_system.dart';
import '../../../core/providers/home_flow.dart';
import '../../../core/widgets/calm_card.dart';

/// Мягкое предложение включить утро/вечер. Без давления — можно пропустить.
class RemindersStep extends ConsumerWidget {
  const RemindersStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final settings = ref.watch(
      homeFlowProvider.select((state) => state.settings),
    );
    final flow = ref.read(homeFlowProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.onboardingRemindersTitle, style: text.headlineSmall),
        const SizedBox(height: 8),
        Text(
          l10n.onboardingRemindersBody,
          style: text.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView(
            children: [
              _ReminderCard(
                title: l10n.morningReminder,
                enabled: settings.morningReminder,
                hour: settings.morningHour,
                minute: settings.morningMinute,
                timeLabel: l10n.onboardingReminderTime,
                onToggle: (enabled) => _toggle(
                  context,
                  ref,
                  enabled: enabled,
                  apply: (value) => flow.setMorningReminder(enabled: value),
                ),
                onPickTime: () => _pickTime(
                  context,
                  hour: settings.morningHour,
                  minute: settings.morningMinute,
                  onPicked: (h, m) => flow.setMorningReminder(
                    enabled: settings.morningReminder,
                    hour: h,
                    minute: m,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _ReminderCard(
                title: l10n.eveningReminder,
                enabled: settings.eveningReminder,
                hour: settings.eveningHour,
                minute: settings.eveningMinute,
                timeLabel: l10n.onboardingReminderTime,
                onToggle: (enabled) => _toggle(
                  context,
                  ref,
                  enabled: enabled,
                  apply: (value) => flow.setEveningReminder(enabled: value),
                ),
                onPickTime: () => _pickTime(
                  context,
                  hour: settings.eveningHour,
                  minute: settings.eveningMinute,
                  onPicked: (h, m) => flow.setEveningReminder(
                    enabled: settings.eveningReminder,
                    hour: h,
                    minute: m,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

Future<void> _toggle(
  BuildContext context,
  WidgetRef ref, {
  required bool enabled,
  required ValueChanged<bool> apply,
}) async {
  if (!enabled) {
    apply(false);
    return;
  }
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  final allowed = await ref.read(reminderSchedulerProvider).requestPermission();
  if (!allowed) {
    // Разрешения нет — не включаем и спокойно подсказываем путь в настройки.
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.reminderPermission),
        action: SnackBarAction(
          label: l10n.openAppSettings,
          onPressed: androidSystem.openAppSettings,
        ),
      ),
    );
    return;
  }
  apply(true);
}

Future<void> _pickTime(
  BuildContext context, {
  required int hour,
  required int minute,
  required void Function(int hour, int minute) onPicked,
}) async {
  final picked = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: hour, minute: minute),
  );
  if (picked == null) {
    return;
  }
  onPicked(picked.hour, picked.minute);
}

class _ReminderCard extends StatelessWidget {
  const _ReminderCard({
    required this.title,
    required this.enabled,
    required this.hour,
    required this.minute,
    required this.timeLabel,
    required this.onToggle,
    required this.onPickTime,
  });

  final String title;
  final bool enabled;
  final int hour;
  final int minute;
  final String timeLabel;
  final ValueChanged<bool> onToggle;
  final VoidCallback onPickTime;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final clock = TimeOfDay(hour: hour, minute: minute).format(context);

    return CalmCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: text.titleMedium)),
              Switch(value: enabled, onChanged: onToggle),
            ],
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: onPickTime,
            style: TextButton.styleFrom(
              alignment: Alignment.centerLeft,
              foregroundColor: scheme.primary,
              padding: EdgeInsets.zero,
            ),
            child: Text('$timeLabel · $clock'),
          ),
        ],
      ),
    );
  }
}

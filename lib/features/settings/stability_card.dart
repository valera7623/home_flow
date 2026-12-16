import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_flow/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/reminders/reminder_scheduler.dart';
import '../../core/reminders/reminder_status.dart';
import '../../core/system/android_system.dart';
import '../../core/widgets/calm_card.dart';

/// Подсказки для OEM-оболочек и тихая диагностика уведомлений.
class StabilityCard extends ConsumerStatefulWidget {
  const StabilityCard({super.key});

  @override
  ConsumerState<StabilityCard> createState() => _StabilityCardState();
}

class _StabilityCardState extends ConsumerState<StabilityCard> {
  ReminderStatus _status = ReminderStatus.unknown;
  var _loading = true;
  var _diagnosticsOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reload());
  }

  Future<void> _reload() async {
    final status = await ref.read(reminderSchedulerProvider).status();
    if (!mounted) {
      return;
    }
    setState(() {
      _status = status;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(l10n.stability),
        CalmCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.stabilityLead,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  final ok = await ref
                      .read(reminderSchedulerProvider)
                      .requestExactAlarms();
                  await _reload();
                  if (!mounted) {
                    return;
                  }
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        ok
                            ? l10n.exactAlarmsGranted
                            : l10n.exactAlarmsNotGranted,
                      ),
                    ),
                  );
                },
                child: Text(l10n.allowExactAlarms),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () async {
                  final opened = await androidSystem.openBatterySettings();
                  if (!context.mounted) {
                    return;
                  }
                  if (!opened) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.systemSettingsFailed)),
                    );
                  }
                },
                child: Text(l10n.openBatterySettings),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.batteryHint,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () async {
                  setState(() => _diagnosticsOpen = !_diagnosticsOpen);
                  if (_diagnosticsOpen) {
                    await _reload();
                  }
                },
                child: Text(
                  _diagnosticsOpen
                      ? l10n.hideDiagnostics
                      : l10n.showDiagnostics,
                ),
              ),
              if (_diagnosticsOpen) ...[
                const SizedBox(height: 4),
                if (_loading)
                  Text(
                    l10n.diagnosticsLoading,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  )
                else ...[
                  Text(
                    _line(
                      l10n.diagnosticsReady,
                      _status.ready ? l10n.diagnosticsYes : l10n.diagnosticsNo,
                    ),
                  ),
                  Text(
                    _line(
                      l10n.diagnosticsNotifications,
                      _status.notificationsAllowed
                          ? l10n.diagnosticsYes
                          : l10n.diagnosticsNo,
                    ),
                  ),
                  Text(
                    _line(
                      l10n.diagnosticsExact,
                      _status.exactAlarmsAllowed
                          ? l10n.diagnosticsYes
                          : l10n.diagnosticsNo,
                    ),
                  ),
                  Text(
                    _line(
                      l10n.diagnosticsTimezone,
                      _status.timezoneId.isEmpty
                          ? l10n.diagnosticsUnknown
                          : _status.timezoneId,
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      await ref
                          .read(reminderSchedulerProvider)
                          .refreshTimezone();
                      await _reload();
                      if (!context.mounted) {
                        return;
                      }
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.timezoneRefreshed)),
                      );
                    },
                    child: Text(l10n.refreshTimezone),
                  ),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }

  String _line(String label, String value) => '$label: $value';
}

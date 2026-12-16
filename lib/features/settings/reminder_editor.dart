import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_flow/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/models/home_reminder.dart';
import '../../core/providers/home_flow.dart';
import '../../core/reminders/reminder_plan.dart';
import '../../core/reminders/reminder_scheduler.dart';

/// Список в настройках: название, дни и время.
String reminderListTitle(HomeReminder reminder, AppLocalizations l10n) {
  if (!reminder.defaultText && reminder.title.trim().isNotEmpty) {
    return reminder.title.trim();
  }
  return switch (reminder.id) {
    HomeReminder.morningId => l10n.morningReminder,
    HomeReminder.eveningId => l10n.eveningReminder,
    HomeReminder.zoneId => l10n.zoneReminder,
    _ =>
      reminder.title.trim().isEmpty
          ? l10n.reminderTitleHint
          : reminder.title.trim(),
  };
}

String reminderDaysLabel(AppLocalizations l10n, List<int> days) {
  return switch (weekdayPattern(days)) {
    WeekdayPattern.everyDay => l10n.everyDay,
    WeekdayPattern.weekdays => l10n.weekdays,
    WeekdayPattern.weekends => l10n.weekends,
    WeekdayPattern.custom => days.map((day) => _dayName(l10n, day)).join(' '),
  };
}

String _dayName(AppLocalizations l10n, int day) {
  return switch (day) {
    DateTime.monday => l10n.dayMon,
    DateTime.tuesday => l10n.dayTue,
    DateTime.wednesday => l10n.dayWed,
    DateTime.thursday => l10n.dayThu,
    DateTime.friday => l10n.dayFri,
    DateTime.saturday => l10n.daySat,
    _ => l10n.daySun,
  };
}

/// Редактор одного напоминания. [existing] пустой — это новое.
Future<void> openReminderEditor(
  BuildContext context,
  WidgetRef ref, {
  HomeReminder? existing,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (context) => _ReminderEditor(existing: existing),
    ),
  );
}

class _ReminderEditor extends ConsumerStatefulWidget {
  const _ReminderEditor({required this.existing});

  final HomeReminder? existing;

  @override
  ConsumerState<_ReminderEditor> createState() => _ReminderEditorState();
}

class _ReminderEditorState extends ConsumerState<_ReminderEditor> {
  late final TextEditingController _title;
  late final TextEditingController _body;
  late TimeOfDay _time;
  late List<int> _days;
  late bool _enabled;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _time = TimeOfDay(hour: existing?.hour ?? 9, minute: existing?.minute ?? 0);
    _days = List<int>.of(existing?.weekdays ?? everyDay);
    _enabled = existing?.enabled ?? true;
    _title = TextEditingController();
    _body = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_title.text.isNotEmpty || _body.text.isNotEmpty) {
      return;
    }
    final existing = widget.existing;
    if (existing == null) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final english = Localizations.localeOf(context).languageCode == 'en';
    final zoneName = _zoneName();
    final text = reminderText(existing, english: english, zoneName: zoneName);
    _title.text = existing.defaultText ? text.title : existing.title;
    _body.text = existing.defaultText ? text.body : existing.body;
    // Заголовок настроек («Утреннее напоминание») длиннее фразы уведомления.
    // В поле показываем то, что человек услышит.
    if (existing.defaultText && _title.text.isEmpty) {
      _title.text = reminderListTitle(existing, l10n);
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  String _zoneName() {
    final state = ref.read(homeFlowProvider);
    return state.activeZone?.name.resolve(state.settings.languageCode) ?? '';
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked == null) {
      return;
    }
    setState(() => _time = picked);
  }

  void _setDays(List<int> days) {
    final next = cleanWeekdays(days);
    if (next.isEmpty) {
      return;
    }
    setState(() => _days = next);
  }

  void _toggleDay(int day) {
    final next = [..._days];
    if (next.contains(day)) {
      if (next.length == 1) {
        return;
      }
      next.remove(day);
    } else {
      next.add(day);
    }
    _setDays(next);
  }

  Future<void> _save() async {
    final existing = widget.existing;
    final title = _title.text.trim();
    if (existing == null && title.isEmpty) {
      return;
    }
    if (_enabled && existing?.enabled != true) {
      final scheduler = ref.read(reminderSchedulerProvider);
      final allowed = await scheduler.requestPermission();
      if (!allowed) {
        if (mounted) {
          final l10n = AppLocalizations.of(context);
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l10n.reminderPermission)));
        }
        return;
      }
      await scheduler.requestExactAlarms();
    }
    if (!mounted) {
      return;
    }
    final flow = ref.read(homeFlowProvider.notifier);
    final english = Localizations.localeOf(context).languageCode == 'en';
    if (existing == null) {
      flow.addReminder(
        title: title,
        body: _body.text,
        hour: _time.hour,
        minute: _time.minute,
        weekdays: _days,
        enabled: _enabled,
      );
    } else {
      final defaults = reminderText(
        existing.copyWith(defaultText: true, title: '', body: ''),
        english: english,
        zoneName: _zoneName(),
      );
      final stillDefault =
          existing.isSystem &&
          title == defaults.title &&
          _body.text.trim() == defaults.body;
      flow.updateReminder(
        existing.copyWith(
          enabled: _enabled,
          hour: _time.hour,
          minute: _time.minute,
          weekdays: _days,
          title: stillDefault ? '' : title,
          body: stillDefault ? '' : _body.text.trim(),
          defaultText: stillDefault,
        ),
      );
    }
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _delete() async {
    final existing = widget.existing;
    if (existing == null || existing.isSystem) {
      return;
    }
    ref.read(homeFlowProvider.notifier).deleteReminder(existing.id);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final existing = widget.existing;
    final clock = MaterialLocalizations.of(context).formatTimeOfDay(
      _time,
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    final canSave = existing != null || _title.text.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          existing == null
              ? l10n.addReminder
              : reminderListTitle(existing, l10n),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
          children: [
            TextField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(hintText: l10n.reminderTitleHint),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _body,
              textCapitalization: TextCapitalization.sentences,
              minLines: 1,
              maxLines: 3,
              decoration: InputDecoration(hintText: l10n.reminderBodyHint),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(clock),
              trailing: Icon(Icons.schedule_rounded, color: scheme.primary),
              onTap: _pickTime,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.reminderOn),
              value: _enabled,
              onChanged: (value) => setState(() => _enabled = value),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.reminderDays,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: Text(l10n.everyDay),
                  selected: weekdayPattern(_days) == WeekdayPattern.everyDay,
                  onSelected: (_) => _setDays(everyDay),
                ),
                ChoiceChip(
                  label: Text(l10n.weekdays),
                  selected: weekdayPattern(_days) == WeekdayPattern.weekdays,
                  onSelected: (_) => _setDays(weekdaysOnly),
                ),
                ChoiceChip(
                  label: Text(l10n.weekends),
                  selected: weekdayPattern(_days) == WeekdayPattern.weekends,
                  onSelected: (_) => _setDays(weekendsOnly),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var day = DateTime.monday; day <= DateTime.sunday; day++)
                  FilterChip(
                    label: Text(_dayName(l10n, day)),
                    selected: _days.contains(day),
                    onSelected: (_) => _toggleDay(day),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: canSave ? _save : null,
              child: Text(l10n.save),
            ),
            if (existing != null && !existing.isSystem) ...[
              const SizedBox(height: 8),
              TextButton(onPressed: _delete, child: Text(l10n.deleteReminder)),
            ],
          ],
        ),
      ),
    );
  }
}

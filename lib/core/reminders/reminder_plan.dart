import 'package:timezone/timezone.dart' as tz;

import '../models/app_settings.dart';
import '../models/home_reminder.dart';

/// Утро, вечер и зона недели. Одни и те же номера живут в системе,
/// поэтому повторная постановка заменяет старое уведомление, а не плодит новые.
const int morningReminderId = 801;
const int eveningReminderId = 802;
const int zoneReminderId = 803;

const List<int> reminderIds = [
  morningReminderId,
  eveningReminderId,
  zoneReminderId,
];

/// Срез настроек, от которого зависит текст и время уведомлений.
class ReminderPlan {
  const ReminderPlan({required this.settings, required this.zoneName});

  final AppSettings settings;
  final String zoneName;

  @override
  bool operator ==(Object other) {
    return other is ReminderPlan &&
        other.settings == settings &&
        other.zoneName == zoneName;
  }

  @override
  int get hashCode => Object.hash(settings, zoneName);
}

class ReminderSlot {
  const ReminderSlot({
    required this.id,
    required this.title,
    required this.body,
    required this.hour,
    required this.minute,
    required this.weekday,
  });

  final int id;
  final String title;
  final String body;
  final int hour;
  final int minute;

  /// null — каждый день. Иначе день недели этого слота.
  final int? weekday;

  bool get weekly => weekday != null;
}

/// Фраза уведомления. Пока системный текст не трогали, он следует языку.
({String title, String body}) reminderText(
  HomeReminder reminder, {
  required bool english,
  required String zoneName,
}) {
  if (!reminder.defaultText) {
    final title = reminder.title.trim();
    return (
      title: title.isEmpty ? (english ? 'Reminder' : 'Напоминание') : title,
      body: reminder.body.trim(),
    );
  }
  return switch (reminder.id) {
    HomeReminder.morningId => (
      title: english ? 'Good morning' : 'Доброе утро',
      body: english ? 'The routine is waiting.' : 'Рутина ждёт.',
    ),
    HomeReminder.eveningId => (
      title: english ? 'Good evening' : 'Добрый вечер',
      body: english
          ? 'Evening routine and a shiny sink.'
          : 'Вечерняя рутина и блестящая раковина.',
    ),
    HomeReminder.zoneId => (
      title: english ? 'Zone of the week' : 'Зона недели',
      body: _zoneBody(english, zoneName),
    ),
    _ => (
      title: reminder.title.trim().isEmpty
          ? (english ? 'Reminder' : 'Напоминание')
          : reminder.title.trim(),
      body: reminder.body.trim(),
    ),
  };
}

/// Включённые слоты. Каждый день — один номер. Несколько дней — номер на каждый день.
List<ReminderSlot> reminderSlots(ReminderPlan plan) {
  final english = plan.settings.languageCode == 'en';
  final slots = <ReminderSlot>[];
  for (final reminder in plan.settings.reminders) {
    if (!reminder.enabled || reminder.weekdays.isEmpty) {
      continue;
    }
    final text = reminderText(
      reminder,
      english: english,
      zoneName: plan.zoneName,
    );
    if (reminder.weekdays.length == DateTime.daysPerWeek) {
      slots.add(
        ReminderSlot(
          id: reminder.alarmId,
          title: text.title,
          body: text.body,
          hour: reminder.hour,
          minute: reminder.minute,
          weekday: null,
        ),
      );
      continue;
    }
    if (reminder.weekdays.length == 1) {
      slots.add(
        ReminderSlot(
          id: reminder.alarmId,
          title: text.title,
          body: text.body,
          hour: reminder.hour,
          minute: reminder.minute,
          weekday: reminder.weekdays.first,
        ),
      );
      continue;
    }
    for (final day in reminder.weekdays) {
      slots.add(
        ReminderSlot(
          id: reminder.alarmId * 10 + day,
          title: text.title,
          body: text.body,
          hour: reminder.hour,
          minute: reminder.minute,
          weekday: day,
        ),
      );
    }
  }
  return slots;
}

/// Номера, которые это напоминание могло занять: общий и по дням.
Set<int> reminderAlarmIds(HomeReminder reminder) {
  return {
    reminder.alarmId,
    for (var day = DateTime.monday; day <= DateTime.sunday; day++)
      reminder.alarmId * 10 + day,
  };
}

String _zoneBody(bool english, String zoneName) {
  final name = zoneName.trim();
  if (name.isEmpty) {
    return english
        ? 'One small step, whenever it suits you.'
        : 'Один маленький шаг, когда будет удобно.';
  }
  return english
      ? '$name. One small step, whenever it suits you.'
      : '$name. Один маленький шаг, когда будет удобно.';
}

/// Ближайшее время строго после [from] в один из [weekdays].
/// Пустой набор дней возвращает null: такое напоминание не ставим.
tz.TZDateTime? nextOnWeekdays(
  tz.TZDateTime from,
  int hour,
  int minute,
  Set<int> weekdays,
) {
  if (weekdays.isEmpty) {
    return null;
  }
  final location = from.location;
  var day = tz.TZDateTime(
    location,
    from.year,
    from.month,
    from.day,
    hour,
    minute,
  );
  for (var step = 0; step < 8; step++) {
    if (weekdays.contains(day.weekday) && day.isAfter(from)) {
      return day;
    }
    final next = day.add(const Duration(days: 1));
    day = tz.TZDateTime(
      location,
      next.year,
      next.month,
      next.day,
      hour,
      minute,
    );
  }
  return null;
}

/// Каждый день. Сегодня, если час ещё не прошёл.
tz.TZDateTime nextDaily(tz.TZDateTime from, int hour, int minute) {
  return nextOnWeekdays(from, hour, minute, everyDay.toSet())!;
}

/// Ближайший понедельник в это время. Если понедельник уже прошёл — через неделю.
tz.TZDateTime nextMonday(tz.TZDateTime from, int hour, int minute) {
  return nextOnWeekdays(from, hour, minute, {DateTime.monday})!;
}

import 'dart:developer' as developer;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/home_reminder.dart';
import 'reminder_plan.dart';

/// Планировщик, которым пользуется приложение. В тестах подменяется.
abstract class ReminderScheduler {
  Future<bool> requestPermission();

  Future<void> sync(ReminderPlan plan);
}

final reminderSchedulerProvider = Provider<ReminderScheduler>((ref) {
  return PluginReminderScheduler();
});

/// Ставит и снимает локальные уведомления. Пока [prepare] не прошёл, ничего не трогает:
/// так тесты и первый кадр до инициализации не зовут платформу.
class PluginReminderScheduler implements ReminderScheduler {
  PluginReminderScheduler({NotificationEngine? engine})
    : _engine = engine ?? FlutterNotificationEngine();

  final NotificationEngine _engine;

  Future<void> prepare() => _engine.prepare();

  @override
  Future<bool> requestPermission() => _engine.requestPermission();

  @override
  Future<void> sync(ReminderPlan plan) async {
    if (!_engine.isReady) {
      return;
    }
    final slots = reminderSlots(plan);
    final keep = {for (final slot in slots) slot.id};
    // Снимаем и выключенные, и дни, которые больше не выбраны, и удалённые номера.
    final cancel = <int>{};
    for (final reminder in plan.settings.reminders) {
      cancel.addAll(reminderAlarmIds(reminder));
    }
    final owned = plan.settings.reminders.map((item) => item.alarmId).toSet();
    for (
      var id = HomeReminder.firstCustomAlarm;
      id <= HomeReminder.lastCustomAlarm;
      id++
    ) {
      if (owned.contains(id)) {
        continue;
      }
      cancel.addAll(
        reminderAlarmIds(
          HomeReminder(
            id: 'retired',
            alarmId: id,
            isSystem: false,
            enabled: false,
            hour: 0,
            minute: 0,
            weekdays: everyDay,
          ),
        ),
      );
    }
    cancel.removeAll(keep);
    for (final id in cancel) {
      await _safely('снять $id', () => _engine.cancel(id));
    }
    final now = tz.TZDateTime.now(tz.local);
    for (final slot in slots) {
      final when = slot.weekday == null
          ? nextDaily(now, slot.hour, slot.minute)
          : nextOnWeekdays(now, slot.hour, slot.minute, {slot.weekday!});
      if (when == null) {
        continue;
      }
      await _safely('поставить ${slot.id}', () {
        return _engine.schedule(
          id: slot.id,
          title: slot.title,
          body: slot.body,
          when: when,
          weekly: slot.weekly,
        );
      });
    }
  }
}

Future<void> _safely(String action, Future<void> Function() body) async {
  try {
    await body();
  } catch (error, stack) {
    developer.log(
      'Не удалось $action',
      name: 'home_flow.reminders',
      error: error,
      stackTrace: stack,
    );
  }
}

/// Узкий край платформы. Настоящий движок вызывает плагин, тест записывает вызовы.
abstract class NotificationEngine {
  bool get isReady;

  Future<void> prepare();

  Future<bool> requestPermission();

  Future<void> cancel(int id);

  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime when,
    required bool weekly,
  });
}

class FlutterNotificationEngine implements NotificationEngine {
  FlutterNotificationEngine({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _ready = false;

  @override
  bool get isReady => _ready;

  static const _channelId = 'home_flow_reminders';

  @override
  Future<void> prepare() async {
    tz_data.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (error, stack) {
      developer.log(
        'Часовой пояс устройства не найден, остаётся текущая зона библиотеки',
        name: 'home_flow.reminders',
        error: error,
        stackTrace: stack,
      );
    }
    // Разрешения здесь не спрашиваем: диалог появится, только когда включат напоминание.
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
        defaultPresentBadge: false,
      ),
    );
    try {
      final initialized = await _plugin.initialize(settings: settings);
      _ready = initialized != false;
    } catch (error, stack) {
      _ready = false;
      developer.log(
        'Локальные уведомления не инициализировались',
        name: 'home_flow.reminders',
        error: error,
        stackTrace: stack,
      );
    }
  }

  @override
  Future<bool> requestPermission() async {
    if (!_ready) {
      return false;
    }
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      final granted = await android.requestNotificationsPermission();
      // null — Android 12 и ниже, отдельного разрешения на показ нет.
      return granted != false;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    if (ios != null) {
      final granted = await ios.requestPermissions(
        alert: true,
        badge: false,
        sound: true,
      );
      return granted ?? false;
    }
    return true;
  }

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime when,
    required bool weekly,
  }) async {
    final mode = await _scheduleMode();
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        'Home Flow',
        channelDescription: 'Quiet reminders · Тихие напоминания',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
        channelShowBadge: false,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBanner: true,
        presentList: true,
        presentSound: true,
        presentBadge: false,
      ),
    );
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: when,
      notificationDetails: details,
      androidScheduleMode: mode,
      // time — каждый день, dayOfWeekAndTime — тот же день недели, у зоны это понедельник.
      matchDateTimeComponents: weekly
          ? DateTimeComponents.dayOfWeekAndTime
          : DateTimeComponents.time,
    );
  }

  Future<AndroidScheduleMode> _scheduleMode() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) {
      return AndroidScheduleMode.inexactAllowWhileIdle;
    }
    final exact = await android.canScheduleExactNotifications();
    // В системные настройки будильника не уводим. Нет точного права — ставим спокойное неточное.
    if (exact == true) {
      return AndroidScheduleMode.exactAllowWhileIdle;
    }
    return AndroidScheduleMode.inexactAllowWhileIdle;
  }
}

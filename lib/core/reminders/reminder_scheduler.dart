import 'dart:developer' as developer;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/home_reminder.dart';
import 'reminder_plan.dart';
import 'reminder_status.dart';

/// Планировщик, которым пользуется приложение. В тестах подменяется.
abstract class ReminderScheduler {
  Future<bool> requestPermission();

  Future<void> sync(ReminderPlan plan);

  /// Подтягивает часовой пояс устройства. После смены зоны или ручного времени.
  Future<void> refreshTimezone() async {}

  /// Android 12+: экран разрешения точных будильников.
  Future<bool> requestExactAlarms() async => false;

  Future<ReminderStatus> status() async => ReminderStatus.unknown;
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
  Future<void> refreshTimezone() => _engine.refreshTimezone();

  @override
  Future<bool> requestExactAlarms() => _engine.requestExactAlarms();

  @override
  Future<ReminderStatus> status() => _engine.status();

  @override
  Future<void> sync(ReminderPlan plan) async {
    if (!_engine.isReady) {
      developer.log(
        'Планировщик ещё не готов, синхронизация пропущена',
        name: 'home_flow.reminders',
      );
      return;
    }
    try {
      await refreshTimezone();
    } on Object catch (error, stack) {
      developer.log(
        'Часовой пояс перед синхронизацией не обновился',
        name: 'home_flow.reminders',
        error: error,
        stackTrace: stack,
      );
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
        developer.log(
          'Слот ${slot.id} без даты — пропуск',
          name: 'home_flow.reminders',
        );
        continue;
      }
      final ok = await _safely('поставить ${slot.id}', () {
        return _engine.schedule(
          id: slot.id,
          title: slot.title,
          body: slot.body,
          when: when,
          weekly: slot.weekly,
        );
      });
      if (ok) {
        developer.log(
          'Поставлено ${slot.id} на $when (weekly=${slot.weekly})',
          name: 'home_flow.reminders',
        );
      }
    }
  }
}

Future<bool> _safely(String action, Future<void> Function() body) async {
  try {
    await body();
    return true;
  } catch (error, stack) {
    developer.log(
      'Не удалось $action',
      name: 'home_flow.reminders',
      error: error,
      stackTrace: stack,
    );
    return false;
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

  Future<void> refreshTimezone() async {}

  Future<bool> requestExactAlarms() async => false;

  Future<ReminderStatus> status() async => ReminderStatus.unknown;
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
    await refreshTimezone();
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
      developer.log(
        _ready
            ? 'Локальные уведомления готовы'
            : 'Локальные уведомления не инициализировались',
        name: 'home_flow.reminders',
      );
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
  Future<void> refreshTimezone() async {
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
      developer.log(
        'Часовой пояс: ${info.identifier}',
        name: 'home_flow.reminders',
      );
    } catch (error, stack) {
      developer.log(
        'Часовой пояс устройства не найден, остаётся текущая зона библиотеки',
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
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android != null) {
        final already = await android.areNotificationsEnabled();
        if (already == true) {
          return true;
        }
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
    } on Object catch (error, stack) {
      developer.log(
        'Запрос разрешения на уведомления не удался',
        name: 'home_flow.reminders',
        error: error,
        stackTrace: stack,
      );
      return false;
    }
  }

  @override
  Future<bool> requestExactAlarms() async {
    if (!_ready) {
      return false;
    }
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android == null) {
        return false;
      }
      final already = await android.canScheduleExactNotifications();
      if (already == true) {
        return true;
      }
      // Открывает системный экран точных будильников для этого приложения.
      final granted = await android.requestExactAlarmsPermission();
      return granted == true;
    } on Object catch (error, stack) {
      developer.log(
        'Запрос точных будильников не удался',
        name: 'home_flow.reminders',
        error: error,
        stackTrace: stack,
      );
      return false;
    }
  }

  @override
  Future<ReminderStatus> status() async {
    if (!_ready) {
      return ReminderStatus.unknown;
    }
    var notifications = false;
    var exact = false;
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (android != null) {
        notifications = await android.areNotificationsEnabled() != false;
        exact = await android.canScheduleExactNotifications() == true;
      } else {
        notifications = true;
        exact = true;
      }
    } on Object catch (error, stack) {
      developer.log(
        'Статус уведомлений не прочитан',
        name: 'home_flow.reminders',
        error: error,
        stackTrace: stack,
      );
    }
    return ReminderStatus(
      ready: _ready,
      notificationsAllowed: notifications,
      exactAlarmsAllowed: exact,
      timezoneId: tz.local.name,
    );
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
      // time — каждый день, dayOfWeekAndTime — тот же день недели.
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
    try {
      final exact = await android.canScheduleExactNotifications();
      if (exact == true) {
        return AndroidScheduleMode.exactAllowWhileIdle;
      }
      developer.log(
        'Точные будильники недоступны — ставим неточное ожидание',
        name: 'home_flow.reminders',
      );
    } on Object catch (error, stack) {
      developer.log(
        'Проверка точных будильников не удалась',
        name: 'home_flow.reminders',
        error: error,
        stackTrace: stack,
      );
    }
    // Без точного права приложение не падает: сигнал может прийти с задержкой.
    return AndroidScheduleMode.inexactAllowWhileIdle;
  }
}

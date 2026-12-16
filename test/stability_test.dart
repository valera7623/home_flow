import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/core/desk/desk_widget.dart';
import 'package:home_flow/core/desk/desk_widget_payload.dart';
import 'package:home_flow/core/logic/day_flow.dart';
import 'package:home_flow/core/models/app_settings.dart';
import 'package:home_flow/core/models/home_reminder.dart';
import 'package:home_flow/core/reminders/reminder_plan.dart';
import 'package:home_flow/core/reminders/reminder_scheduler.dart';
import 'package:home_flow/core/reminders/reminder_status.dart';
import 'package:home_flow/core/storage/seed_data.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUpAll(() {
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('UTC'));
  });

  test('без разрешения планировщик не врёт об успехе', () async {
    final engine = _MemoryEngine()
      ..ready = true
      ..allowPermission = false;
    final scheduler = PluginReminderScheduler(engine: engine);

    expect(await scheduler.requestPermission(), isFalse);
    expect(
      await scheduler.status().then((s) => s.notificationsAllowed),
      isFalse,
    );

    await scheduler.sync(
      ReminderPlan(
        settings: AppSettings(morningReminder: true),
        zoneName: 'Прихожая',
      ),
    );
    // Разрешение проверяет UI до sync; сам sync всё равно ставит слоты,
    // если движок готов — так и должно быть для тестов перепланирования.
    expect(engine.scheduled, isNotEmpty);
  });

  test('выключение снимает слот, смена дней пересчитывает следующий', () async {
    final engine = _MemoryEngine()..ready = true;
    final scheduler = PluginReminderScheduler(engine: engine);

    await scheduler.sync(
      ReminderPlan(
        settings: AppSettings(
          reminders: [
            morningReminder(enabled: true, hour: 8),
            eveningReminder(),
            zoneReminder(),
            HomeReminder(
              id: 'walk',
              alarmId: 810,
              isSystem: false,
              enabled: true,
              hour: 10,
              minute: 0,
              weekdays: weekdaysOnly,
              title: 'Прогулка',
            ),
          ],
        ),
        zoneName: 'Кухня',
      ),
    );
    expect(
      engine.scheduled.map((item) => item.id),
      containsAll([801, 8101, 8102, 8103, 8104, 8105]),
    );

    engine.clear();
    await scheduler.sync(
      ReminderPlan(
        settings: AppSettings(
          reminders: [
            morningReminder(),
            eveningReminder(),
            zoneReminder(),
            HomeReminder(
              id: 'walk',
              alarmId: 810,
              isSystem: false,
              enabled: false,
              hour: 10,
              minute: 0,
              weekdays: weekdaysOnly,
              title: 'Прогулка',
            ),
          ],
        ),
        zoneName: 'Кухня',
      ),
    );
    expect(engine.cancelled, containsAll([810, 8101, 8105]));
    expect(engine.scheduled.where((item) => item.id >= 8100), isEmpty);
  });

  test('ближайшее срабатывание учитывает пояс и откат времени', () {
    final moscow = tz.getLocation('Europe/Moscow');
    final before = tz.TZDateTime(moscow, 2026, 12, 16, 7, 59);
    final after = nextDaily(before, 8, 0);
    expect(after.location.name, 'Europe/Moscow');
    expect(after, tz.TZDateTime(moscow, 2026, 12, 16, 8));

    // Ручной откат часов: «сейчас» снова до слота — ставим на сегодня.
    final rolledBack = tz.TZDateTime(moscow, 2026, 12, 16, 7, 0);
    expect(nextDaily(rolledBack, 8, 0), tz.TZDateTime(moscow, 2026, 12, 16, 8));

    final fridayEvening = tz.TZDateTime(moscow, 2026, 12, 18, 18);
    final nextWeekday = nextOnWeekdays(
      fridayEvening,
      9,
      0,
      weekdaysOnly.toSet(),
    );
    expect(nextWeekday?.weekday, DateTime.monday);
    expect(nextWeekday?.hour, 9);
  });

  test('полуночи для виджета и сброс чужого дня', () {
    final now = DateTime(2026, 12, 16, 22, 15);
    final midnights = deskWidgetMidnights(now, days: 3);
    expect(midnights, hasLength(3));
    expect(midnights.first, DateTime(2026, 12, 17));
    expect(midnights[1], DateTime(2026, 12, 18));
    expect(deskWidgetSameDay('2026-12-16', now), isTrue);
    expect(deskWidgetSameDay('2026-12-15', now), isFalse);
    expect(deskWidgetSameDay('', now), isFalse);
    expect(deskWidgetSameDay(null, now), isFalse);

    final home = seedHomeState(now);
    final today = deskWidgetPayload(home, now);
    expect(today.dayKey, dayKey(now));
    expect(today.progress, 0);
    final tomorrow = deskWidgetPayload(home, now.add(const Duration(days: 1)));
    expect(tomorrow.dayKey, isNot(today.dayKey));
    expect(tomorrow.stepsLabel, '0 из 5');
  });

  test('клики виджета и запасной payload при пустой зоне', () {
    expect(deskWidgetLocation(Uri.parse('homeflow://home')), '/');
    expect(
      deskWidgetLocation(Uri.parse('homeflow://timer')),
      '/timer?minutes=15',
    );
    expect(deskWidgetLocation(Uri.parse('homeflow://other')), isNull);

    final emptyZones = seedHomeState(DateTime(2026, 12, 16))
        .copyWith(zones: []);
    final payload = deskWidgetPayload(emptyZones, DateTime(2026, 12, 16));
    expect(payload.zoneName, 'Дом');
    expect(payload.progress, inInclusiveRange(0, 100));
  });
}

class _Scheduled {
  _Scheduled({required this.id, required this.when, required this.weekly});

  final int id;
  final tz.TZDateTime when;
  final bool weekly;
}

class _MemoryEngine implements NotificationEngine {
  bool ready = false;
  bool allowPermission = true;
  bool exactAllowed = false;
  final List<int> cancelled = [];
  final List<_Scheduled> scheduled = [];

  @override
  bool get isReady => ready;

  @override
  Future<void> prepare() async {}

  @override
  Future<bool> requestPermission() async => allowPermission;

  @override
  Future<bool> requestExactAlarms() async => exactAllowed;

  @override
  Future<ReminderStatus> status() async {
    return ReminderStatus(
      ready: ready,
      notificationsAllowed: allowPermission,
      exactAlarmsAllowed: exactAllowed,
      timezoneId: tz.local.name,
    );
  }

  @override
  Future<void> refreshTimezone() async {}

  @override
  Future<void> cancel(int id) async {
    cancelled.add(id);
  }

  @override
  Future<void> schedule({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime when,
    required bool weekly,
  }) async {
    scheduled.add(_Scheduled(id: id, when: when, weekly: weekly));
  }

  void clear() {
    cancelled.clear();
    scheduled.clear();
  }
}

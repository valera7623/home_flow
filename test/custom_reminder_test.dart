import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/core/models/app_settings.dart';
import 'package:home_flow/core/models/home_reminder.dart';
import 'package:home_flow/core/providers/home_flow.dart';
import 'package:home_flow/core/reminders/reminder_plan.dart';
import 'package:home_flow/core/reminders/reminder_scheduler.dart';
import 'package:home_flow/core/reminders/reminder_status.dart';
import 'package:home_flow/core/storage/home_store.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

void main() {
  setUpAll(() {
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('UTC'));
  });

  test('старый снимок собирает три системных и не включает их сам', () {
    final restored = AppSettings.fromJson({
      'morningReminder': true,
      'morningHour': 7,
      'morningMinute': 30,
      'zoneReminder': true,
      'zoneHour': 9,
      'zoneMinute': 15,
      'languageCode': 'en',
    });

    expect(restored.reminders, hasLength(3));
    expect(restored.reminders.map((item) => item.id), [
      'morning',
      'evening',
      'zone',
    ]);
    expect(restored.morningReminder, isTrue);
    expect(restored.morningHour, 7);
    expect(restored.morningMinute, 30);
    expect(restored.reminders.first.weekdays, everyDay);
    expect(restored.reminders.first.defaultText, isTrue);
    expect(restored.reminders.first.isSystem, isTrue);
    expect(restored.eveningReminder, isFalse);
    expect(restored.eveningHour, 21);
    expect(restored.zoneReminder, isTrue);
    expect(restored.zoneMinute, 15);
    expect(restored.reminders[2].weekdays, [DateTime.monday]);

    final again = AppSettings.fromJson(restored.toJson());
    expect(again.morningHour, 7);
    expect(again.zoneMinute, 15);
    expect(again.reminders, hasLength(3));
    expect(again.languageCode, 'en');
  });

  test('ближайший день пропускает невыбранные', () {
    final wednesday = tz.TZDateTime(tz.UTC, 2026, 12, 16, 10);
    expect(wednesday.weekday, DateTime.wednesday);
    expect(
      nextOnWeekdays(wednesday, 9, 0, weekdaysOnly.toSet()),
      tz.TZDateTime(tz.UTC, 2026, 12, 17, 9),
    );

    final friday = tz.TZDateTime(tz.UTC, 2026, 12, 18, 18);
    expect(friday.weekday, DateTime.friday);
    final afterWeekendGap = nextOnWeekdays(friday, 9, 0, weekdaysOnly.toSet());
    expect(afterWeekendGap, tz.TZDateTime(tz.UTC, 2026, 12, 21, 9));
    expect(afterWeekendGap?.weekday, DateTime.monday);

    final saturdayMorning = tz.TZDateTime(tz.UTC, 2026, 12, 19, 8);
    expect(
      nextOnWeekdays(saturdayMorning, 10, 0, weekendsOnly.toSet()),
      tz.TZDateTime(tz.UTC, 2026, 12, 19, 10),
    );
    final saturdayLate = tz.TZDateTime(tz.UTC, 2026, 12, 19, 11);
    expect(
      nextOnWeekdays(saturdayLate, 10, 0, weekendsOnly.toSet())?.weekday,
      DateTime.sunday,
    );
    expect(nextOnWeekdays(saturdayLate, 10, 0, {}), isNull);
  });

  test('своё напоминание сохраняется, выключается и удаляется', () async {
    final store = MemoryHomeStore();
    final container = ProviderContainer(
      overrides: [homeStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    final flow = container.read(homeFlowProvider.notifier);

    expect(flow.addReminder(title: '   '), isNull);
    final id = flow.addReminder(
      title: '  Прогулка  ',
      body: 'Вокруг дома',
      hour: 11,
      minute: 30,
      weekdays: weekendsOnly,
      enabled: true,
    );

    final added = container
        .read(homeFlowProvider)
        .settings
        .reminders
        .firstWhere((item) => item.id == id);
    expect(added.title, 'Прогулка');
    expect(added.body, 'Вокруг дома');
    expect(added.hour, 11);
    expect(added.minute, 30);
    expect(added.weekdays, weekendsOnly);
    expect(added.enabled, isTrue);
    expect(added.isSystem, isFalse);
    expect(container.read(homeFlowProvider).settings.reminders, hasLength(4));
    expect(container.read(homeFlowProvider).settings.morningReminder, isFalse);

    flow.deleteReminder(HomeReminder.morningId);
    expect(
      container
          .read(homeFlowProvider)
          .settings
          .reminders
          .map((item) => item.id),
      contains(HomeReminder.morningId),
    );

    flow.updateReminder(added.copyWith(enabled: false));
    expect(
      container
          .read(homeFlowProvider)
          .settings
          .reminders
          .firstWhere((item) => item.id == id)
          .enabled,
      isFalse,
    );

    await Future<void>.delayed(Duration.zero);
    final stored = store.load().settings.reminders;
    expect(stored, hasLength(4));
    expect(stored.last.title, 'Прогулка');
    expect(stored.last.enabled, isFalse);

    flow.deleteReminder(id!);
    expect(container.read(homeFlowProvider).settings.reminders, hasLength(3));
    expect(
      container
          .read(homeFlowProvider)
          .settings
          .reminders
          .map((item) => item.id),
      isNot(contains(id)),
    );
  });

  test('несколько дней ставятся отдельными сигналами и снимаются', () async {
    final custom = HomeReminder(
      id: 'walk',
      alarmId: 810,
      isSystem: false,
      enabled: true,
      hour: 11,
      minute: 0,
      weekdays: weekendsOnly,
      title: 'Прогулка',
    );
    final settings = AppSettings(
      reminders: [morningReminder(), eveningReminder(), zoneReminder(), custom],
    );
    final engine = _MemoryEngine()..ready = true;
    final scheduler = PluginReminderScheduler(engine: engine);

    await scheduler.sync(ReminderPlan(settings: settings, zoneName: 'Кухня'));
    expect(engine.scheduled.map((item) => item.id), [8106, 8107]);
    expect(engine.scheduled.every((item) => item.weekly), isTrue);
    expect(engine.scheduled.every((item) => item.title == 'Прогулка'), isTrue);
    expect(
      engine.scheduled.map((item) => item.when.weekday),
      containsAll([DateTime.saturday, DateTime.sunday]),
    );
    expect(engine.cancelled, contains(morningReminderId));
    expect(engine.cancelled, isNot(contains(8106)));

    engine.clear();
    await scheduler.sync(
      ReminderPlan(
        settings: settings.copyWith(
          reminders: [
            for (final item in settings.reminders)
              if (item.id != 'walk') item,
          ],
        ),
        zoneName: 'Кухня',
      ),
    );
    expect(engine.scheduled, isEmpty);
    expect(engine.cancelled, containsAll([8106, 8107, 810]));
  });
}

class _Scheduled {
  _Scheduled({
    required this.id,
    required this.title,
    required this.when,
    required this.weekly,
  });

  final int id;
  final String title;
  final tz.TZDateTime when;
  final bool weekly;
}

class _MemoryEngine implements NotificationEngine {
  bool ready = false;
  final List<int> cancelled = [];
  final List<_Scheduled> scheduled = [];

  @override
  bool get isReady => ready;

  @override
  Future<void> prepare() async {}

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> refreshTimezone() async {}

  @override
  Future<bool> requestExactAlarms() async => false;

  @override
  Future<ReminderStatus> status() async => ReminderStatus.unknown;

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
    scheduled.add(_Scheduled(id: id, title: title, when: when, weekly: weekly));
  }

  void clear() {
    cancelled.clear();
    scheduled.clear();
  }
}

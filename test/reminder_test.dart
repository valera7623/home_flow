import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:home_flow/core/models/app_settings.dart';
import 'package:home_flow/core/providers/home_flow.dart';
import 'package:home_flow/core/reminders/reminder_binder.dart';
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

  test('старый снимок без напоминаний остаётся выключенным', () {
    final restored = AppSettings.fromJson({
      'theme': 'dark',
      'languageCode': 'en',
    });
    expect(restored.theme, AppThemePref.dark);
    expect(restored.languageCode, 'en');
    expect(restored.morningReminder, isFalse);
    expect(restored.morningHour, 8);
    expect(restored.morningMinute, 0);
    expect(restored.eveningReminder, isFalse);
    expect(restored.eveningHour, 21);
    expect(restored.zoneReminder, isFalse);
    expect(restored.zoneHour, 9);

    final again = AppSettings.fromJson(
      restored
          .copyWith(
            morningReminder: true,
            morningHour: 6,
            morningMinute: 15,
            zoneReminder: true,
            zoneHour: 10,
          )
          .toJson(),
    );
    expect(again.morningReminder, isTrue);
    expect(again.morningHour, 6);
    expect(again.morningMinute, 15);
    expect(again.eveningHour, 21);
    expect(again.zoneHour, 10);
    expect(again.languageCode, 'en');
  });

  test(
    'время напоминаний пишется в хранилище и не сбрасывает рутины',
    () async {
      final store = MemoryHomeStore();
      final container = ProviderContainer(
        overrides: [homeStoreProvider.overrideWithValue(store)],
      );
      addTearDown(container.dispose);

      final flow = container.read(homeFlowProvider.notifier);
      final before = container.read(homeFlowProvider);

      flow.setMorningReminder(enabled: true, hour: 7, minute: 30);
      flow.setEveningReminder(enabled: true, hour: 20, minute: 5);
      flow.setZoneReminder(enabled: true, hour: 9, minute: 45);
      flow.setMorningReminder(enabled: true, hour: 99, minute: -4);

      final settings = container.read(homeFlowProvider).settings;
      expect(settings.morningReminder, isTrue);
      expect(settings.morningHour, 23);
      expect(settings.morningMinute, 0);
      expect(settings.eveningHour, 20);
      expect(settings.eveningMinute, 5);
      expect(settings.zoneReminder, isTrue);
      expect(settings.zoneMinute, 45);
      expect(settings.languageCode, 'ru');
      expect(
        container.read(homeFlowProvider).morning.items.first.title.ru,
        before.morning.items.first.title.ru,
      );
      expect(
        container.read(homeFlowProvider).morning.items.first.isDone,
        isFalse,
      );

      await Future<void>.delayed(Duration.zero);
      final stored = store.load().settings;
      expect(stored.morningReminder, isTrue);
      expect(stored.morningHour, 23);
      expect(stored.eveningReminder, isTrue);
      expect(stored.eveningMinute, 5);
      expect(stored.zoneReminder, isTrue);

      flow.resetProgress();
      final afterReset = container.read(homeFlowProvider);
      expect(afterReset.settings.morningReminder, isTrue);
      expect(afterReset.settings.eveningHour, 20);
      expect(afterReset.morning.items.first.isDone, isFalse);
      expect(afterReset.zones.first.tasks.first.isDone, isFalse);
    },
  );

  test(
    'ближайшее время не прыгает назад, понедельник остаётся понедельником',
    () {
      final mondayMorning = tz.TZDateTime(tz.UTC, 2026, 12, 14, 7);
      expect(
        nextDaily(mondayMorning, 8, 0),
        tz.TZDateTime(tz.UTC, 2026, 12, 14, 8),
      );
      expect(
        nextDaily(tz.TZDateTime(tz.UTC, 2026, 12, 14, 8), 8, 0),
        tz.TZDateTime(tz.UTC, 2026, 12, 15, 8),
      );

      expect(
        nextMonday(mondayMorning, 9, 0),
        tz.TZDateTime(tz.UTC, 2026, 12, 14, 9),
      );
      final afterMondaySlot = tz.TZDateTime(tz.UTC, 2026, 12, 14, 10);
      final following = nextMonday(afterMondaySlot, 9, 0);
      expect(following, tz.TZDateTime(tz.UTC, 2026, 12, 21, 9));
      expect(following.weekday, DateTime.monday);
    },
  );

  test(
    'выключенное напоминание снимается, включённое ставится на своё время',
    () async {
      final engine = _MemoryEngine();
      final scheduler = PluginReminderScheduler(engine: engine);

      await scheduler.sync(
        ReminderPlan(
          settings: AppSettings(eveningReminder: true),
          zoneName: 'Кухня',
        ),
      );
      expect(engine.cancelled, isEmpty);
      expect(engine.scheduled, isEmpty);

      engine.ready = true;
      await scheduler.sync(
        ReminderPlan(
          settings: AppSettings(
            eveningReminder: true,
            eveningHour: 21,
            eveningMinute: 15,
          ),
          zoneName: 'Кухня',
        ),
      );
      expect(engine.cancelled, contains(morningReminderId));
      expect(engine.cancelled, contains(zoneReminderId));
      expect(engine.cancelled, isNot(contains(eveningReminderId)));
      expect(engine.scheduled, hasLength(1));
      expect(engine.scheduled.single.id, eveningReminderId);
      expect(engine.scheduled.single.title, 'Добрый вечер');
      expect(
        engine.scheduled.single.body,
        'Вечерняя рутина и блестящая раковина.',
      );
      expect(engine.scheduled.single.when.hour, 21);
      expect(engine.scheduled.single.when.minute, 15);
      expect(engine.scheduled.single.weekly, isFalse);

      engine.clear();
      await scheduler.sync(
        ReminderPlan(
          settings: AppSettings(
            zoneReminder: true,
            zoneHour: 9,
            languageCode: 'en',
          ),
          zoneName: 'Kitchen',
        ),
      );
      expect(engine.cancelled, contains(morningReminderId));
      expect(engine.cancelled, contains(eveningReminderId));
      expect(engine.cancelled, isNot(contains(zoneReminderId)));
      expect(engine.scheduled.single.id, zoneReminderId);
      expect(
        engine.scheduled.single.body,
        'Kitchen. One small step, whenever it suits you.',
      );
      expect(engine.scheduled.single.weekly, isTrue);
      expect(engine.scheduled.single.when.weekday, DateTime.monday);

      engine.clear();
      await scheduler.sync(
        ReminderPlan(settings: AppSettings(), zoneName: 'Kitchen'),
      );
      expect(engine.cancelled, containsAll(reminderIds));
      expect(engine.scheduled, isEmpty);
    },
  );

  testWidgets('смена языка перепланирует текст, отметки рутины не двигаются', (
    tester,
  ) async {
    final engine = _MemoryEngine()..ready = true;
    final scheduler = PluginReminderScheduler(engine: engine);
    final store = MemoryHomeStore();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          homeStoreProvider.overrideWithValue(store),
          reminderSchedulerProvider.overrideWithValue(scheduler),
        ],
        child: const ReminderBinder(child: SizedBox.shrink()),
      ),
    );
    await tester.pump();

    final container = ProviderScope.containerOf(
      tester.element(find.byType(ReminderBinder)),
    );
    final flow = container.read(homeFlowProvider.notifier);
    flow.setMorningReminder(enabled: true, hour: 8, minute: 0);
    await tester.pump();

    expect(engine.scheduled.last.body, 'Рутина ждёт.');

    flow.setLanguage('en');
    await tester.pump();

    expect(engine.scheduled.last.body, 'The routine is waiting.');
    expect(engine.scheduled.last.id, morningReminderId);
    expect(
      container.read(homeFlowProvider).morning.items.first.isDone,
      isFalse,
    );
    expect(container.read(homeFlowProvider).settings.morningHour, 8);
  });
}

class _Scheduled {
  _Scheduled({
    required this.id,
    required this.title,
    required this.body,
    required this.when,
    required this.weekly,
  });

  final int id;
  final String title;
  final String body;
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
    scheduled.add(
      _Scheduled(id: id, title: title, body: body, when: when, weekly: weekly),
    );
  }

  void clear() {
    cancelled.clear();
    scheduled.clear();
  }
}

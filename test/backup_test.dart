import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/core/providers/home_flow.dart';
import 'package:home_flow/core/storage/home_backup.dart';
import 'package:home_flow/core/storage/home_store.dart';
import 'package:home_flow/core/storage/seed_data.dart';

void main() {
  test('экспорт и импорт возвращают тот же дом', () {
    final now = DateTime(2026, 12, 14, 18);
    final seeded = seedHomeState(now);
    final home = seeded.copyWith(
      settings: seeded.settings.copyWith(
        languageCode: 'en',
        morningReminder: true,
        morningHour: 7,
        morningMinute: 30,
      ),
    );

    final file = encodeHomeBackup(home, DateTime.utc(2026, 12, 14, 11));
    expect(file, contains('"version": 1'));
    expect(file, contains('"schemaVersion": 1'));
    expect(file, contains('"exportedAt": "2026-12-14T11:00:00.000Z"'));
    expect(backupFileName(now), 'home_flow_backup_2026-12-14.json');

    final restored = decodeHomeBackup(file);
    expect(restored, isNotNull);
    expect(restored!.schemaVersion, 1);
    expect(restored.toJson(), home.toJson());
    expect(restored.settings.languageCode, 'en');
    expect(restored.settings.morningReminder, isTrue);
    expect(restored.settings.morningHour, 7);
    expect(restored.settings.morningMinute, 30);
    expect(restored.activeZone?.id, home.activeZone?.id);
  });

  test('старый снимок без версии и части полей дополняется', () {
    final seeded = seedHomeState(DateTime(2026, 12, 14));
    final old = jsonEncode({
      'zones': seeded.zones.map((zone) => zone.toJson()).toList(),
      'morning': seeded.morning.toJson(),
      'routineDay': seeded.routineDay,
    });

    final restored = decodeHomeBackup(old);
    expect(restored, isNotNull);
    expect(restored!.zones.map((zone) => zone.id), [
      for (final zone in seeded.zones) zone.id,
    ]);
    expect(restored.morning.items, hasLength(seeded.morning.items.length));
    expect(restored.evening.items, isEmpty);
    expect(restored.settings.languageCode, 'ru');
    expect(restored.settings.reminders, hasLength(3));
    expect(restored.settings.morningReminder, isFalse);
    expect(restored.settings.autoZoneRotation, isTrue);
    expect(restored.routineDay, seeded.routineDay);
  });

  test('битый или чужой файл не читается', () {
    expect(decodeHomeBackup('{'), isNull);
    expect(decodeHomeBackup('[]'), isNull);
    expect(decodeHomeBackup(''), isNull);
    expect(decodeHomeBackup('{"hello": 1}'), isNull);
    expect(decodeHomeBackup('{"zones": "нет"}'), isNull);
    expect(decodeHomeBackup('{"version": 1}'), isNull);
    expect(decodeHomeBackup('{"version": 2, "home": {"zones": []}}'), isNull);
    expect(
      decodeHomeBackup('{"version": "1", "home": {"zones": [{"id": 1}]}}'),
      isNull,
    );
  });

  test('удачный импорт переписывает дом, битый его не трогает', () async {
    final now = DateTime.now();
    final store = MemoryHomeStore(seedHomeState(now));
    final container = ProviderContainer(
      overrides: [homeStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    final flow = container.read(homeFlowProvider.notifier);
    final before = container.read(homeFlowProvider);

    expect(decodeHomeBackup('{"version": 9, "home": {"zones": []}}'), isNull);
    expect(container.read(homeFlowProvider).toJson(), before.toJson());

    final imported = seedHomeState(now).copyWith(
      settings: seedHomeState(now).settings.copyWith(languageCode: 'en'),
    );
    final parsed = decodeHomeBackup(encodeHomeBackup(imported, now));
    expect(parsed, isNotNull);
    flow.importBackup(parsed!);
    await flow.writesSettled;

    final current = container.read(homeFlowProvider);
    expect(current.settings.languageCode, 'en');
    expect(current.zones, hasLength(before.zones.length));
    expect(store.revision, greaterThan(0));
    expect(store.load(now: now).toJson(), current.toJson());
  });
}

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/core/providers/home_flow.dart';
import 'package:home_flow/core/storage/home_backup.dart';
import 'package:home_flow/core/storage/home_store.dart';
import 'package:home_flow/core/storage/seed_data.dart';
import 'package:home_flow/core/storage/snapshot_codec.dart';
import 'package:home_flow/core/storage/snapshot_schema.dart';

void main() {
  test('старый снимок без schemaVersion мигрирует на текущую', () {
    final seeded = seedHomeState(DateTime(2026, 12, 16, 10));
    final legacy = {
      'zones': seeded.zones.map((zone) => zone.toJson()).toList(),
      'morning': seeded.morning.toJson(),
      'evening': seeded.evening.toJson(),
      'sessions': <Object>[],
      'settings': seeded.settings.toJson(),
      'routineDay': seeded.routineDay,
    };

    final migrated = migrateSnapshotMap(legacy);
    expect(migrated['schemaVersion'], currentSchemaVersion);
    expect(readSchemaVersion(legacy), 1);

    final again = migrateSnapshotMap(migrated);
    expect(again['schemaVersion'], currentSchemaVersion);
    expect(again['routineDay'], seeded.routineDay);

    final home = homeStateFromSnapshotMap(legacy);
    expect(home, isNotNull);
    expect(home!.schemaVersion, currentSchemaVersion);
    expect(home.zones, hasLength(5));
    expect(home.settings.reminders, hasLength(3));
  });

  test('явная версия 1 тоже остаётся актуальной и идемпотентной', () {
    final seeded = seedHomeState(DateTime(2026, 12, 16));
    final map = seeded.toJson();
    expect(map['schemaVersion'], 1);
    final migrated = migrateSnapshotMap(map);
    expect(migrated['schemaVersion'], currentSchemaVersion);
    expect(
      homeStateFromSnapshotMap(migrated)!.toJson(),
      homeStateFromSnapshotMap(map)!.toJson(),
    );
  });

  test('снимок из будущего не читается', () {
    final seeded = seedHomeState(DateTime(2026, 12, 16));
    final future = seeded.toJson()
      ..['schemaVersion'] = currentSchemaVersion + 1;
    expect(homeStateFromSnapshotMap(future), isNull);
    expect(decodeHomeSnapshot(jsonEncode(future)), isNull);
  });

  test('сохранение крутит до пяти копий', () async {
    final now = DateTime(2026, 12, 16, 12);
    final store = MemoryHomeStore(seedHomeState(now));
    store.load(now: now);

    for (var step = 1; step <= 7; step++) {
      final next = store
          .load(now: now)
          .copyWith(
            settings: store
                .load(now: now)
                .settings
                .copyWith(languageCode: step.isEven ? 'en' : 'ru'),
          );
      await store.save(next);
    }

    final backups = store.listBackups();
    expect(backups, hasLength(snapshotBackupSlots));
    expect(backups.map((item) => item.index), [1, 2, 3, 4, 5]);
    // Основной — последняя запись (шаг 7 → ru), слот 1 — предыдущая (en).
    expect(store.load(now: now).settings.languageCode, 'ru');
    expect(store.peekBackup(1)!.settings.languageCode, 'en');
    expect(store.revision, greaterThan(0));
  });

  test('ручная копия и восстановление возвращают прежний дом', () async {
    final now = DateTime(2026, 12, 16, 15);
    final store = MemoryHomeStore(seedHomeState(now));
    final container = ProviderContainer(
      overrides: [homeStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    final flow = container.read(homeFlowProvider.notifier);

    flow.setLanguage('en');
    await flow.writesSettled;
    expect(container.read(homeFlowProvider).settings.languageCode, 'en');

    final created = await flow.createLocalBackup();
    expect(created, isTrue);
    expect(store.listBackups(), isNotEmpty);
    expect(store.peekBackup(1)!.settings.languageCode, 'en');

    flow.setLanguage('ru');
    await flow.writesSettled;
    expect(container.read(homeFlowProvider).settings.languageCode, 'ru');

    final restored = await flow.restoreFromBackup(1);
    expect(restored, isTrue);
    await flow.writesSettled;
    expect(container.read(homeFlowProvider).settings.languageCode, 'en');
  });

  test('битый основной поднимается из свежей копии', () async {
    final now = DateTime(2026, 12, 16, 18);
    final store = MemoryHomeStore(seedHomeState(now));
    await store.save(
      seedHomeState(now).copyWith(
        settings: seedHomeState(now).settings.copyWith(languageCode: 'en'),
      ),
    );
    await store.createBackup();
    await store.save(
      seedHomeState(now).copyWith(
        settings: seedHomeState(now).settings.copyWith(languageCode: 'ru'),
      ),
    );

    store.markMainCorrupt();
    final loaded = store.load(now: now);
    expect(store.lastLoadReport.source, SnapshotLoadSource.backup);
    expect(store.lastLoadReport.recovered, isTrue);
    expect(store.lastLoadReport.needsNotice, isTrue);
    // Слот 1 — состояние до последней записи (en), основной ru потерян.
    expect(loaded.settings.languageCode, 'en');
  });

  test('битый основной и пустые копии дают демо без ложного «успеха»', () {
    final now = DateTime(2026, 12, 16, 19);
    final store = MemoryHomeStore(seedHomeState(now));
    store.markMainCorrupt();
    // Копий нет — только демо.
    final loaded = store.load(now: now);
    expect(store.lastLoadReport.source, SnapshotLoadSource.seed);
    expect(store.lastLoadReport.recovered, isTrue);
    expect(loaded.zones, hasLength(5));
    expect(loaded.settings.languageCode, 'ru');
  });

  test('импорт файла другой эпохи мигрирует и страхует текущий дом', () async {
    final now = DateTime(2026, 12, 16, 20);
    final store = MemoryHomeStore(
      seedHomeState(now).copyWith(
        settings: seedHomeState(now).settings.copyWith(languageCode: 'en'),
      ),
    );
    final container = ProviderContainer(
      overrides: [homeStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    final flow = container.read(homeFlowProvider.notifier);
    expect(container.read(homeFlowProvider).settings.languageCode, 'en');

    final legacySeed = seedHomeState(now);
    final legacyFile = jsonEncode({
      'version': 1,
      'exportedAt': '2026-01-01T00:00:00.000Z',
      'home': {
        'zones': legacySeed.zones.map((zone) => zone.toJson()).toList(),
        'morning': legacySeed.morning.toJson(),
        'evening': legacySeed.evening.toJson(),
        'sessions': <Object>[],
        'settings': legacySeed.settings
            .copyWith(languageCode: 'ru', morningReminder: true)
            .toJson(),
        'routineDay': legacySeed.routineDay,
      },
    });

    final parsed = decodeHomeBackup(legacyFile);
    expect(parsed, isNotNull);
    expect(parsed!.schemaVersion, currentSchemaVersion);
    expect(parsed.settings.morningReminder, isTrue);

    flow.importBackup(parsed);
    await flow.writesSettled;
    expect(container.read(homeFlowProvider).settings.languageCode, 'ru');
    expect(container.read(homeFlowProvider).settings.morningReminder, isTrue);
    expect(store.peekBackup(1)!.settings.languageCode, 'en');
  });

  test('экспорт несёт schemaVersion и exportedAt', () {
    final home = seedHomeState(DateTime(2026, 12, 16));
    final file = encodeHomeBackup(home, DateTime.utc(2026, 12, 16, 9));
    expect(file, contains('"schemaVersion": $currentSchemaVersion'));
    expect(file, contains('"exportedAt": "2026-12-16T09:00:00.000Z"'));
    expect(decodeHomeBackup(file)!.schemaVersion, currentSchemaVersion);
  });
}

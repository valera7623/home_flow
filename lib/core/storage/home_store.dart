import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:hive_flutter/hive_flutter.dart';

import '../logic/day_flow.dart';
import '../models/home_state.dart';
import 'seed_data.dart';
import 'snapshot_codec.dart';
import 'snapshot_schema.dart';

/// Откуда взялся дом при открытии ящика.
enum SnapshotLoadSource {
  /// Основной ключ прочитался.
  main,

  /// Основной был битый, подняли копию.
  backup,

  /// Пустой ящик или все копии тоже битые.
  seed,
}

/// Итог первой загрузки. UI показывает сообщение только после аварии.
class SnapshotLoadReport {
  const SnapshotLoadReport({
    required this.source,
    this.backupIndex,
    this.recovered = false,
  });

  final SnapshotLoadSource source;

  /// 1…[snapshotBackupSlots], если взяли копию.
  final int? backupIndex;

  /// true — основной был битый (или все копии тоже). Первый запуск — false.
  final bool recovered;

  bool get needsNotice =>
      recovered &&
      (source == SnapshotLoadSource.backup ||
          source == SnapshotLoadSource.seed);
}

/// Одна локальная копия с датой записи.
class SnapshotBackupInfo {
  const SnapshotBackupInfo({required this.index, required this.savedAt});

  /// 1 — самая свежая.
  final int index;
  final DateTime savedAt;
}

/// Локальный снимок дома. Реализация на Hive — в приложении,
/// память — в тестах, чтобы не зависеть от файловых блокировок.
abstract class HomeStore {
  HomeState load({DateTime? now});

  /// [revisionMillis] — метка уже известной записи (например, из облака).
  /// Без неё снимок считается только что изменённым на этом устройстве.
  ///
  /// [rotateBackup] — перед записью сдвинуть копии и положить текущий основной
  /// в слот 1. Для восстановления из копии ставят false: копию текущего
  /// уже сделали отдельно.
  Future<void> save(
    HomeState state, {
    int? revisionMillis,
    bool rotateBackup = true,
  });

  /// Момент последней локальной записи, миллисекунды UTC. 0, если метки ещё не было.
  int get revision;

  /// Итог последней [load]. Нужен экрану при старте.
  SnapshotLoadReport get lastLoadReport;

  /// Копии, которые ещё читаются, от свежей к старой.
  List<SnapshotBackupInfo> listBackups();

  /// Кладёт текущий основной снимок в слот 1, не меняя основной.
  Future<bool> createBackup();

  /// Читает копию [index] (1 — самая свежая). null, если слот пуст или битый.
  HomeState? peekBackup(int index);
}

class HiveHomeStore implements HomeStore {
  HiveHomeStore(this._box);

  static const snapshotKey = 'snapshot';

  /// Рядом со снимком, не внутри него: старый дом читается как раньше.
  static const revisionKey = 'sync_revision';

  final Box<dynamic> _box;
  SnapshotLoadReport _lastLoadReport = const SnapshotLoadReport(
    source: SnapshotLoadSource.seed,
  );

  /// Тот же ящик, что и снимок. Онбординг пишет сюда свой ключ и дом не трогает.
  Box<dynamic> get box => _box;

  static Future<HiveHomeStore> open() async {
    await Hive.initFlutter();
    final box = await Hive.openBox<dynamic>('home_flow');
    return HiveHomeStore(box);
  }

  @override
  SnapshotLoadReport get lastLoadReport => _lastLoadReport;

  @override
  HomeState load({DateTime? now}) {
    final moment = now ?? DateTime.now();
    final raw = _box.get(snapshotKey);

    // Пустой ключ — первый запуск, не авария.
    if (raw == null || (raw is String && raw.trim().isEmpty)) {
      final seeded = seedHomeState(moment);
      _lastLoadReport = const SnapshotLoadReport(
        source: SnapshotLoadSource.seed,
      );
      unawaited(save(seeded, rotateBackup: false));
      return seeded;
    }

    final fromMain = decodeHomeSnapshot(raw);
    if (fromMain != null) {
      final rolled = rolloverIfNeeded(fromMain, moment);
      final needsRewrite =
          !identical(rolled, fromMain) ||
          fromMain.schemaVersion != currentSchemaVersion ||
          !_rawHasSchemaVersion(raw);
      _lastLoadReport = const SnapshotLoadReport(
        source: SnapshotLoadSource.main,
      );
      if (needsRewrite) {
        // Миграция и смена дня пишутся без сдвига копий: содержимое то же.
        unawaited(save(rolled, rotateBackup: false));
      }
      return rolled;
    }

    developer.log(
      'Основной снимок повреждён, ищем копию',
      name: 'home_flow.storage',
    );
    for (var index = 1; index <= snapshotBackupSlots; index++) {
      final backup = peekBackup(index);
      if (backup == null) {
        continue;
      }
      final rolled = rolloverIfNeeded(backup, moment);
      _lastLoadReport = SnapshotLoadReport(
        source: SnapshotLoadSource.backup,
        backupIndex: index,
        recovered: true,
      );
      developer.log(
        'Дом восстановлен из копии $index',
        name: 'home_flow.storage',
      );
      // Битый основной заменяем, копии не трогаем: свежая уже в руках.
      unawaited(save(rolled, rotateBackup: false));
      return rolled;
    }

    developer.log(
      'Все копии битые, открываем демо-дом',
      name: 'home_flow.storage',
    );
    final seeded = seedHomeState(moment);
    _lastLoadReport = const SnapshotLoadReport(
      source: SnapshotLoadSource.seed,
      recovered: true,
    );
    unawaited(save(seeded, rotateBackup: false));
    return seeded;
  }

  @override
  int get revision {
    final raw = _box.get(revisionKey);
    if (raw is int && raw > 0) {
      return raw;
    }
    return 0;
  }

  @override
  Future<void> save(
    HomeState state, {
    int? revisionMillis,
    bool rotateBackup = true,
  }) async {
    final millis = revisionMillis ?? DateTime.now().millisecondsSinceEpoch;
    final stamped = state.copyWith(schemaVersion: currentSchemaVersion);
    final encoded = encodeHomeSnapshot(stamped);
    // Сначала собираем карту записи. Основной ключ меняем только в конце
    // пакета: если putAll упадёт, прежний снимок в ящике остаётся.
    final batch = <String, dynamic>{};

    final clears = <String>[];
    if (rotateBackup) {
      final current = _box.get(snapshotKey);
      if (current is String &&
          current.trim().isNotEmpty &&
          decodeHomeSnapshot(current) != null) {
        _queueRotation(
          batch,
          clears,
          current,
          DateTime.now().millisecondsSinceEpoch,
        );
      }
    }

    batch[snapshotKey] = encoded;
    batch[revisionKey] = millis;

    try {
      // Сначала новые значения, потом очистка пустых слотов.
      // Если putAll упадёт, основной ключ ещё старый.
      await _box.putAll(batch);
      if (clears.isNotEmpty) {
        await _box.deleteAll(clears);
      }
      developer.log(
        'Снимок записан'
        '${rotateBackup ? ' (с ротацией копий)' : ''}',
        name: 'home_flow.storage',
      );
    } on Object catch (error, stack) {
      developer.log(
        'Запись снимка не удалась, прежний дом не трогали',
        name: 'home_flow.storage',
        error: error,
        stackTrace: stack,
      );
      rethrow;
    }
  }

  @override
  List<SnapshotBackupInfo> listBackups() {
    final items = <SnapshotBackupInfo>[];
    for (var index = 1; index <= snapshotBackupSlots; index++) {
      final raw = _box.get(_backupKey(index));
      if (raw is! String || decodeHomeSnapshot(raw) == null) {
        continue;
      }
      items.add(
        SnapshotBackupInfo(
          index: index,
          savedAt: DateTime.fromMillisecondsSinceEpoch(
            _backupMillis(index),
            isUtc: true,
          ).toLocal(),
        ),
      );
    }
    return items;
  }

  @override
  Future<bool> createBackup() async {
    final current = _box.get(snapshotKey);
    if (current is! String ||
        current.trim().isEmpty ||
        decodeHomeSnapshot(current) == null) {
      return false;
    }
    final batch = <String, dynamic>{};
    final clears = <String>[];
    _queueRotation(
      batch,
      clears,
      current,
      DateTime.now().millisecondsSinceEpoch,
    );
    try {
      await _box.putAll(batch);
      if (clears.isNotEmpty) {
        await _box.deleteAll(clears);
      }
      developer.log('Ручная копия создана', name: 'home_flow.storage');
      return true;
    } on Object catch (error, stack) {
      developer.log(
        'Ручная копия не записалась',
        name: 'home_flow.storage',
        error: error,
        stackTrace: stack,
      );
      return false;
    }
  }

  @override
  HomeState? peekBackup(int index) {
    if (index < 1 || index > snapshotBackupSlots) {
      return null;
    }
    return decodeHomeSnapshot(_box.get(_backupKey(index)));
  }

  void _queueRotation(
    Map<String, dynamic> batch,
    List<String> clears,
    String currentSnapshot,
    int savedAtMillis,
  ) {
    // Слот 5 вытесняется. 4→5 … 1→2, текущий основной → 1.
    // Читаем старые значения из ящика, не из batch — сдвиг одноразовый.
    for (var index = snapshotBackupSlots; index >= 2; index--) {
      final previous = _box.get(_backupKey(index - 1));
      final previousAt = _box.get(_backupAtKey(index - 1));
      if (previous != null) {
        batch[_backupKey(index)] = previous;
      } else {
        clears.add(_backupKey(index));
      }
      if (previousAt != null) {
        batch[_backupAtKey(index)] = previousAt;
      } else {
        clears.add(_backupAtKey(index));
      }
    }
    batch[_backupKey(1)] = currentSnapshot;
    batch[_backupAtKey(1)] = savedAtMillis;
  }

  int _backupMillis(int index) {
    final raw = _box.get(_backupAtKey(index));
    if (raw is int && raw > 0) {
      return raw;
    }
    return 0;
  }
}

String _backupKey(int index) => 'snapshot_backup_$index';

String _backupAtKey(int index) => 'snapshot_backup_${index}_at';

bool _rawHasSchemaVersion(Object? raw) {
  if (raw is! String) {
    return false;
  }
  try {
    final decoded = jsonDecode(raw);
    return decoded is Map && decoded.containsKey('schemaVersion');
  } on Object {
    return false;
  }
}

/// Хранилище без диска. Удобно для виджет-тестов и проверки ротации.
class MemoryHomeStore implements HomeStore {
  MemoryHomeStore([HomeState? initial]) : _state = initial;

  HomeState? _state;
  int _revision = 0;
  final Map<int, String> _backups = {};
  final Map<int, int> _backupAt = {};
  SnapshotLoadReport _lastLoadReport = const SnapshotLoadReport(
    source: SnapshotLoadSource.seed,
  );
  bool _mainCorrupt = false;

  /// Тестам: следующий [load] видит битый основной, как после порчи файла.
  void markMainCorrupt() {
    _mainCorrupt = true;
  }

  @override
  SnapshotLoadReport get lastLoadReport => _lastLoadReport;

  @override
  int get revision => _revision;

  @override
  HomeState load({DateTime? now}) {
    final moment = now ?? DateTime.now();
    if (_mainCorrupt) {
      _mainCorrupt = false;
      for (var index = 1; index <= snapshotBackupSlots; index++) {
        final backup = peekBackup(index);
        if (backup == null) {
          continue;
        }
        final rolled = rolloverIfNeeded(backup, moment);
        _state = rolled;
        _lastLoadReport = SnapshotLoadReport(
          source: SnapshotLoadSource.backup,
          backupIndex: index,
          recovered: true,
        );
        return rolled;
      }
      final seeded = seedHomeState(moment);
      _state = seeded;
      _lastLoadReport = const SnapshotLoadReport(
        source: SnapshotLoadSource.seed,
        recovered: true,
      );
      return seeded;
    }

    if (_state == null) {
      final seeded = seedHomeState(moment);
      _state = seeded;
      _lastLoadReport = const SnapshotLoadReport(
        source: SnapshotLoadSource.seed,
      );
      return seeded;
    }

    final rolled = rolloverIfNeeded(_state!, moment);
    _state = rolled;
    _lastLoadReport = const SnapshotLoadReport(source: SnapshotLoadSource.main);
    return rolled;
  }

  @override
  Future<void> save(
    HomeState state, {
    int? revisionMillis,
    bool rotateBackup = true,
  }) async {
    final millis = revisionMillis ?? DateTime.now().millisecondsSinceEpoch;
    final stamped = state.copyWith(schemaVersion: currentSchemaVersion);
    if (rotateBackup && _state != null) {
      _rotate(encodeHomeSnapshot(_state!), millis);
    }
    _state = stamped;
    _revision = millis;
  }

  @override
  List<SnapshotBackupInfo> listBackups() {
    final items = <SnapshotBackupInfo>[];
    for (var index = 1; index <= snapshotBackupSlots; index++) {
      if (peekBackup(index) == null) {
        continue;
      }
      items.add(
        SnapshotBackupInfo(
          index: index,
          savedAt: DateTime.fromMillisecondsSinceEpoch(
            _backupAt[index] ?? 0,
            isUtc: true,
          ).toLocal(),
        ),
      );
    }
    return items;
  }

  @override
  Future<bool> createBackup() async {
    if (_state == null) {
      return false;
    }
    _rotate(encodeHomeSnapshot(_state!), DateTime.now().millisecondsSinceEpoch);
    return true;
  }

  @override
  HomeState? peekBackup(int index) {
    return decodeHomeSnapshot(_backups[index]);
  }

  void _rotate(String currentSnapshot, int savedAtMillis) {
    for (var index = snapshotBackupSlots; index >= 2; index--) {
      final previous = _backups[index - 1];
      final previousAt = _backupAt[index - 1];
      if (previous != null) {
        _backups[index] = previous;
      } else {
        _backups.remove(index);
      }
      if (previousAt != null) {
        _backupAt[index] = previousAt;
      } else {
        _backupAt.remove(index);
      }
    }
    _backups[1] = currentSnapshot;
    _backupAt[1] = savedAtMillis;
  }
}

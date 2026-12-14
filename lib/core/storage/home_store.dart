import 'dart:async';
import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import '../logic/day_flow.dart';
import '../models/home_state.dart';
import 'seed_data.dart';

/// Локальный снимок дома. Реализация на Hive — в приложении,
/// память — в тестах, чтобы не зависеть от файловых блокировок.
abstract class HomeStore {
  HomeState load({DateTime? now});

  /// [revisionMillis] — метка уже известной записи (например, из облака).
  /// Без неё снимок считается только что изменённым на этом устройстве.
  Future<void> save(HomeState state, {int? revisionMillis});

  /// Момент последней локальной записи, миллисекунды UTC. 0, если метки ещё не было.
  int get revision;
}

class HiveHomeStore implements HomeStore {
  HiveHomeStore(this._box);

  static const snapshotKey = 'snapshot';

  /// Рядом со снимком, не внутри него: старый дом читается как раньше.
  static const revisionKey = 'sync_revision';

  final Box<dynamic> _box;

  /// Тот же ящик, что и снимок. Онбординг пишет сюда свой ключ и дом не трогает.
  Box<dynamic> get box => _box;

  static Future<HiveHomeStore> open() async {
    await Hive.initFlutter();
    final box = await Hive.openBox<dynamic>('home_flow');
    return HiveHomeStore(box);
  }

  @override
  HomeState load({DateTime? now}) {
    final moment = now ?? DateTime.now();
    final raw = _box.get(snapshotKey);
    final state = _readSnapshot(raw, moment);

    final rolled = rolloverIfNeeded(state, moment);
    if (!identical(rolled, state) || raw is! String) {
      unawaited(save(rolled));
    }
    return rolled;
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
  Future<void> save(HomeState state, {int? revisionMillis}) async {
    final millis = revisionMillis ?? DateTime.now().millisecondsSinceEpoch;
    await _box.put(snapshotKey, jsonEncode(state.toJson()));
    await _box.put(revisionKey, millis);
  }
}

HomeState _readSnapshot(Object? raw, DateTime moment) {
  if (raw is! String || raw.isEmpty) {
    return seedHomeState(moment);
  }
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! Map) {
      throw const FormatException('snapshot');
    }
    return HomeState.fromJson(Map<String, dynamic>.from(decoded));
  } on Object {
    // Повреждённый снимок не блокирует запуск: возвращаем тихий демо-дом.
    return seedHomeState(moment);
  }
}

/// Хранилище без диска. Удобно для виджет-тестов.
class MemoryHomeStore implements HomeStore {
  MemoryHomeStore([HomeState? initial]) : _state = initial;

  HomeState? _state;
  int _revision = 0;

  @override
  int get revision => _revision;

  @override
  HomeState load({DateTime? now}) {
    final moment = now ?? DateTime.now();
    final rolled = rolloverIfNeeded(_state ?? seedHomeState(moment), moment);
    _state = rolled;
    return rolled;
  }

  @override
  Future<void> save(HomeState state, {int? revisionMillis}) async {
    _state = state;
    _revision = revisionMillis ?? DateTime.now().millisecondsSinceEpoch;
  }
}

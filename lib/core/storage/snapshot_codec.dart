import 'dart:convert';
import 'dart:developer' as developer;

import '../models/home_state.dart';
import 'snapshot_schema.dart';

/// Разбор снимка с миграцией. null — битый JSON или версия из будущего.
HomeState? decodeHomeSnapshot(Object? raw) {
  if (raw is! String || raw.trim().isEmpty) {
    return null;
  }
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! Map) {
      return null;
    }
    return homeStateFromSnapshotMap(Map<String, dynamic>.from(decoded));
  } on Object catch (error, stack) {
    developer.log(
      'Снимок не прочитан',
      name: 'home_flow.storage',
      error: error,
      stackTrace: stack,
    );
    return null;
  }
}

/// Карта → дом. Миграции проходят до сборки модели.
HomeState? homeStateFromSnapshotMap(Map<String, dynamic> json) {
  try {
    final migrated = migrateSnapshotMap(json);
    if (migrated['zones'] is! List) {
      return null;
    }
    return HomeState.fromJson(migrated);
  } on Object catch (error, stack) {
    developer.log(
      'Миграция снимка не удалась',
      name: 'home_flow.storage',
      error: error,
      stackTrace: stack,
    );
    return null;
  }
}

String encodeHomeSnapshot(HomeState state) {
  final map = state.toJson();
  map['schemaVersion'] = currentSchemaVersion;
  return jsonEncode(map);
}

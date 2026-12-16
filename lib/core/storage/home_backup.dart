import 'dart:convert';

import '../logic/day_flow.dart';
import '../models/home_state.dart';
import 'snapshot_codec.dart';
import 'snapshot_schema.dart';

/// Версия оболочки файла бэкапа (не путать с [schemaVersion] снимка).
///
/// Шифрования нет: файл может прочитать любой, у кого он оказался.
/// Закрыть его паролем можно было бы отдельно, не меняя сам снимок.
const int homeBackupVersion = 1;

/// Имя вроде `home_flow_backup_2026-12-14.json`. День берётся локальный.
String backupFileName(DateTime when) {
  return 'home_flow_backup_${dayKey(when)}.json';
}

/// Полный дом одним файлом: зоны, задачи, рутины, настройки, напоминания.
String encodeHomeBackup(HomeState home, DateTime exportedAt) {
  final snapshot = home.toJson();
  snapshot['schemaVersion'] = currentSchemaVersion;
  return const JsonEncoder.withIndent('  ').convert({
    'version': homeBackupVersion,
    'schemaVersion': currentSchemaVersion,
    'exportedAt': exportedAt.toUtc().toIso8601String(),
    'home': snapshot,
  });
}

/// Читает файл. null — повреждён, чужая оболочка или снимок из будущего.
///
/// Без поля `version` это прежний снимок Hive: миграция дополняет поля.
HomeState? decodeHomeBackup(String raw) {
  final text = raw.trim();
  if (text.isEmpty) {
    return null;
  }
  Object? decoded;
  try {
    decoded = jsonDecode(text);
  } on FormatException {
    return null;
  }
  if (decoded is! Map) {
    return null;
  }
  final document = Map<String, dynamic>.from(decoded);
  final payload = _payload(document);
  if (payload == null) {
    return null;
  }
  return homeStateFromSnapshotMap(payload);
}

Map<String, dynamic>? _payload(Map<String, dynamic> document) {
  final version = document['version'];
  if (version == null) {
    // Сырой снимок без оболочки экспорта.
    return document;
  }
  if (!_supportedEnvelope(version)) {
    return null;
  }
  final home = document['home'];
  if (home is! Map) {
    return null;
  }
  return Map<String, dynamic>.from(home);
}

bool _supportedEnvelope(Object version) {
  if (version is num) {
    return version == homeBackupVersion;
  }
  return version is String && version == '$homeBackupVersion';
}

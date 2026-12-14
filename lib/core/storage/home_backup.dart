import 'dart:convert';

import '../logic/day_flow.dart';
import '../models/home_state.dart';

/// Версия файла бэкапа. Снимок внутри — тот же JSON, что пишет Hive.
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
  return const JsonEncoder.withIndent('  ').convert({
    'version': homeBackupVersion,
    'exportedAt': exportedAt.toUtc().toIso8601String(),
    'home': home.toJson(),
  });
}

/// Читает файл. null — повреждён или чужая версия, дом трогать нельзя.
///
/// Без поля `version` это прежний снимок Hive: отсутствующие куски
/// добирает [HomeState.fromJson] значениями по умолчанию.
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
  if (payload == null || payload['zones'] is! List) {
    return null;
  }
  try {
    return HomeState.fromJson(payload);
  } on Object {
    return null;
  }
}

Map<String, dynamic>? _payload(Map<String, dynamic> document) {
  final version = document['version'];
  if (version == null) {
    return document;
  }
  if (!_supported(version)) {
    return null;
  }
  final home = document['home'];
  if (home is! Map) {
    return null;
  }
  return Map<String, dynamic>.from(home);
}

bool _supported(Object version) {
  if (version is num) {
    return version == homeBackupVersion;
  }
  return version is String && version == '$homeBackupVersion';
}

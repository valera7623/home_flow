/// Текущая версия JSON-снимка дома. Старые файлы без поля считаются версией 1.
const int currentSchemaVersion = 1;

/// Сколько локальных копий держим рядом с основным снимком.
const int snapshotBackupSlots = 5;

/// Читает версию. Нет поля или 0 — это прежний прототип, версия 1.
int readSchemaVersion(Map<String, dynamic> json) {
  final raw = json['schemaVersion'];
  if (raw is int && raw > 0) {
    return raw;
  }
  if (raw is num && raw > 0) {
    return raw.toInt();
  }
  if (raw is String) {
    final parsed = int.tryParse(raw);
    if (parsed != null && parsed > 0) {
      return parsed;
    }
  }
  return 1;
}

/// Поднимает карту до [currentSchemaVersion]. Идемпотентно: уже актуальная
/// карта просто получает явное поле schemaVersion.
///
/// Будущие шаги: `1 → 2`, `2 → 3` и т.д. Каждый шаг меняет только своё
/// и не ломает уже мигрированные данные.
Map<String, dynamic> migrateSnapshotMap(Map<String, dynamic> raw) {
  var map = Map<String, dynamic>.from(raw);
  var version = readSchemaVersion(map);
  if (version > currentSchemaVersion) {
    throw FormatException(
      'снимок новее приложения: $version > $currentSchemaVersion',
    );
  }
  while (version < currentSchemaVersion) {
    map = _migrateStep(version, map);
    version += 1;
    map['schemaVersion'] = version;
  }
  map['schemaVersion'] = currentSchemaVersion;
  return map;
}

/// Один шаг цепочки. Пока текущая версия 1, сюда ничего не входит —
/// цикл выше только проставляет поле. Заготовка для следующих релизов.
Map<String, dynamic> _migrateStep(int fromVersion, Map<String, dynamic> map) {
  switch (fromVersion) {
    // Пример: case 1: return _migrate1to2(map);
    default:
      return Map<String, dynamic>.from(map);
  }
}

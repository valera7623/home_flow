import 'dart:convert';

/// Кто побеждает при тихом сличении. Выбор при входе решает человек, не эта функция.
enum RevisionWinner { local, cloud, same }

enum SyncProblem { notConfigured, offline, cancelled, failed }

class SyncException implements Exception {
  const SyncException(this.problem);

  final SyncProblem problem;
}

/// Снимок дома и момент записи. В Firestore это один документ.
class CloudEnvelope {
  const CloudEnvelope({required this.snapshot, required this.updatedAtMillis});

  static const schema = 1;

  final Map<String, dynamic> snapshot;
  final int updatedAtMillis;

  Map<String, dynamic> toDocument() => {
    'schema': schema,
    'updatedAt': updatedAtMillis,
    'snapshot': jsonEncode(snapshot),
  };

  /// Битый или пустой документ — как будто облако ещё ничего не хранит.
  static CloudEnvelope? fromDocument(Map<String, dynamic>? data) {
    if (data == null) {
      return null;
    }
    final updated = _millis(data['updatedAt']);
    final raw = data['snapshot'];
    if (updated == null || raw is! String || raw.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return null;
      }
      return CloudEnvelope(
        snapshot: Map<String, dynamic>.from(decoded),
        updatedAtMillis: updated,
      );
    } on FormatException {
      return null;
    }
  }
}

/// Нет документа — побеждает устройство. Иначе больше метка времени.
RevisionWinner newerRevision({
  required int localMillis,
  required int? cloudMillis,
}) {
  if (cloudMillis == null) {
    return RevisionWinner.local;
  }
  if (localMillis > cloudMillis) {
    return RevisionWinner.local;
  }
  if (cloudMillis > localMillis) {
    return RevisionWinner.cloud;
  }
  return RevisionWinner.same;
}

/// Метка для отправки. [overtakeCloud] — человек явно оставил локальный дом,
/// даже если в облаке записано более позднее время.
int uploadStamp({
  required int localMillis,
  required int? cloudMillis,
  required int nowMillis,
  required bool overtakeCloud,
}) {
  var stamp = localMillis > 0 ? localMillis : nowMillis;
  if (overtakeCloud && cloudMillis != null && stamp <= cloudMillis) {
    final ahead = cloudMillis + 1;
    stamp = ahead > nowMillis ? ahead : nowMillis;
  }
  return stamp;
}

int? _millis(Object? raw) {
  if (raw is int) {
    return raw;
  }
  if (raw is num) {
    return raw.toInt();
  }
  return null;
}

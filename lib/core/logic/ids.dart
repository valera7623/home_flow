int _sequence = 0;

/// Короткий локальный id. Точность до микросекунды плюс счётчик,
/// чтобы два пункта, добавленные подряд, не совпали.
String createId() {
  _sequence = (_sequence + 1) % 10000;
  return '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}$_sequence';
}

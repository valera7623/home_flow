import 'localized_text.dart';

/// Один маленький шаг внутри зоны.
class Task {
  const Task({
    required this.id,
    required this.title,
    required this.isDone,
    required this.zoneId,
    required this.order,
    this.completedOn,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String? ?? '',
      title: LocalizedText.fromJson(_map(json['title'])),
      isDone: json['isDone'] == true,
      zoneId: json['zoneId'] as String? ?? '',
      order: json['order'] as int? ?? 0,
      completedOn: _date(json['completedOn']),
    );
  }

  final String id;
  final LocalizedText title;
  final bool isDone;
  final String zoneId;
  final int order;

  /// Когда пункт отметили. Нужно, чтобы вчерашнее не попадало в «сегодня».
  final DateTime? completedOn;

  Task copyWith({
    LocalizedText? title,
    bool? isDone,
    int? order,
    DateTime? completedOn,
    bool clearCompletedOn = false,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
      zoneId: zoneId,
      order: order ?? this.order,
      completedOn: clearCompletedOn ? null : completedOn ?? this.completedOn,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title.toJson(),
    'isDone': isDone,
    'zoneId': zoneId,
    'order': order,
    'completedOn': completedOn?.toIso8601String(),
  };
}

Map<String, dynamic> _map(Object? value) {
  if (value is Map<String, dynamic>) {
    return value;
  }
  if (value is Map) {
    return Map<String, dynamic>.from(value);
  }
  return const {};
}

DateTime? _date(Object? value) {
  if (value is! String || value.isEmpty) {
    return null;
  }
  return DateTime.tryParse(value);
}

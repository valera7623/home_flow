import 'localized_text.dart';

enum RoutineType { morning, evening }

/// Пункт утренней или вечерней рутины.
class RoutineItem {
  const RoutineItem({
    required this.id,
    required this.title,
    required this.isDone,
    required this.order,
    this.completedOn,
  });

  factory RoutineItem.fromJson(Map<String, dynamic> json) {
    final title = json['title'];
    return RoutineItem(
      id: json['id'] as String? ?? '',
      title: LocalizedText.fromJson(
        title is Map ? Map<String, dynamic>.from(title) : const {},
      ),
      isDone: json['isDone'] == true,
      order: json['order'] as int? ?? 0,
      completedOn: json['completedOn'] is String
          ? DateTime.tryParse(json['completedOn'] as String)
          : null,
    );
  }

  final String id;
  final LocalizedText title;
  final bool isDone;
  final int order;
  final DateTime? completedOn;

  RoutineItem copyWith({
    LocalizedText? title,
    bool? isDone,
    int? order,
    DateTime? completedOn,
    bool clearCompletedOn = false,
  }) {
    return RoutineItem(
      id: id,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
      order: order ?? this.order,
      completedOn: clearCompletedOn ? null : completedOn ?? this.completedOn,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title.toJson(),
    'isDone': isDone,
    'order': order,
    'completedOn': completedOn?.toIso8601String(),
  };
}

class Routine {
  const Routine({required this.type, required this.items});

  factory Routine.fromJson(Map<String, dynamic> json) {
    final rawItems = json['items'];
    final items = <RoutineItem>[
      if (rawItems is List)
        for (final item in rawItems)
          if (item is Map)
            RoutineItem.fromJson(Map<String, dynamic>.from(item)),
    ]..sort((a, b) => a.order.compareTo(b.order));

    return Routine(
      type: json['type'] == 'evening'
          ? RoutineType.evening
          : RoutineType.morning,
      items: items,
    );
  }

  final RoutineType type;
  final List<RoutineItem> items;

  int get doneCount => items.where((item) => item.isDone).length;

  double get progress => items.isEmpty ? 0 : doneCount / items.length;

  /// Новый день: пункты снова свободны, сам список не трогаем.
  Routine cleared() {
    return Routine(
      type: type,
      items: [
        for (final item in items)
          item.copyWith(isDone: false, clearCompletedOn: true),
      ],
    );
  }

  Routine copyWith({List<RoutineItem>? items}) {
    return Routine(type: type, items: items ?? this.items);
  }

  Map<String, dynamic> toJson() => {
    'type': type == RoutineType.evening ? 'evening' : 'morning',
    'items': items.map((item) => item.toJson()).toList(),
  };
}

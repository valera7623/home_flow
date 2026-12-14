import 'task.dart';
import 'localized_text.dart';

/// Зона дома. Активна не больше одной — это «зона недели».
class Zone {
  const Zone({
    required this.id,
    required this.name,
    required this.tasks,
    required this.isActive,
  });

  factory Zone.fromJson(Map<String, dynamic> json) {
    final rawTasks = json['tasks'];
    final tasks = <Task>[
      if (rawTasks is List)
        for (final item in rawTasks)
          if (item is Map) Task.fromJson(Map<String, dynamic>.from(item)),
    ]..sort((a, b) => a.order.compareTo(b.order));

    final name = json['name'];
    return Zone(
      id: json['id'] as String? ?? '',
      name: LocalizedText.fromJson(
        name is Map ? Map<String, dynamic>.from(name) : const {},
      ),
      tasks: tasks,
      isActive: json['isActive'] == true,
    );
  }

  final String id;
  final LocalizedText name;
  final List<Task> tasks;
  final bool isActive;

  int get doneCount => tasks.where((task) => task.isDone).length;

  double get progress => tasks.isEmpty ? 0 : doneCount / tasks.length;

  Zone copyWith({LocalizedText? name, List<Task>? tasks, bool? isActive}) {
    return Zone(
      id: id,
      name: name ?? this.name,
      tasks: tasks ?? this.tasks,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name.toJson(),
    'tasks': tasks.map((task) => task.toJson()).toList(),
    'isActive': isActive,
  };
}

/// Короткая сессия таймера. [completed] — человек дошёл до конца
/// или сам отметил сделанное.
class TimerSession {
  const TimerSession({
    required this.id,
    required this.durationSeconds,
    required this.elapsedSeconds,
    required this.completed,
    required this.createdAt,
  });

  factory TimerSession.fromJson(Map<String, dynamic> json) {
    return TimerSession(
      id: json['id'] as String? ?? '',
      durationSeconds: json['durationSeconds'] as int? ?? 0,
      elapsedSeconds: json['elapsedSeconds'] as int? ?? 0,
      completed: json['completed'] == true,
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  final String id;
  final int durationSeconds;
  final int elapsedSeconds;
  final bool completed;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'durationSeconds': durationSeconds,
    'elapsedSeconds': elapsedSeconds,
    'completed': completed,
    'createdAt': createdAt.toIso8601String(),
  };
}

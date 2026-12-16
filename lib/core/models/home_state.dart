import '../storage/snapshot_schema.dart';
import 'app_settings.dart';
import 'routine.dart';
import 'timer_session.dart';
import 'zone.dart';

/// Снимок всего, что живёт на устройстве.
class HomeState {
  const HomeState({
    required this.zones,
    required this.morning,
    required this.evening,
    required this.sessions,
    required this.settings,
    required this.routineDay,
    this.schemaVersion = currentSchemaVersion,
  });

  factory HomeState.fromJson(Map<String, dynamic> json) {
    final rawZones = json['zones'];
    return HomeState(
      zones: [
        if (rawZones is List)
          for (final item in rawZones)
            if (item is Map) Zone.fromJson(Map<String, dynamic>.from(item)),
      ],
      morning: _routine(json['morning'], RoutineType.morning),
      evening: _routine(json['evening'], RoutineType.evening),
      sessions: _sessions(json['sessions']),
      settings: json['settings'] is Map
          ? AppSettings.fromJson(
              Map<String, dynamic>.from(json['settings'] as Map),
            )
          : AppSettings(),
      routineDay: json['routineDay'] as String? ?? '',
      schemaVersion: readSchemaVersion(json),
    );
  }

  final List<Zone> zones;
  final Routine morning;
  final Routine evening;
  final List<TimerSession> sessions;
  final AppSettings settings;

  /// Календарный день, к которому относятся отметки рутин. Формат yyyy-MM-dd.
  final String routineDay;

  /// Версия JSON. Старые снимки без поля читаются как 1.
  final int schemaVersion;

  Zone? get activeZone {
    for (final zone in zones) {
      if (zone.isActive) {
        return zone;
      }
    }
    return zones.isEmpty ? null : zones.first;
  }

  HomeState copyWith({
    List<Zone>? zones,
    Routine? morning,
    Routine? evening,
    List<TimerSession>? sessions,
    AppSettings? settings,
    String? routineDay,
    int? schemaVersion,
  }) {
    return HomeState(
      zones: zones ?? this.zones,
      morning: morning ?? this.morning,
      evening: evening ?? this.evening,
      sessions: sessions ?? this.sessions,
      settings: settings ?? this.settings,
      routineDay: routineDay ?? this.routineDay,
      schemaVersion: schemaVersion ?? this.schemaVersion,
    );
  }

  Map<String, dynamic> toJson() => {
    'schemaVersion': schemaVersion,
    'zones': zones.map((zone) => zone.toJson()).toList(),
    'morning': morning.toJson(),
    'evening': evening.toJson(),
    'sessions': sessions.map((session) => session.toJson()).toList(),
    'settings': settings.toJson(),
    'routineDay': routineDay,
  };
}

Routine _routine(Object? raw, RoutineType fallback) {
  if (raw is Map) {
    return Routine.fromJson(Map<String, dynamic>.from(raw));
  }
  return Routine(type: fallback, items: const []);
}

List<TimerSession> _sessions(Object? raw) {
  if (raw is! List) {
    return const [];
  }
  return [
    for (final item in raw)
      if (item is Map) TimerSession.fromJson(Map<String, dynamic>.from(item)),
  ];
}

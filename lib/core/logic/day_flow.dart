import '../models/home_state.dart';
import '../models/task.dart';
import '../models/timer_session.dart';

/// Локальная календарная дата без времени, чтобы смена дня не зависела от UTC.
String dayKey(DateTime date) {
  final local = date.toLocal();
  final month = local.month.toString().padLeft(2, '0');
  final day = local.day.toString().padLeft(2, '0');
  return '${local.year}-$month-$day';
}

/// Понедельник текущей недели. Смена зоны опирается на него, а не на час открытия.
String weekKey(DateTime date) {
  final local = date.toLocal();
  final day = DateTime(local.year, local.month, local.day);
  final monday = day.subtract(Duration(days: day.weekday - DateTime.monday));
  return dayKey(monday);
}

/// Смена календарного дня.
///
/// Незакрытые пункты рутины не становятся долгом и не копятся:
/// с новым утром список просто начинается сначала.
/// Задачи зоны остаются — к ним можно вернуться, когда будет удобно.
HomeState rolloverIfNeeded(HomeState state, DateTime now) {
  final today = dayKey(now);
  if (state.routineDay == today) {
    return state;
  }
  return state.copyWith(
    routineDay: today,
    morning: state.morning.cleared(),
    evening: state.evening.cleared(),
  );
}

/// Маленькие шаги за сегодня: рутины, задачи зоны, отмеченные сегодня,
/// и завершённые сессии таймера. Вчерашнее сюда не входит.
int stepsToday(HomeState state, DateTime now) {
  final today = dayKey(now);
  final routines = state.morning.doneCount + state.evening.doneCount;
  final zoneSteps = state.zones
      .expand((zone) => zone.tasks)
      .where((task) => _doneToday(task, today))
      .length;
  final timers = state.sessions
      .where((session) => _sessionToday(session, today))
      .length;
  return routines + zoneSteps + timers;
}

/// Пять шагов заполняют кольцо. Это потолок рисунка, а не дневная норма.
double dayFill(int steps) {
  if (steps <= 0) {
    return 0;
  }
  return (steps / 5).clamp(0, 1).toDouble();
}

bool _doneToday(Task task, String today) {
  final completedOn = task.completedOn;
  return task.isDone && completedOn != null && dayKey(completedOn) == today;
}

bool _sessionToday(TimerSession session, String today) {
  return session.completed && dayKey(session.createdAt) == today;
}

/// mm:ss для таймера.
String formatClock(int totalSeconds) {
  final safe = totalSeconds < 0 ? 0 : totalSeconds;
  final minutes = (safe ~/ 60).toString().padLeft(2, '0');
  final seconds = (safe % 60).toString().padLeft(2, '0');
  return '$minutes:$seconds';
}

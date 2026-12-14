import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/logic/ids.dart';
import '../../core/models/timer_session.dart';
import '../../core/providers/home_flow.dart';

/// Живой таймер. Не сбрасывается при уходе с экрана:
/// провайдер живёт всё время работы приложения.
final focusTimerProvider = NotifierProvider<FocusTimer, FocusTimerState>(
  FocusTimer.new,
);

class FocusTimerState {
  const FocusTimerState({
    required this.totalMillis,
    required this.remainingMillis,
    required this.isRunning,
    required this.finished,
    required this.pristine,
  });

  factory FocusTimerState.idle(int minutes) {
    final millis = minutes * 60000;
    return FocusTimerState(
      totalMillis: millis,
      remainingMillis: millis,
      isRunning: false,
      finished: false,
      pristine: true,
    );
  }

  final int totalMillis;
  final int remainingMillis;
  final bool isRunning;
  final bool finished;

  /// Ещё не запускали — длительность можно сменить без потери прогресса.
  final bool pristine;

  int get totalMinutes => totalMillis ~/ 60000;

  int get displaySeconds {
    if (remainingMillis <= 0) {
      return 0;
    }
    return (remainingMillis / 1000).ceil();
  }

  /// Доля оставшегося времени: кольцо полное в начале и тает к нулю.
  double get remainingFraction {
    if (totalMillis == 0) {
      return 0;
    }
    return (remainingMillis / totalMillis).clamp(0, 1).toDouble();
  }

  FocusTimerState copyWith({
    int? remainingMillis,
    bool? isRunning,
    bool? finished,
    bool? pristine,
  }) {
    return FocusTimerState(
      totalMillis: totalMillis,
      remainingMillis: remainingMillis ?? this.remainingMillis,
      isRunning: isRunning ?? this.isRunning,
      finished: finished ?? this.finished,
      pristine: pristine ?? this.pristine,
    );
  }
}

class FocusTimer extends Notifier<FocusTimerState> {
  Timer? _ticker;
  DateTime? _endsAt;

  @override
  FocusTimerState build() {
    ref.onDispose(() => _ticker?.cancel());
    return FocusTimerState.idle(15);
  }

  /// Главный экран открывает таймер сразу на 15 минут.
  /// Уже идущую сессию не перебиваем.
  void adoptRequest(int minutes) {
    if (!state.pristine) {
      return;
    }
    final allowed = switch (minutes) {
      5 || 10 || 15 => minutes,
      _ => 15,
    };
    if (state.totalMinutes == allowed) {
      return;
    }
    state = FocusTimerState.idle(allowed);
  }

  void selectMinutes(int minutes) {
    if (state.isRunning || (!state.pristine && !state.finished)) {
      return;
    }
    final allowed = switch (minutes) {
      5 || 10 || 15 => minutes,
      _ => 15,
    };
    _ticker?.cancel();
    state = FocusTimerState.idle(allowed);
  }

  void start() {
    if (state.isRunning || state.finished) {
      return;
    }
    final remaining = state.remainingMillis <= 0
        ? state.totalMillis
        : state.remainingMillis;
    _endsAt = DateTime.now().add(Duration(milliseconds: remaining));
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 100), (_) => _tick());
    state = state.copyWith(
      remainingMillis: remaining,
      isRunning: true,
      finished: false,
      pristine: false,
    );
  }

  void pause() {
    if (!state.isRunning) {
      return;
    }
    _ticker?.cancel();
    state = state.copyWith(remainingMillis: _leftMillis(), isRunning: false);
  }

  void discard() {
    _ticker?.cancel();
    state = FocusTimerState.idle(state.totalMinutes);
  }

  /// Остановили раньше и всё равно хотят засчитать шаг.
  void markPartial() {
    _ticker?.cancel();
    final elapsedMillis = state.totalMillis - state.remainingMillis;
    final elapsedSeconds = (elapsedMillis / 1000).round().clamp(
      1,
      state.totalMinutes * 60,
    );
    _save(
      elapsedSeconds: elapsedSeconds,
      plannedSeconds: state.totalMinutes * 60,
    );
    state = FocusTimerState.idle(state.totalMinutes);
  }

  void _tick() {
    final left = _leftMillis();
    if (left <= 0) {
      _finish();
      return;
    }
    state = state.copyWith(
      remainingMillis: left,
      isRunning: true,
      pristine: false,
    );
  }

  void _finish() {
    if (state.finished) {
      return;
    }
    _ticker?.cancel();
    final planned = state.totalMinutes * 60;
    state = state.copyWith(
      remainingMillis: 0,
      isRunning: false,
      finished: true,
      pristine: false,
    );
    // Конец круга сам считается маленькой победой — отдельное нажатие не нужно.
    _save(elapsedSeconds: planned, plannedSeconds: planned);
  }

  void _save({required int elapsedSeconds, required int plannedSeconds}) {
    ref
        .read(homeFlowProvider.notifier)
        .addSession(
          TimerSession(
            id: createId(),
            durationSeconds: plannedSeconds,
            elapsedSeconds: elapsedSeconds,
            completed: true,
            createdAt: DateTime.now(),
          ),
        );
  }

  int _leftMillis() {
    final ends = _endsAt;
    if (ends == null) {
      return state.remainingMillis;
    }
    final left = ends.difference(DateTime.now()).inMilliseconds;
    return left < 0 ? 0 : left;
  }
}

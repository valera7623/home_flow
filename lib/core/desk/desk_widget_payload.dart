import '../logic/day_flow.dart';
import '../models/home_state.dart';

/// Потолок кольца на «Сегодня». Виджет показывает ту же шкалу, не бесконечный счёт.
const int deskDayCeiling = 5;

/// То, что рисует Android-виджет. Считается в приложении и кладётся в его память.
class DeskWidgetPayload {
  const DeskWidgetPayload({
    required this.zoneName,
    required this.caption,
    required this.stepsLabel,
    required this.stepsZero,
    required this.progress,
    required this.dayKey,
    required this.timerLabel,
  });

  final String zoneName;
  final String caption;
  final String stepsLabel;
  final String stepsZero;
  final int progress;
  final String dayKey;
  final String timerLabel;
}

DeskWidgetPayload deskWidgetPayload(HomeState state, DateTime now) {
  try {
    final english = state.settings.languageCode == 'en';
    final steps = stepsToday(state, now);
    final shown = steps <= 0
        ? 0
        : steps > deskDayCeiling
        ? deskDayCeiling
        : steps;
    final zone = state.activeZone?.name.resolve(english ? 'en' : 'ru') ?? '';
    return DeskWidgetPayload(
      zoneName: zone.isEmpty ? (english ? 'Home' : 'Дом') : zone,
      caption: english ? 'Zone of the week' : 'Зона недели',
      stepsLabel: english
          ? '$shown of $deskDayCeiling'
          : '$shown из $deskDayCeiling',
      stepsZero: english ? '0 of $deskDayCeiling' : '0 из $deskDayCeiling',
      progress: (dayFill(steps) * 100).round().clamp(0, 100),
      dayKey: dayKey(now),
      timerLabel: english ? '15 min' : '15 минут',
    );
  } on Object {
    // Во время миграции или битого снимка виджет не должен падать.
    final english = state.settings.languageCode == 'en';
    return DeskWidgetPayload(
      zoneName: english ? 'Home' : 'Дом',
      caption: english ? 'Zone of the week' : 'Зона недели',
      stepsLabel: english ? '0 of $deskDayCeiling' : '0 из $deskDayCeiling',
      stepsZero: english ? '0 of $deskDayCeiling' : '0 из $deskDayCeiling',
      progress: 0,
      dayKey: dayKey(now),
      timerLabel: english ? '15 min' : '15 минут',
    );
  }
}

/// Куда вести нажатие. Чужие ссылки игнорируем.
String? deskWidgetLocation(Uri? uri) {
  if (uri == null || uri.scheme != 'homeflow') {
    return null;
  }
  return switch (uri.host) {
    'timer' => '/timer?minutes=15',
    'home' => '/',
    _ => null,
  };
}

/// Виджет на другом календарном дне показывает нулевой прогресс.
bool deskWidgetSameDay(String? storedDayKey, DateTime now) {
  if (storedDayKey == null || storedDayKey.trim().isEmpty) {
    return false;
  }
  return storedDayKey == dayKey(now);
}

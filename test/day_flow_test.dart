import 'package:flutter_test/flutter_test.dart';
import 'package:home_flow/core/logic/day_flow.dart';
import 'package:home_flow/core/models/home_state.dart';
import 'package:home_flow/core/models/localized_text.dart';
import 'package:home_flow/core/models/timer_session.dart';
import 'package:home_flow/core/storage/seed_data.dart';

void main() {
  test('демо-дом содержит пять зон и одну активную', () {
    final state = seedHomeState(DateTime(2026, 12, 14, 9));
    expect(state.zones, hasLength(5));
    expect(state.zones.where((zone) => zone.isActive), hasLength(1));
    expect(state.activeZone?.id, 'entry');
    expect(state.morning.items, isNotEmpty);
    expect(state.evening.items, isNotEmpty);
    expect(state.settings.languageCode, 'ru');
  });

  test('новый день тихо сбрасывает рутины и оставляет задачи зоны', () {
    final monday = DateTime(2026, 12, 14, 9);
    final seeded = seedHomeState(monday);
    final done = seeded.copyWith(
      morning: seeded.morning.copyWith(
        items: [
          seeded.morning.items.first.copyWith(
            isDone: true,
            completedOn: monday,
          ),
          ...seeded.morning.items.skip(1),
        ],
      ),
      zones: [
        seeded.zones.first.copyWith(
          tasks: [
            seeded.zones.first.tasks.first.copyWith(
              isDone: true,
              completedOn: monday,
            ),
            ...seeded.zones.first.tasks.skip(1),
          ],
        ),
        ...seeded.zones.skip(1),
      ],
    );

    final tuesday = rolloverIfNeeded(done, DateTime(2026, 12, 15, 8));

    expect(tuesday.morning.items.first.isDone, isFalse);
    expect(tuesday.morning.items.first.completedOn, isNull);
    expect(tuesday.zones.first.tasks.first.isDone, isTrue);
    expect(tuesday.routineDay, '2026-12-15');
  });

  test('в тот же день снимок не подменяется', () {
    final morning = DateTime(2026, 12, 14, 8);
    final state = seedHomeState(morning);
    expect(
      identical(rolloverIfNeeded(state, DateTime(2026, 12, 14, 21)), state),
      isTrue,
    );
  });

  test('в прогресс дня не попадает вчерашнее', () {
    final today = DateTime(2026, 12, 14, 18);
    final yesterday = DateTime(2026, 12, 13, 18);
    final seeded = seedHomeState(today);
    final state = seeded.copyWith(
      morning: seeded.morning.copyWith(
        items: [
          seeded.morning.items.first.copyWith(isDone: true, completedOn: today),
          ...seeded.morning.items.skip(1),
        ],
      ),
      zones: [
        seeded.zones.first.copyWith(
          tasks: [
            seeded.zones.first.tasks.first.copyWith(
              isDone: true,
              completedOn: today,
            ),
            seeded.zones.first.tasks[1].copyWith(
              isDone: true,
              completedOn: yesterday,
            ),
            ...seeded.zones.first.tasks.skip(2),
          ],
        ),
        ...seeded.zones.skip(1),
      ],
      sessions: [
        TimerSession(
          id: 'now',
          durationSeconds: 900,
          elapsedSeconds: 900,
          completed: true,
          createdAt: today,
        ),
        TimerSession(
          id: 'old',
          durationSeconds: 900,
          elapsedSeconds: 900,
          completed: true,
          createdAt: yesterday,
        ),
      ],
    );

    expect(stepsToday(state, today), 3);
    expect(dayFill(0), 0);
    expect(dayFill(5), 1);
    expect(dayFill(8), 1);
  });

  test('снимок переживает json и обратно', () {
    final state = seedHomeState(DateTime(2026, 12, 14, 9));
    final restored = HomeState.fromJson(state.toJson());
    expect(restored.zones.map((zone) => zone.id), [
      'entry',
      'kitchen',
      'bathroom',
      'bedroom',
      'living',
    ]);
    expect(restored.activeZone?.name.resolve('en'), 'Entryway');
    expect(
      restored.evening.items.last.title.resolve('ru'),
      'Отметить, что на сегодня достаточно',
    );
    expect(restored.routineDay, '2026-12-14');
  });

  test('часы таймера держат две цифры', () {
    expect(formatClock(15 * 60), '15:00');
    expect(formatClock(65), '01:05');
    expect(formatClock(0), '00:00');
  });

  test('перевод демо-текста зависит от языка', () {
    const title = LocalizedText(ru: 'Кухня', en: 'Kitchen');
    expect(title.resolve('ru'), 'Кухня');
    expect(title.resolve('en'), 'Kitchen');
    expect(LocalizedText.both('  Свой шаг  ').resolve('en'), 'Свой шаг');
  });
}

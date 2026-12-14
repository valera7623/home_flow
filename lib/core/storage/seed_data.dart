import '../logic/day_flow.dart';
import '../models/app_settings.dart';
import '../models/home_state.dart';
import '../models/localized_text.dart';
import '../models/routine.dart';
import '../models/task.dart';
import '../models/zone.dart';

/// Демо-дом: пять зон, две рутины, одна активная зона.
/// Тексты сразу на русском и английском, чтобы переключатель языка
/// менял и готовые пункты, а не только подписи интерфейса.
HomeState seedHomeState(DateTime now) {
  return HomeState(
    zones: [_entry, _kitchen, _bathroom, _bedroom, _living],
    morning: _morning,
    evening: _evening,
    sessions: const [],
    settings: AppSettings(),
    routineDay: dayKey(now),
  );
}

Task _task(String id, String zoneId, int order, String ru, String en) {
  return Task(
    id: id,
    zoneId: zoneId,
    order: order,
    title: LocalizedText(ru: ru, en: en),
    isDone: false,
  );
}

RoutineItem _item(String id, int order, String ru, String en) {
  return RoutineItem(
    id: id,
    order: order,
    title: LocalizedText(ru: ru, en: en),
    isDone: false,
  );
}

final _entry = Zone(
  id: 'entry',
  name: const LocalizedText(ru: 'Прихожая', en: 'Entryway'),
  isActive: true,
  tasks: [
    _task('entry-1', 'entry', 0, 'Протереть зеркало', 'Wipe the mirror'),
    _task(
      'entry-2',
      'entry',
      1,
      'Убрать одну пару обуви на место',
      'Put one pair of shoes away',
    ),
    _task('entry-3', 'entry', 2, 'Протереть полку', 'Wipe the shelf'),
  ],
);

final _kitchen = Zone(
  id: 'kitchen',
  name: const LocalizedText(ru: 'Кухня', en: 'Kitchen'),
  isActive: false,
  tasks: [
    _task(
      'kitchen-1',
      'kitchen',
      0,
      'Освободить столешницу',
      'Clear the counter',
    ),
    _task('kitchen-2', 'kitchen', 1, 'Сполоснуть раковину', 'Rinse the sink'),
    _task('kitchen-3', 'kitchen', 2, 'Протереть плиту', 'Wipe the stove'),
    _task(
      'kitchen-4',
      'kitchen',
      3,
      'Убрать один лишний предмет',
      'Put away one stray item',
    ),
  ],
);

final _bathroom = Zone(
  id: 'bathroom',
  name: const LocalizedText(ru: 'Ванная', en: 'Bathroom'),
  isActive: false,
  tasks: [
    _task('bathroom-1', 'bathroom', 0, 'Протереть раковину', 'Wipe the sink'),
    _task('bathroom-2', 'bathroom', 1, 'Повесить полотенца', 'Hang the towels'),
    _task(
      'bathroom-3',
      'bathroom',
      2,
      'Быстро протереть зеркало',
      'Quickly wipe the mirror',
    ),
  ],
);

final _bedroom = Zone(
  id: 'bedroom',
  name: const LocalizedText(ru: 'Спальня', en: 'Bedroom'),
  isActive: false,
  tasks: [
    _task('bedroom-1', 'bedroom', 0, 'Заправить кровать', 'Make the bed'),
    _task(
      'bedroom-2',
      'bedroom',
      1,
      'Убрать одежду со стула',
      'Clear clothes off the chair',
    ),
    _task(
      'bedroom-3',
      'bedroom',
      2,
      'Протереть тумбочку',
      'Wipe the nightstand',
    ),
  ],
);

final _living = Zone(
  id: 'living',
  name: const LocalizedText(ru: 'Гостиная', en: 'Living room'),
  isActive: false,
  tasks: [
    _task('living-1', 'living', 0, 'Сложить плед', 'Fold the throw'),
    _task(
      'living-2',
      'living',
      1,
      'Освободить одну поверхность',
      'Clear one surface',
    ),
    _task('living-3', 'living', 2, 'Протереть столик', 'Wipe the table'),
  ],
);

final _morning = Routine(
  type: RoutineType.morning,
  items: [
    _item('morning-1', 0, 'Заправить кровать', 'Make the bed'),
    _item('morning-2', 1, 'Умыться и одеться', 'Wash up and get dressed'),
    _item('morning-3', 2, 'Выпить стакан воды', 'Drink a glass of water'),
    _item(
      'morning-4',
      3,
      'Открыть окно на минуту',
      'Open a window for a minute',
    ),
    _item(
      'morning-5',
      4,
      'Один шаг в зоне недели',
      'One step in the weekly zone',
    ),
  ],
);

final _evening = Routine(
  type: RoutineType.evening,
  items: [
    _item(
      'evening-1',
      0,
      'Протереть кухонную раковину',
      'Wipe the kitchen sink',
    ),
    _item(
      'evening-2',
      1,
      'Подготовить одежду на завтра',
      'Set out clothes for tomorrow',
    ),
    _item(
      'evening-3',
      2,
      'Коротко взглянуть на прихожую',
      'Glance at the entryway',
    ),
    _item('evening-4', 3, 'Приглушить свет', 'Dim the lights'),
    _item(
      'evening-5',
      4,
      'Отметить, что на сегодня достаточно',
      'Notice that today was enough',
    ),
  ],
);

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../logic/day_flow.dart';
import '../logic/ids.dart';
import '../models/app_settings.dart';
import '../models/home_reminder.dart';
import '../models/home_state.dart';
import '../models/localized_text.dart';
import '../models/routine.dart';
import '../models/task.dart';
import '../models/timer_session.dart';
import '../models/zone.dart';
import '../storage/home_store.dart';

/// Хранилище подменяется в main и в тестах.
final homeStoreProvider = Provider<HomeStore>((ref) {
  throw StateError('HomeStore должен быть передан в ProviderScope');
});

/// Единый источник состояния. Экраны читают срезы и вызывают методы здесь,
/// чтобы отметки, язык и зона недели сохранялись одним снимком.
final homeFlowProvider = NotifierProvider<HomeFlow, HomeState>(HomeFlow.new);

class HomeFlow extends Notifier<HomeState> {
  Future<void> _writes = Future<void>.value();

  @override
  HomeState build() => ref.read(homeStoreProvider).load();

  void syncDay([DateTime? now]) {
    final next = rolloverIfNeeded(state, now ?? DateTime.now());
    if (identical(next, state)) {
      return;
    }
    state = next;
    _persist();
  }

  void toggleRoutineItem(RoutineType type, String id) {
    final now = DateTime.now();
    final routine = _routine(type);
    state = _putRoutine(
      type,
      routine.copyWith(
        items: [
          for (final item in routine.items)
            if (item.id != id)
              item
            else
              item.copyWith(
                isDone: !item.isDone,
                completedOn: item.isDone ? null : now,
                clearCompletedOn: item.isDone,
              ),
        ],
      ),
    );
    _persist();
  }

  void addRoutineItem(RoutineType type, String title) {
    final text = title.trim();
    if (text.isEmpty) {
      return;
    }
    final routine = _routine(type);
    final item = RoutineItem(
      id: createId(),
      title: LocalizedText.both(text),
      isDone: false,
      order: routine.items.length,
    );
    state = _putRoutine(
      type,
      routine.copyWith(items: [...routine.items, item]),
    );
    _persist();
  }

  void deleteRoutineItem(RoutineType type, String id) {
    final routine = _routine(type);
    state = _putRoutine(
      type,
      routine.copyWith(
        items: _reindex([
          for (final item in routine.items)
            if (item.id != id) item,
        ], (item, order) => item.copyWith(order: order)),
      ),
    );
    _persist();
  }

  /// Меняет только формулировку пункта рутины.
  ///
  /// [routineType] — `morning` или `evening`. Пустая строка и чужой индекс
  /// ничего не записывают. Отметка, дата и место в списке остаются.
  /// Новый текст кладётся в оба языка: человек только что его задал.
  void updateRoutineItem(String routineType, int index, String newTitle) {
    final text = newTitle.trim();
    if (text.isEmpty) {
      return;
    }
    final type = switch (routineType) {
      'morning' => RoutineType.morning,
      'evening' => RoutineType.evening,
      _ => null,
    };
    if (type == null) {
      return;
    }
    final routine = _routine(type);
    if (index < 0 || index >= routine.items.length) {
      return;
    }
    final items = [...routine.items];
    items[index] = items[index].copyWith(title: LocalizedText.both(text));
    state = _putRoutine(type, routine.copyWith(items: items));
    _persist();
  }

  void reorderRoutine(RoutineType type, int oldIndex, int newIndex) {
    final routine = _routine(type);
    if (!_validMove(routine.items.length, oldIndex, newIndex)) {
      return;
    }
    state = _putRoutine(
      type,
      routine.copyWith(
        items: _move(
          routine.items,
          oldIndex,
          newIndex,
          (item, order) => item.copyWith(order: order),
        ),
      ),
    );
    _persist();
  }

  /// Полная подмена пунктов рутины. Нужна онбордингу: «пока без утра/вечера»
  /// очищает список, а включение обратно возвращает сохранённые пункты.
  void setRoutineItems(RoutineType type, List<RoutineItem> items) {
    final next = _reindex(
      items,
      (item, order) => item.copyWith(order: order),
    );
    final routine = _routine(type);
    if (_sameRoutineItems(routine.items, next)) {
      return;
    }
    state = _putRoutine(type, routine.copyWith(items: next));
    _persist();
  }

  void toggleTask(String zoneId, String taskId) {
    final now = DateTime.now();
    state = state.copyWith(
      zones: [
        for (final zone in state.zones)
          if (zone.id != zoneId)
            zone
          else
            zone.copyWith(
              tasks: [
                for (final task in zone.tasks)
                  if (task.id != taskId)
                    task
                  else
                    task.copyWith(
                      isDone: !task.isDone,
                      completedOn: task.isDone ? null : now,
                      clearCompletedOn: task.isDone,
                    ),
              ],
            ),
      ],
    );
    _persist();
  }

  void addTask(String zoneId, String title) {
    final text = title.trim();
    if (text.isEmpty) {
      return;
    }
    state = state.copyWith(
      zones: [
        for (final zone in state.zones)
          if (zone.id != zoneId)
            zone
          else
            zone.copyWith(
              tasks: [
                ...zone.tasks,
                Task(
                  id: createId(),
                  zoneId: zoneId,
                  title: LocalizedText.both(text),
                  isDone: false,
                  order: zone.tasks.length,
                ),
              ],
            ),
      ],
    );
    _persist();
  }

  /// Меняет только название задачи зоны. Отметка и порядок не двигаются.
  void updateZoneTask(String zoneId, int index, String newTitle) {
    final text = newTitle.trim();
    if (text.isEmpty) {
      return;
    }
    final zoneIndex = state.zones.indexWhere((zone) => zone.id == zoneId);
    if (zoneIndex < 0) {
      return;
    }
    final zone = state.zones[zoneIndex];
    if (index < 0 || index >= zone.tasks.length) {
      return;
    }
    final tasks = [...zone.tasks];
    tasks[index] = tasks[index].copyWith(title: LocalizedText.both(text));
    final zones = [...state.zones];
    zones[zoneIndex] = zone.copyWith(tasks: tasks);
    state = state.copyWith(zones: zones);
    _persist();
  }

  void deleteTask(String zoneId, String taskId) {
    state = state.copyWith(
      zones: [
        for (final zone in state.zones)
          if (zone.id != zoneId)
            zone
          else
            zone.copyWith(
              tasks: _reindex([
                for (final task in zone.tasks)
                  if (task.id != taskId) task,
              ], (task, order) => task.copyWith(order: order)),
            ),
      ],
    );
    _persist();
  }

  void reorderTasks(String zoneId, int oldIndex, int newIndex) {
    state = state.copyWith(
      zones: [
        for (final zone in state.zones)
          if (zone.id != zoneId)
            zone
          else if (!_validMove(zone.tasks.length, oldIndex, newIndex))
            zone
          else
            zone.copyWith(
              tasks: _move(
                zone.tasks,
                oldIndex,
                newIndex,
                (task, order) => task.copyWith(order: order),
              ),
            ),
      ],
    );
    _persist();
  }

  /// Новая зона в конце списка, без задач. Пустое имя не записывается.
  /// Возвращает id, чтобы диалог мог сразу сделать её зоной недели.
  String? addZone(String name) {
    final text = name.trim();
    if (text.isEmpty) {
      return null;
    }
    final zone = Zone(
      id: createId(),
      name: LocalizedText.both(text),
      tasks: const [],
      // Совсем пустой дом не остаётся без активной комнаты.
      isActive: state.zones.isEmpty,
    );
    state = state.copyWith(zones: [...state.zones, zone]);
    _persist();
    return zone.id;
  }

  /// Новое имя кладётся в оба языка. Задачи и отметка «сейчас» не двигаются.
  void renameZone(String zoneId, String newName) {
    final text = newName.trim();
    if (text.isEmpty) {
      return;
    }
    final index = state.zones.indexWhere((zone) => zone.id == zoneId);
    if (index < 0) {
      return;
    }
    final zones = [...state.zones];
    zones[index] = zones[index].copyWith(name: LocalizedText.both(text));
    state = state.copyWith(zones: zones);
    _persist();
  }

  /// Удаляет зону вместе с задачами. Последнюю комнату оставляет.
  /// Если ушла активная, следующей становится соседняя справа или первая оставшаяся.
  void deleteZone(String zoneId) {
    if (state.zones.length <= 1) {
      return;
    }
    final index = state.zones.indexWhere((zone) => zone.id == zoneId);
    if (index < 0) {
      return;
    }
    final wasActive = state.zones[index].isActive;
    final remaining = [
      for (final zone in state.zones)
        if (zone.id != zoneId) zone,
    ];
    if (!wasActive) {
      state = state.copyWith(zones: remaining);
      _persist();
      return;
    }
    final nextIndex = index >= remaining.length ? 0 : index;
    state = state.copyWith(
      zones: [
        for (var i = 0; i < remaining.length; i++)
          remaining[i].copyWith(isActive: i == nextIndex),
      ],
    );
    _persist();
  }

  /// Порядок круга автосмены — это порядок списка. Чужой набор id игнорируется.
  void reorderZones(List<String> newOrder) {
    if (newOrder.length != state.zones.length) {
      return;
    }
    final byId = {for (final zone in state.zones) zone.id: zone};
    if (newOrder.toSet().length != newOrder.length) {
      return;
    }
    if (newOrder.any((id) => !byId.containsKey(id))) {
      return;
    }
    final current = [for (final zone in state.zones) zone.id];
    if (_sameOrder(current, newOrder)) {
      return;
    }
    state = state.copyWith(zones: [for (final id in newOrder) byId[id]!]);
    _persist();
  }

  void setActiveZone(String zoneId, [DateTime? now]) {
    // Ручной выбор важнее круга: эта неделя больше не переключается сама.
    state = state.copyWith(
      zones: _zonesWithActive(zoneId),
      settings: _claimWeek(state.settings, now ?? DateTime.now()),
    );
    _persist();
  }

  void enableAutoZoneRotation(bool enabled, [DateTime? now]) {
    final moment = now ?? DateTime.now();
    // Включение не сдвигает зону сразу. Текущий выбор доживает до следующего понедельника.
    state = state.copyWith(
      settings: state.settings.copyWith(
        autoZoneRotation: enabled,
        zoneRotationWeek: enabled
            ? weekKey(moment)
            : state.settings.zoneRotationWeek,
      ),
    );
    _persist();
  }

  /// Следующая зона по кругу списка. Задачи и отметки не трогает.
  Zone? rotateToNextZone([DateTime? now]) {
    final next = _zoneAfterActive();
    if (next == null || next.id == state.activeZone?.id) {
      return null;
    }
    state = state.copyWith(
      zones: _zonesWithActive(next.id),
      settings: state.settings.copyWith(
        zoneRotationWeek: weekKey(now ?? DateTime.now()),
      ),
    );
    _persist();
    return next;
  }

  /// Один переход на новую неделю. Повтор в ту же неделю ничего не делает.
  /// Пустая отметка недели только запоминает текущую зону, без сдвига.
  Zone? checkAndRotateZoneIfNeeded([DateTime? now]) {
    final settings = state.settings;
    if (!settings.autoZoneRotation) {
      return null;
    }
    final moment = now ?? DateTime.now();
    final week = weekKey(moment);
    if (settings.zoneRotationWeek == week) {
      return null;
    }
    if (settings.zoneRotationWeek.isEmpty) {
      state = state.copyWith(
        settings: settings.copyWith(zoneRotationWeek: week),
      );
      _persist();
      return null;
    }
    final rotated = rotateToNextZone(moment);
    if (rotated == null && state.settings.zoneRotationWeek != week) {
      state = state.copyWith(
        settings: state.settings.copyWith(zoneRotationWeek: week),
      );
      _persist();
    }
    return rotated;
  }

  List<Zone> _zonesWithActive(String zoneId) {
    return [
      for (final zone in state.zones)
        zone.copyWith(isActive: zone.id == zoneId),
    ];
  }

  /// Следующая в списке. Круг замыкается: после последней снова первая.
  Zone? _zoneAfterActive() {
    final zones = state.zones;
    if (zones.length < 2) {
      return null;
    }
    final index = zones.indexWhere((zone) => zone.isActive);
    final current = index < 0 ? 0 : index;
    return zones[(current + 1) % zones.length];
  }

  AppSettings _claimWeek(AppSettings settings, DateTime now) {
    if (!settings.autoZoneRotation) {
      return settings;
    }
    return settings.copyWith(zoneRotationWeek: weekKey(now));
  }

  void setTheme(AppThemePref theme) {
    state = state.copyWith(settings: state.settings.copyWith(theme: theme));
    _persist();
  }

  void setLanguage(String languageCode) {
    final next = languageCode == 'en' ? 'en' : 'ru';
    state = state.copyWith(
      settings: state.settings.copyWith(languageCode: next),
    );
    _persist();
  }

  /// Время и флаги напоминаний живут в том же снимке, что тема и язык.
  /// Планирование уведомления делает отдельный слой, глядя на эти поля.
  void setMorningReminder({required bool enabled, int? hour, int? minute}) {
    final current = state.settings;
    _saveSettings(
      current.copyWith(
        morningReminder: enabled,
        morningHour: clockHour(hour ?? current.morningHour),
        morningMinute: clockMinute(minute ?? current.morningMinute),
      ),
    );
  }

  void setEveningReminder({required bool enabled, int? hour, int? minute}) {
    final current = state.settings;
    _saveSettings(
      current.copyWith(
        eveningReminder: enabled,
        eveningHour: clockHour(hour ?? current.eveningHour),
        eveningMinute: clockMinute(minute ?? current.eveningMinute),
      ),
    );
  }

  void setZoneReminder({required bool enabled, int? hour, int? minute}) {
    final current = state.settings;
    _saveSettings(
      current.copyWith(
        zoneReminder: enabled,
        zoneHour: clockHour(hour ?? current.zoneHour),
        zoneMinute: clockMinute(minute ?? current.zoneMinute),
      ),
    );
  }

  /// Своё напоминание в конец списка. Пустой текст и лимит сверх 12 не пишутся.
  String? addReminder({
    required String title,
    String body = '',
    int hour = 9,
    int minute = 0,
    List<int> weekdays = everyDay,
    bool enabled = true,
  }) {
    final text = title.trim();
    final days = cleanWeekdays(weekdays);
    if (text.isEmpty || days.isEmpty) {
      return null;
    }
    final current = state.settings.reminders;
    if (current.length >= HomeReminder.maxCount) {
      return null;
    }
    final alarm = nextCustomAlarmId(current);
    if (alarm > HomeReminder.lastCustomAlarm) {
      return null;
    }
    final reminder = HomeReminder(
      id: createId(),
      alarmId: alarm,
      isSystem: false,
      enabled: enabled,
      hour: clockHour(hour),
      minute: clockMinute(minute),
      weekdays: days,
      title: text,
      body: body.trim(),
    );
    _saveSettings(state.settings.copyWith(reminders: [...current, reminder]));
    return reminder.id;
  }

  /// Меняет поля существующего. Системный номер и признак «нельзя удалить» не отдаются наружу.
  void updateReminder(HomeReminder reminder) {
    final current = state.settings.reminders;
    final index = current.indexWhere((item) => item.id == reminder.id);
    if (index < 0) {
      return;
    }
    final previous = current[index];
    final days = cleanWeekdays(reminder.weekdays, fallback: previous.weekdays);
    if (days.isEmpty) {
      return;
    }
    final title = reminder.title.trim();
    if (!previous.isSystem && title.isEmpty) {
      return;
    }
    final next = previous.copyWith(
      enabled: reminder.enabled,
      hour: clockHour(reminder.hour),
      minute: clockMinute(reminder.minute),
      weekdays: days,
      title: previous.isSystem && reminder.defaultText ? '' : title,
      body: previous.isSystem && reminder.defaultText
          ? ''
          : reminder.body.trim(),
      defaultText: previous.isSystem && reminder.defaultText,
    );
    final reminders = [...current];
    reminders[index] = next;
    _saveSettings(state.settings.copyWith(reminders: reminders));
  }

  /// Пользовательское снимается вместе с будущими сигналами. Системное остаётся.
  void deleteReminder(String id) {
    final current = state.settings.reminders;
    final match = current.where((item) => item.id == id);
    if (match.isEmpty || match.first.isSystem) {
      return;
    }
    _saveSettings(
      state.settings.copyWith(
        reminders: [
          for (final item in current)
            if (item.id != id) item,
        ],
      ),
    );
  }

  void _saveSettings(AppSettings settings) {
    state = state.copyWith(settings: settings);
    _persist();
  }

  /// Снимает отметки и историю таймера. Списки зон и рутин остаются.
  void resetProgress() {
    state = state.copyWith(
      zones: [
        for (final zone in state.zones)
          zone.copyWith(
            tasks: [
              for (final task in zone.tasks)
                task.copyWith(isDone: false, clearCompletedOn: true),
            ],
          ),
      ],
      morning: state.morning.cleared(),
      evening: state.evening.cleared(),
      sessions: const [],
      routineDay: dayKey(DateTime.now()),
    );
    _persist();
  }

  void addSession(TimerSession session) {
    final next = [...state.sessions, session];
    final trimmed = next.length > 40 ? next.sublist(next.length - 40) : next;
    state = state.copyWith(sessions: trimmed);
    _persist();
  }

  Routine _routine(RoutineType type) {
    return type == RoutineType.morning ? state.morning : state.evening;
  }

  HomeState _putRoutine(RoutineType type, Routine routine) {
    return type == RoutineType.morning
        ? state.copyWith(morning: routine)
        : state.copyWith(evening: routine);
  }

  /// Подменяет дом снимком из облака.
  ///
  /// Если день уже сменился, рутины тихо начинаются заново, а метка становится
  /// «сейчас», чтобы сдвиг дня потом уехал в облако. Иначе остаётся облачное время:
  /// тот же снимок не должен выглядеть новее и уезжать обратно.
  void replaceFromCloud(HomeState incoming, {required int revisionMillis}) {
    final rolled = rolloverIfNeeded(incoming, DateTime.now());
    final keepCloudStamp = identical(rolled, incoming);
    state = rolled;
    final snapshot = state;
    final store = ref.read(homeStoreProvider);
    _writes = _writes.then(
      (_) => store.save(
        snapshot,
        revisionMillis: keepCloudStamp ? revisionMillis : null,
        rotateBackup: true,
      ),
    );
  }

  /// Полностью заменяет дом файлом бэкапа и переписывает Hive.
  ///
  /// Сначала кладём текущий дом в локальную копию. Смена дня — как при открытии.
  void importBackup(HomeState incoming) {
    final store = ref.read(homeStoreProvider);
    final next = rolloverIfNeeded(incoming, DateTime.now());
    state = next;
    _writes = _writes.then((_) async {
      await store.createBackup();
      await store.save(next, rotateBackup: false);
    });
  }

  /// Ручная копия текущего дома в слот 1.
  Future<bool> createLocalBackup() async {
    late bool ok;
    await (_writes = _writes.then((_) async {
      ok = await ref.read(homeStoreProvider).createBackup();
    }));
    return ok;
  }

  /// Подменяет дом локальной копией [index] (1 — самая свежая).
  Future<bool> restoreFromBackup(int index) async {
    final store = ref.read(homeStoreProvider);
    final backup = store.peekBackup(index);
    if (backup == null) {
      return false;
    }
    final next = rolloverIfNeeded(backup, DateTime.now());
    state = next;
    await (_writes = _writes.then((_) async {
      await store.createBackup();
      await store.save(next, rotateBackup: false);
    }));
    return true;
  }

  /// Очередь записи. Синхронизация читает метку времени после неё, а не раньше.
  Future<void> get writesSettled => _writes;

  void _persist() {
    final snapshot = state;
    final store = ref.read(homeStoreProvider);
    _writes = _writes.then((_) => store.save(snapshot));
  }
}

bool _sameOrder(List<String> left, List<String> right) {
  if (left.length != right.length) {
    return false;
  }
  for (var i = 0; i < left.length; i++) {
    if (left[i] != right[i]) {
      return false;
    }
  }
  return true;
}

bool _sameRoutineItems(List<RoutineItem> left, List<RoutineItem> right) {
  if (left.length != right.length) {
    return false;
  }
  for (var i = 0; i < left.length; i++) {
    if (left[i] != right[i]) {
      return false;
    }
  }
  return true;
}

bool _validMove(int length, int oldIndex, int newIndex) {
  return length > 1 &&
      oldIndex >= 0 &&
      oldIndex < length &&
      newIndex >= 0 &&
      newIndex < length &&
      oldIndex != newIndex;
}

List<T> _move<T>(
  List<T> items,
  int oldIndex,
  int newIndex,
  T Function(T item, int order) stamp,
) {
  // Индекс уже поправлен в onReorderItem: это место в списке после удаления.
  final next = [...items];
  final item = next.removeAt(oldIndex);
  next.insert(newIndex, item);
  return _reindex(next, stamp);
}

List<T> _reindex<T>(List<T> items, T Function(T item, int order) stamp) {
  return [for (var i = 0; i < items.length; i++) stamp(items[i], i)];
}

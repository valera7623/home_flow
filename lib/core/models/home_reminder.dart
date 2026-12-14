/// Одно локальное напоминание. Системные три нельзя удалить, только выключить.
class HomeReminder {
  const HomeReminder({
    required this.id,
    required this.alarmId,
    required this.isSystem,
    required this.enabled,
    required this.hour,
    required this.minute,
    required this.weekdays,
    this.title = '',
    this.body = '',
    this.defaultText = false,
  });

  static const morningId = 'morning';
  static const eveningId = 'evening';
  static const zoneId = 'zone';

  /// Вместе с тремя системными. Больше прототип не ставит.
  static const maxCount = 12;

  static const morningAlarm = 801;
  static const eveningAlarm = 802;
  static const zoneAlarm = 803;

  /// Пользовательские номера. Системные 801–803 сюда не попадают.
  static const firstCustomAlarm = 810;
  static const lastCustomAlarm = 824;

  final String id;
  final int alarmId;
  final bool isSystem;
  final bool enabled;
  final int hour;
  final int minute;

  /// Дни DateTime: понедельник 1 … воскресенье 7. Список отсортирован.
  final List<int> weekdays;

  /// Пустые, пока человек не переписал системную фразу.
  final String title;
  final String body;

  /// Текст берётся из языка приложения, а не из [title].
  final bool defaultText;

  bool get repeatsDaily => weekdays.length == 7;

  HomeReminder copyWith({
    int? alarmId,
    bool? isSystem,
    bool? enabled,
    int? hour,
    int? minute,
    List<int>? weekdays,
    String? title,
    String? body,
    bool? defaultText,
  }) {
    return HomeReminder(
      id: id,
      alarmId: alarmId ?? this.alarmId,
      isSystem: isSystem ?? this.isSystem,
      enabled: enabled ?? this.enabled,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      weekdays: weekdays ?? this.weekdays,
      title: title ?? this.title,
      body: body ?? this.body,
      defaultText: defaultText ?? this.defaultText,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'alarmId': alarmId,
    'isSystem': isSystem,
    'enabled': enabled,
    'hour': hour,
    'minute': minute,
    'weekdays': weekdays,
    'title': title,
    'body': body,
    'defaultText': defaultText,
  };

  @override
  bool operator ==(Object other) {
    return other is HomeReminder &&
        other.id == id &&
        other.alarmId == alarmId &&
        other.isSystem == isSystem &&
        other.enabled == enabled &&
        other.hour == hour &&
        other.minute == minute &&
        _sameDays(other.weekdays, weekdays) &&
        other.title == title &&
        other.body == body &&
        other.defaultText == defaultText;
  }

  @override
  int get hashCode => Object.hash(
    id,
    alarmId,
    isSystem,
    enabled,
    hour,
    minute,
    Object.hashAll(weekdays),
    title,
    body,
    defaultText,
  );
}

const List<int> everyDay = [1, 2, 3, 4, 5, 6, 7];
const List<int> weekdaysOnly = [1, 2, 3, 4, 5];
const List<int> weekendsOnly = [6, 7];

/// Каждый день, будни, выходные или свой набор.
enum WeekdayPattern { everyDay, weekdays, weekends, custom }

WeekdayPattern weekdayPattern(List<int> days) {
  if (_sameDays(days, everyDay)) {
    return WeekdayPattern.everyDay;
  }
  if (_sameDays(days, weekdaysOnly)) {
    return WeekdayPattern.weekdays;
  }
  if (_sameDays(days, weekendsOnly)) {
    return WeekdayPattern.weekends;
  }
  return WeekdayPattern.custom;
}

HomeReminder morningReminder({
  bool enabled = false,
  int hour = 8,
  int minute = 0,
}) {
  return HomeReminder(
    id: HomeReminder.morningId,
    alarmId: HomeReminder.morningAlarm,
    isSystem: true,
    enabled: enabled,
    hour: _hour(hour),
    minute: _minute(minute),
    weekdays: everyDay,
    defaultText: true,
  );
}

HomeReminder eveningReminder({
  bool enabled = false,
  int hour = 21,
  int minute = 0,
}) {
  return HomeReminder(
    id: HomeReminder.eveningId,
    alarmId: HomeReminder.eveningAlarm,
    isSystem: true,
    enabled: enabled,
    hour: _hour(hour),
    minute: _minute(minute),
    weekdays: everyDay,
    defaultText: true,
  );
}

HomeReminder zoneReminder({
  bool enabled = false,
  int hour = 9,
  int minute = 0,
}) {
  return HomeReminder(
    id: HomeReminder.zoneId,
    alarmId: HomeReminder.zoneAlarm,
    isSystem: true,
    enabled: enabled,
    hour: _hour(hour),
    minute: _minute(minute),
    weekdays: const [DateTime.monday],
    defaultText: true,
  );
}

/// Старый снимок без списка: три системных, выключенные, с прежним временем.
List<HomeReminder> legacyReminders({
  bool morningEnabled = false,
  int morningHour = 8,
  int morningMinute = 0,
  bool eveningEnabled = false,
  int eveningHour = 21,
  int eveningMinute = 0,
  bool zoneEnabled = false,
  int zoneHour = 9,
  int zoneMinute = 0,
}) {
  return [
    morningReminder(
      enabled: morningEnabled,
      hour: morningHour,
      minute: morningMinute,
    ),
    eveningReminder(
      enabled: eveningEnabled,
      hour: eveningHour,
      minute: eveningMinute,
    ),
    zoneReminder(enabled: zoneEnabled, hour: zoneHour, minute: zoneMinute),
  ];
}

/// Системные три всегда на месте и со своими номерами. Лишние сверх лимита отбрасываются.
List<HomeReminder> ensureSystem(List<HomeReminder> raw) {
  final morning = _system(raw, HomeReminder.morningId) ?? morningReminder();
  final evening = _system(raw, HomeReminder.eveningId) ?? eveningReminder();
  final zone = _system(raw, HomeReminder.zoneId) ?? zoneReminder();
  final used = <int>{
    HomeReminder.morningAlarm,
    HomeReminder.eveningAlarm,
    HomeReminder.zoneAlarm,
  };
  final custom = <HomeReminder>[];
  for (final item in raw) {
    if (_isSystemId(item.id)) {
      continue;
    }
    if (item.id.isEmpty) {
      continue;
    }
    var alarm = item.alarmId;
    if (alarm < HomeReminder.firstCustomAlarm ||
        alarm > HomeReminder.lastCustomAlarm ||
        used.contains(alarm)) {
      alarm = HomeReminder.firstCustomAlarm;
      while (used.contains(alarm) && alarm <= HomeReminder.lastCustomAlarm) {
        alarm++;
      }
    }
    if (alarm > HomeReminder.lastCustomAlarm) {
      continue;
    }
    used.add(alarm);
    custom.add(
      item.copyWith(
        alarmId: alarm,
        isSystem: false,
        hour: _hour(item.hour),
        minute: _minute(item.minute),
        weekdays: cleanWeekdays(item.weekdays, fallback: everyDay),
      ),
    );
    if (custom.length + 3 >= HomeReminder.maxCount) {
      break;
    }
  }
  return [
    morning.copyWith(
      alarmId: HomeReminder.morningAlarm,
      isSystem: true,
      hour: _hour(morning.hour),
      minute: _minute(morning.minute),
      weekdays: cleanWeekdays(morning.weekdays, fallback: everyDay),
    ),
    evening.copyWith(
      alarmId: HomeReminder.eveningAlarm,
      isSystem: true,
      hour: _hour(evening.hour),
      minute: _minute(evening.minute),
      weekdays: cleanWeekdays(evening.weekdays, fallback: everyDay),
    ),
    zone.copyWith(
      alarmId: HomeReminder.zoneAlarm,
      isSystem: true,
      hour: _hour(zone.hour),
      minute: _minute(zone.minute),
      weekdays: cleanWeekdays(zone.weekdays, fallback: const [DateTime.monday]),
    ),
    ...custom,
  ];
}

List<HomeReminder> remindersFromJson(Object? raw) {
  if (raw is! List) {
    return const [];
  }
  return [
    for (final item in raw)
      if (item is Map) _reminderFromJson(Map<String, dynamic>.from(item)),
  ];
}

int nextCustomAlarmId(List<HomeReminder> reminders) {
  final used = reminders.map((item) => item.alarmId).toSet();
  var alarm = HomeReminder.firstCustomAlarm;
  while (used.contains(alarm) && alarm <= HomeReminder.lastCustomAlarm) {
    alarm++;
  }
  return alarm;
}

/// Пустой набор остаётся пустым, если запасной список не передали.
List<int> cleanWeekdays(List<int> days, {List<int>? fallback}) {
  final next = <int>[];
  for (final day in days) {
    if (day >= DateTime.monday &&
        day <= DateTime.sunday &&
        !next.contains(day)) {
      next.add(day);
    }
  }
  next.sort();
  if (next.isEmpty) {
    return fallback == null ? <int>[] : List<int>.of(fallback);
  }
  return next;
}

HomeReminder _reminderFromJson(Map<String, dynamic> json) {
  return HomeReminder(
    id: json['id'] as String? ?? '',
    alarmId: _asInt(json['alarmId']),
    isSystem: json['isSystem'] == true || _isSystemId(json['id'] as String?),
    enabled: json['enabled'] == true,
    hour: _asInt(json['hour'], 8),
    minute: _asInt(json['minute']),
    weekdays: cleanWeekdays(_days(json['weekdays'])),
    title: json['title'] as String? ?? '',
    body: json['body'] as String? ?? '',
    defaultText: json['defaultText'] == true,
  );
}

List<int> _days(Object? raw) {
  if (raw is! List) {
    return const [];
  }
  return [
    for (final item in raw)
      if (item is int) item else if (item is num) item.toInt(),
  ];
}

HomeReminder? _system(List<HomeReminder> raw, String id) {
  for (final item in raw) {
    if (item.id == id) {
      return item;
    }
  }
  return null;
}

bool _isSystemId(String? id) {
  return id == HomeReminder.morningId ||
      id == HomeReminder.eveningId ||
      id == HomeReminder.zoneId;
}

bool _sameDays(List<int> left, List<int> right) {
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

int _hour(int value) {
  if (value < 0) {
    return 0;
  }
  if (value > 23) {
    return 23;
  }
  return value;
}

int _minute(int value) {
  if (value < 0) {
    return 0;
  }
  if (value > 59) {
    return 59;
  }
  return value;
}

int _asInt(Object? raw, [int fallback = 0]) {
  if (raw is int) {
    return raw;
  }
  if (raw is num) {
    return raw.toInt();
  }
  return fallback;
}

import 'home_reminder.dart';

/// Светлая, тёмная или как в системе. Отдельно от Flutter ThemeMode,
/// чтобы модели оставались чистым Dart.
enum AppThemePref { system, light, dark }

class AppSettings {
  AppSettings({
    this.theme = AppThemePref.system,
    this.languageCode = 'ru',
    List<HomeReminder>? reminders,
    bool morningReminder = false,
    int morningHour = 8,
    int morningMinute = 0,
    bool eveningReminder = false,
    int eveningHour = 21,
    int eveningMinute = 0,
    bool zoneReminder = false,
    int zoneHour = 9,
    int zoneMinute = 0,
    this.autoZoneRotation = true,
    this.zoneRotationWeek = '',
  }) : reminders = List<HomeReminder>.unmodifiable(
         ensureSystem(
           reminders ??
               legacyReminders(
                 morningEnabled: morningReminder,
                 morningHour: morningHour,
                 morningMinute: morningMinute,
                 eveningEnabled: eveningReminder,
                 eveningHour: eveningHour,
                 eveningMinute: eveningMinute,
                 zoneEnabled: zoneReminder,
                 zoneHour: zoneHour,
                 zoneMinute: zoneMinute,
               ),
         ),
       );

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    // Есть список — он источник правды. Нет списка — собираем три старых поля.
    final stored = json['reminders'];
    return AppSettings(
      theme: switch (json['theme']) {
        'light' => AppThemePref.light,
        'dark' => AppThemePref.dark,
        _ => AppThemePref.system,
      },
      languageCode: json['languageCode'] == 'en' ? 'en' : 'ru',
      reminders: stored is List ? remindersFromJson(stored) : null,
      morningReminder: json['morningReminder'] == true,
      morningHour: clockHour(_asInt(json['morningHour'], 8)),
      morningMinute: clockMinute(_asInt(json['morningMinute'], 0)),
      eveningReminder: json['eveningReminder'] == true,
      eveningHour: clockHour(_asInt(json['eveningHour'], 21)),
      eveningMinute: clockMinute(_asInt(json['eveningMinute'], 0)),
      zoneReminder: json['zoneReminder'] == true,
      zoneHour: clockHour(_asInt(json['zoneHour'], 9)),
      zoneMinute: clockMinute(_asInt(json['zoneMinute'], 0)),
      autoZoneRotation: json['autoZoneRotation'] != false,
      zoneRotationWeek: _week(json['zoneRotationWeek']),
    );
  }

  final AppThemePref theme;
  final String languageCode;
  final List<HomeReminder> reminders;

  /// Утро по умолчанию в 08:00, но выключено, пока человек сам не включит.
  bool get morningReminder => _system(HomeReminder.morningId).enabled;
  int get morningHour => _system(HomeReminder.morningId).hour;
  int get morningMinute => _system(HomeReminder.morningId).minute;

  /// Вечер по умолчанию в 21:00.
  bool get eveningReminder => _system(HomeReminder.eveningId).enabled;
  int get eveningHour => _system(HomeReminder.eveningId).hour;
  int get eveningMinute => _system(HomeReminder.eveningId).minute;

  /// Зона недели. Пока дни не меняли, это понедельник.
  bool get zoneReminder => _system(HomeReminder.zoneId).enabled;
  int get zoneHour => _system(HomeReminder.zoneId).hour;
  int get zoneMinute => _system(HomeReminder.zoneId).minute;

  /// Раз в неделю активная зона сдвигается по кругу. Ручной выбор держится до следующего понедельника.
  final bool autoZoneRotation;

  /// Понедельник недели, для которой активная зона уже выбрана. Пусто, пока приложение не открывали.
  final String zoneRotationWeek;

  HomeReminder _system(String id) {
    for (final reminder in reminders) {
      if (reminder.id == id) {
        return reminder;
      }
    }
    return _freshSystem(id);
  }

  AppSettings copyWith({
    AppThemePref? theme,
    String? languageCode,
    List<HomeReminder>? reminders,
    bool? morningReminder,
    int? morningHour,
    int? morningMinute,
    bool? eveningReminder,
    int? eveningHour,
    int? eveningMinute,
    bool? zoneReminder,
    int? zoneHour,
    int? zoneMinute,
    bool? autoZoneRotation,
    String? zoneRotationWeek,
  }) {
    var next = reminders ?? this.reminders;
    if (reminders == null) {
      next = _patch(
        next,
        HomeReminder.morningId,
        enabled: morningReminder,
        hour: morningHour,
        minute: morningMinute,
      );
      next = _patch(
        next,
        HomeReminder.eveningId,
        enabled: eveningReminder,
        hour: eveningHour,
        minute: eveningMinute,
      );
      next = _patch(
        next,
        HomeReminder.zoneId,
        enabled: zoneReminder,
        hour: zoneHour,
        minute: zoneMinute,
      );
    }
    return AppSettings(
      theme: theme ?? this.theme,
      languageCode: languageCode ?? this.languageCode,
      reminders: next,
      autoZoneRotation: autoZoneRotation ?? this.autoZoneRotation,
      zoneRotationWeek: zoneRotationWeek ?? this.zoneRotationWeek,
    );
  }

  Map<String, dynamic> toJson() => {
    'theme': switch (theme) {
      AppThemePref.light => 'light',
      AppThemePref.dark => 'dark',
      AppThemePref.system => 'system',
    },
    'languageCode': languageCode,
    // Старые ключи остаются, чтобы прежний снимок всё ещё читался.
    'morningReminder': morningReminder,
    'morningHour': morningHour,
    'morningMinute': morningMinute,
    'eveningReminder': eveningReminder,
    'eveningHour': eveningHour,
    'eveningMinute': eveningMinute,
    'zoneReminder': zoneReminder,
    'zoneHour': zoneHour,
    'zoneMinute': zoneMinute,
    'reminders': reminders.map((item) => item.toJson()).toList(),
    'autoZoneRotation': autoZoneRotation,
    'zoneRotationWeek': zoneRotationWeek,
  };

  @override
  bool operator ==(Object other) {
    return other is AppSettings &&
        other.theme == theme &&
        other.languageCode == languageCode &&
        _sameReminders(other.reminders, reminders) &&
        other.autoZoneRotation == autoZoneRotation &&
        other.zoneRotationWeek == zoneRotationWeek;
  }

  @override
  int get hashCode => Object.hash(
    theme,
    languageCode,
    Object.hashAll(reminders),
    autoZoneRotation,
    zoneRotationWeek,
  );
}

List<HomeReminder> _patch(
  List<HomeReminder> reminders,
  String id, {
  bool? enabled,
  int? hour,
  int? minute,
}) {
  if (enabled == null && hour == null && minute == null) {
    return reminders;
  }
  return [
    for (final reminder in reminders)
      if (reminder.id != id)
        reminder
      else
        reminder.copyWith(
          enabled: enabled,
          hour: hour == null ? null : clockHour(hour),
          minute: minute == null ? null : clockMinute(minute),
        ),
  ];
}

bool _sameReminders(List<HomeReminder> left, List<HomeReminder> right) {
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

String _week(Object? raw) {
  if (raw is! String || raw.length != 10) {
    return '';
  }
  return raw;
}

/// Фабрики системных напоминаний. Вызов снаружи класса, чтобы геттеры
/// `morningReminder` и остальные их не перекрывали.
HomeReminder _freshSystem(String id) {
  return switch (id) {
    HomeReminder.eveningId => eveningReminder(),
    HomeReminder.zoneId => zoneReminder(),
    _ => morningReminder(),
  };
}

int clockHour(int value) {
  if (value < 0) {
    return 0;
  }
  if (value > 23) {
    return 23;
  }
  return value;
}

int clockMinute(int value) {
  if (value < 0) {
    return 0;
  }
  if (value > 59) {
    return 59;
  }
  return value;
}

int _asInt(Object? raw, int fallback) {
  if (raw is int) {
    return raw;
  }
  if (raw is num) {
    return raw.toInt();
  }
  return fallback;
}

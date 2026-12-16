/// Срез состояния уведомлений для спокойной диагностики в настройках.
class ReminderStatus {
  const ReminderStatus({
    required this.ready,
    required this.notificationsAllowed,
    required this.exactAlarmsAllowed,
    required this.timezoneId,
  });

  static const unknown = ReminderStatus(
    ready: false,
    notificationsAllowed: false,
    exactAlarmsAllowed: false,
    timezoneId: '',
  );

  final bool ready;
  final bool notificationsAllowed;
  final bool exactAlarmsAllowed;
  final String timezoneId;
}

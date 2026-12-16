// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Тихий дом';

  @override
  String get today => 'Сегодня';

  @override
  String get zones => 'Зоны';

  @override
  String get settings => 'Настройки';

  @override
  String get goodMorning => 'Доброе утро';

  @override
  String get goodAfternoon => 'Добрый день';

  @override
  String get goodEvening => 'Добрый вечер';

  @override
  String get goodNight => 'Доброй ночи';

  @override
  String get homeLead => 'Один маленький шаг уже меняет день.';

  @override
  String get dayProgress => 'Прогресс дня';

  @override
  String stepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count маленьких шага',
      many: '$count маленьких шагов',
      few: '$count маленьких шага',
      one: '1 маленький шаг',
      zero: 'Пока ни одного шага',
    );
    return '$_temp0';
  }

  @override
  String get dayZero =>
      'День ещё тихий. Один пункт или короткий таймер — уже достаточно.';

  @override
  String get dayOne => 'Один шаг. Уже забота о доме.';

  @override
  String get dayFew => 'Несколько тихих шагов. Можно остановиться.';

  @override
  String get dayMany => 'День уже стал спокойнее.';

  @override
  String get dayFull => 'Этого достаточно. Можно спокойно остановиться.';

  @override
  String get morningRoutine => 'Утренняя рутина';

  @override
  String get eveningRoutine => 'Вечерняя рутина';

  @override
  String get morningLead =>
      'Короткий старт. Необязательно закрывать весь список.';

  @override
  String get eveningLead => 'Мягко закрыть день. Столько, сколько есть сил.';

  @override
  String get zoneOfWeek => 'Зона недели';

  @override
  String get openZone => 'Открыть зону';

  @override
  String get minutesButton => '15 минут';

  @override
  String get timerFocus => 'Короткий фокус. Можно остановиться раньше.';

  @override
  String get timer => 'Таймер';

  @override
  String minutesChip(int count) {
    return '$count мин';
  }

  @override
  String get start => 'Начать';

  @override
  String get pause => 'Пауза';

  @override
  String get resume => 'Продолжить';

  @override
  String get anotherRound => 'Ещё круг';

  @override
  String get stop => 'Остановить';

  @override
  String get stopTitle => 'Остановить таймер?';

  @override
  String get stopBody =>
      'Можно сохранить уже сделанное или просто выйти — без долга на потом.';

  @override
  String get markDone => 'Отметить выполненным';

  @override
  String get leaveQuietly => 'Просто выйти';

  @override
  String get enoughTitle => 'Этого достаточно';

  @override
  String get enoughBody => 'Время вышло. Можно выдохнуть.';

  @override
  String get timerIdleHint =>
      'Пять, десять или пятнадцать минут — выберите то, что по силам.';

  @override
  String get timerRunningHint => 'Можно остановиться в любой момент.';

  @override
  String get timerPausedHint => 'Пауза. Вернуться можно когда угодно.';

  @override
  String timerBanner(String time) {
    return 'Таймер · $time';
  }

  @override
  String get addStep => 'Добавить';

  @override
  String get newStepHint => 'Новый маленький шаг';

  @override
  String get delete => 'Удалить';

  @override
  String get edit => 'Изменить';

  @override
  String get editStepTitle => 'Изменить шаг';

  @override
  String get save => 'Сохранить';

  @override
  String get move => 'Переместить';

  @override
  String get emptyTitle => 'Здесь пока тихо';

  @override
  String get emptySteps =>
      'Добавьте только то, что сейчас по силам. Список может остаться коротким.';

  @override
  String get activeNow => 'Сейчас';

  @override
  String get makeActive => 'Сделать зоной недели';

  @override
  String get theme => 'Тема';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get themeSystem => 'Как в системе';

  @override
  String get language => 'Язык';

  @override
  String get russian => 'Русский';

  @override
  String get english => 'English';

  @override
  String get resetProgress => 'Сбросить прогресс';

  @override
  String get resetTitle => 'Начать с чистого листа';

  @override
  String get resetBody =>
      'Отметки снимутся, списки останутся. Ничего не потеряется из шагов, которые вы придумали.';

  @override
  String get resetConfirm => 'Сбросить отметки';

  @override
  String get cancel => 'Отмена';

  @override
  String get progressCleared => 'Лист обновлён';

  @override
  String doneOf(int done, int total) {
    return '$done из $total';
  }

  @override
  String get zoneStart => 'Один пункт — уже достаточно.';

  @override
  String get zoneKeep => 'Можно остановиться в любой момент.';

  @override
  String get zoneCalm => 'Зона уже спокойнее. Этого достаточно.';

  @override
  String get stepSaved => 'Шаг отмечен';

  @override
  String get zonesLead => 'В фокусе одна комната. Остальные могут подождать.';

  @override
  String get addZone => 'Добавить зону';

  @override
  String get zoneNameHint => 'Название зоны';

  @override
  String get renameZone => 'Переименовать зону';

  @override
  String get deleteZone => 'Удалить зону';

  @override
  String get deleteZoneTitle => 'Удалить эту зону?';

  @override
  String deleteZoneBody(String name) {
    return '«$name» уйдёт вместе с задачами. Остальные комнаты останутся.';
  }

  @override
  String get settingsLead => 'Всё можно поменять. Ничего не нужно успевать.';

  @override
  String get activeZone => 'Зона недели';

  @override
  String get autoZoneRotation => 'Автосмена зоны раз в неделю';

  @override
  String autoZoneNow(String zone) {
    return 'Сейчас: $zone';
  }

  @override
  String get nextZoneChange => 'Следующая смена: понедельник';

  @override
  String newZoneWeek(String zone) {
    return 'Новая зона недели: $zone';
  }

  @override
  String get appearance => 'Оформление';

  @override
  String get reminders => 'Напоминания';

  @override
  String get remindersLead =>
      'Тихие сигналы в выбранные дни. Можно выключить или добавить свои.';

  @override
  String get morningReminder => 'Утреннее напоминание';

  @override
  String get eveningReminder => 'Вечернее напоминание';

  @override
  String get zoneReminder => 'Напоминание о зоне недели';

  @override
  String get zoneReminderWhen => 'По понедельникам';

  @override
  String get everyDay => 'Каждый день';

  @override
  String get weekdays => 'По будням';

  @override
  String get weekends => 'По выходным';

  @override
  String get addReminder => 'Добавить напоминание';

  @override
  String get reminderTitleHint => 'О чём напомнить';

  @override
  String get reminderBodyHint => 'Короткая фраза, можно оставить пустой';

  @override
  String get reminderDays => 'Дни';

  @override
  String get reminderOn => 'Включено';

  @override
  String get reminderLimit => 'Двенадцати напоминаний достаточно.';

  @override
  String get deleteReminder => 'Удалить напоминание';

  @override
  String get dayMon => 'Пн';

  @override
  String get dayTue => 'Вт';

  @override
  String get dayWed => 'Ср';

  @override
  String get dayThu => 'Чт';

  @override
  String get dayFri => 'Пт';

  @override
  String get daySat => 'Сб';

  @override
  String get daySun => 'Вс';

  @override
  String get reminderPermission =>
      'Без разрешения системы напоминание останется выключенным.';

  @override
  String get stability => 'Уведомления и батарея';

  @override
  String get stabilityLead =>
      'На некоторых телефонах напоминания тише, если система экономит батарею. Это можно поправить спокойно.';

  @override
  String get allowExactAlarms => 'Разрешить точные уведомления';

  @override
  String get exactAlarmsGranted => 'Точные уведомления разрешены';

  @override
  String get exactAlarmsNotGranted =>
      'Точные уведомления пока недоступны. Напоминания всё равно можно поставить, иногда с небольшой задержкой.';

  @override
  String get openBatterySettings => 'Отключить оптимизацию батареи';

  @override
  String get batteryHint =>
      'На Xiaomi, Samsung и Huawei откройте настройки батареи для Home Flow и разрешите работу в фоне.';

  @override
  String get openAppSettings => 'Настройки приложения';

  @override
  String get systemSettingsFailed =>
      'Системный экран не открылся. Можно заглянуть в настройки приложения вручную.';

  @override
  String get showDiagnostics => 'Состояние уведомлений и виджета';

  @override
  String get hideDiagnostics => 'Скрыть состояние';

  @override
  String get diagnosticsLoading => 'Смотрим…';

  @override
  String get diagnosticsReady => 'Планировщик';

  @override
  String get diagnosticsNotifications => 'Разрешение на показ';

  @override
  String get diagnosticsExact => 'Точные будильники';

  @override
  String get diagnosticsTimezone => 'Часовой пояс';

  @override
  String get diagnosticsYes => 'да';

  @override
  String get diagnosticsNo => 'нет';

  @override
  String get diagnosticsUnknown => 'неизвестно';

  @override
  String get refreshTimezone => 'Обновить часовой пояс';

  @override
  String get timezoneRefreshed => 'Часовой пояс обновлён';

  @override
  String get deskWidget => 'Виджет';

  @override
  String get deskWidgetLead =>
      'На рабочем столе: зона недели, шаги дня и кнопка «15 минут».';

  @override
  String get addDeskWidget => 'Добавить виджет';

  @override
  String get deskWidgetHint =>
      'Зажмите пустое место на рабочем столе и выберите виджет Home Flow.';

  @override
  String get data => 'Данные';

  @override
  String get backupLead =>
      'Файл со всем домом. Его можно сохранить и открыть на этом или другом устройстве.';

  @override
  String get exportHome => 'Экспортировать дом';

  @override
  String get importHome => 'Импортировать дом';

  @override
  String get importTitle => 'Заменить текущий дом?';

  @override
  String get importBody => 'Текущие данные будут заменены. Продолжить?';

  @override
  String get importConfirm => 'Заменить';

  @override
  String get homeExported => 'Дом экспортирован';

  @override
  String get homeImported => 'Дом импортирован';

  @override
  String get backupRejected =>
      'Этот файл не похож на дом. Ничего не изменилось.';

  @override
  String get backupShareFailed =>
      'Не получилось передать файл. Дом на устройстве на месте.';

  @override
  String get localBackups => 'Резервные копии';

  @override
  String get localBackupsLead =>
      'Тихие копии на этом устройстве. Их можно вернуть, если что-то пойдёт не так.';

  @override
  String get localBackupsEmpty =>
      'Пока нет копий. Они появятся после изменений или по кнопке ниже.';

  @override
  String get createLocalBackup => 'Создать бэкап сейчас';

  @override
  String get localBackupCreated => 'Копия сохранена';

  @override
  String get localBackupCreateFailed =>
      'Не получилось сохранить копию. Дом на месте.';

  @override
  String localBackupSlot(int index) {
    return 'Копия $index';
  }

  @override
  String get localBackupUnknownTime => 'Время не записано';

  @override
  String get restoreLocalBackup => 'Восстановить';

  @override
  String get restoreLocalTitle => 'Вернуть эту копию?';

  @override
  String get restoreLocalBody =>
      'Текущий дом сначала сохранится в новую копию, затем будет заменён.';

  @override
  String get restoreLocalConfirm => 'Восстановить';

  @override
  String get localBackupRestored => 'Дом восстановлен из копии';

  @override
  String get localBackupRestoreFailed =>
      'Эту копию прочитать не удалось. Дом не меняли.';

  @override
  String get recoveredFromBackup =>
      'Основной снимок был повреждён. Дом подняли из резервной копии.';

  @override
  String get recoveredWithSeed =>
      'Снимок прочитать не удалось. Открыт тихий демо-дом. Свой дом можно вернуть из файла.';

  @override
  String get weeklyZoneHint => 'На этой неделе внимание здесь.';

  @override
  String get zoneMissing => 'Эта зона не найдена.';

  @override
  String get onboardingSkip => 'Пропустить';

  @override
  String get onboardingNext => 'Дальше';

  @override
  String get onboardingBack => 'Назад';

  @override
  String get onboardingStart => 'Начать';

  @override
  String get onboardingWelcomeTitle => 'Тихий дом';

  @override
  String get onboardingWelcomeBody =>
      'Одна зона в неделю. 15 минут — и достаточно.';

  @override
  String get onboardingZonesTitle => 'Ваши зоны';

  @override
  String get onboardingZonesBody =>
      'Можно оставить демо-комнаты или настроить дом под себя. Одна зона всегда останется.';

  @override
  String get onboardingZonesActiveHint =>
      'Какая комната будет первой зоной недели?';

  @override
  String get onboardingRoutinesTitle => 'Рутины';

  @override
  String get onboardingRoutinesBody =>
      'Короткие списки на утро и вечер. Можно оставить, отключить одну или пройти дальше.';

  @override
  String get onboardingRoutineKeep => 'Оставить';

  @override
  String get onboardingRoutineOff => 'Пока без неё';

  @override
  String get onboardingRemindersTitle => 'Напоминания';

  @override
  String get onboardingRemindersBody =>
      'Мягкий сигнал утром или вечером. Можно пропустить — всегда включите позже в настройках.';

  @override
  String get onboardingReminderTime => 'Время';

  @override
  String get onboardingDoneTitle => 'Дом готов';

  @override
  String get onboardingDoneBody =>
      'Сегодня уже можно сделать один маленький шаг — или просто посмотреть.';

  @override
  String get onboardingGoToday => 'Перейти к сегодня';

  @override
  String onboardingStepOf(int current, int total) {
    return 'Шаг $current из $total';
  }

  @override
  String get sync => 'Синхронизация';

  @override
  String get syncLead =>
      'Можно ничего не подключать. Дом и так живёт на этом устройстве.';

  @override
  String get syncOff =>
      'Облако в этой сборке не подключено. Всё хранится на устройстве.';

  @override
  String get syncSignedOut => 'Не подключено. Войти можно, когда будет удобно.';

  @override
  String get syncAnonymous =>
      'Подключено анонимно. Google сохранит дом, если сменится телефон.';

  @override
  String syncLinked(String name) {
    return 'Подключено как $name';
  }

  @override
  String get syncLinkedGoogle => 'Подключено через Google.';

  @override
  String get syncSignIn => 'Войти';

  @override
  String get syncGoogle => 'Через Google';

  @override
  String get syncLinkGoogle => 'Привязать Google';

  @override
  String get syncSignOut => 'Выйти';

  @override
  String get syncChooseTitle => 'В облаке уже есть дом';

  @override
  String get syncChooseBody =>
      'Можно оставить дом с этого устройства или взять тот, что в облаке.';

  @override
  String get syncKeepLocal => 'Оставить этот';

  @override
  String get syncTakeCloud => 'Взять из облака';

  @override
  String get syncPendingChoice =>
      'В облаке другая версия. Выбрать можно и позже, дом на устройстве на месте.';

  @override
  String get syncOffline => 'Сети нет. Дом остаётся на устройстве.';

  @override
  String get syncFailed =>
      'Не получилось связаться с облаком. Дом на устройстве в порядке.';

  @override
  String get syncNotReady => 'Синхронизация в этой сборке ещё не настроена.';

  @override
  String moreItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ещё $count пункта',
      many: 'Ещё $count пунктов',
      few: 'Ещё $count пункта',
      one: 'Ещё 1 пункт',
    );
    return '$_temp0';
  }

  @override
  String get dataPolicy => 'Политика данных';

  @override
  String dataPolicyUpdated(String date) {
    return 'Актуально на $date';
  }

  @override
  String get dataPolicyContact => 'Контакт';

  @override
  String get dataPolicyOpenUrl => 'Открыть в браузере';

  @override
  String get dataPolicyOpenFailed =>
      'Ссылку открыть не удалось. Политика есть и на экране ниже.';

  @override
  String get dataPolicyLead => 'Полный текст откроется в браузере.';

  @override
  String get dataPolicyWrite => 'Написать';

  @override
  String get dataPolicyMailSubject => 'Данные «Тихий дом»';

  @override
  String get dataPolicyWhoTitle => 'Кто обрабатывает данные';

  @override
  String get dataPolicyWhoBody =>
      'Дом ведётся на телефоне. Отдельного сервера разработчика, куда приложение само отправляет списки, нет — пока вы сами не включите необязательную синхронизацию. Пакет com.homeflow.home_flow. По вопросам напишите на valera7623@gmail.com.';

  @override
  String get dataPolicyWhatTitle => 'Какие данные обрабатываются';

  @override
  String get dataPolicyWhatBody =>
      'На телефоне хранятся зоны, задачи, рутины, сессии таймера, тема, язык, напоминания, прогресс дня и локальные копии. Виджет читает короткий снимок на этом устройстве. Напоминания локальные. Облако (Firebase) включается только вами и только если оно подключено в сборке. Рекламы и рекламного идентификатора нет.';

  @override
  String get dataPolicyPermissionsTitle => 'Зачем нужны разрешения';

  @override
  String get dataPolicyPermissionsBody =>
      'Уведомления — для локальных напоминаний после вашего согласия. После перезагрузки расписание восстанавливается. Точный будильник — если система разрешила. Интернет — чтобы открыть политику в браузере и, при включённой синхронизации, связаться с Firebase.';

  @override
  String get dataPolicyShareTitle => 'Передача третьим лицам';

  @override
  String get dataPolicyShareBody =>
      'Рекламных сервисов нет. Данные уходят с телефона только если вы сами экспортируете файл, отправите его через «Поделиться», включите облако или если сработает резервная копия системы. Системное резервное копирование Android для приложения выключено.';

  @override
  String get dataPolicyRetentionTitle => 'Срок хранения и удаление';

  @override
  String get dataPolicyRetentionBody =>
      'Списки и отметки можно менять и сбрасывать в приложении. Удаление приложения стирает его данные с устройства.';

  @override
  String get dataPolicyLimitTitle => 'Ограничение';

  @override
  String get dataPolicyLimitBody =>
      '«Тихий дом» — спокойный помощник для маленьких шагов. Это не список долгов и не требование закрывать все пункты за день.';
}

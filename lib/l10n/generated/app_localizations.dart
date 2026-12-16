// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ru'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ru, this message translates to:
  /// **'Тихий дом'**
  String get appTitle;

  /// No description provided for @today.
  ///
  /// In ru, this message translates to:
  /// **'Сегодня'**
  String get today;

  /// No description provided for @zones.
  ///
  /// In ru, this message translates to:
  /// **'Зоны'**
  String get zones;

  /// No description provided for @settings.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get settings;

  /// No description provided for @goodMorning.
  ///
  /// In ru, this message translates to:
  /// **'Доброе утро'**
  String get goodMorning;

  /// No description provided for @goodAfternoon.
  ///
  /// In ru, this message translates to:
  /// **'Добрый день'**
  String get goodAfternoon;

  /// No description provided for @goodEvening.
  ///
  /// In ru, this message translates to:
  /// **'Добрый вечер'**
  String get goodEvening;

  /// No description provided for @goodNight.
  ///
  /// In ru, this message translates to:
  /// **'Доброй ночи'**
  String get goodNight;

  /// No description provided for @homeLead.
  ///
  /// In ru, this message translates to:
  /// **'Один маленький шаг уже меняет день.'**
  String get homeLead;

  /// No description provided for @dayProgress.
  ///
  /// In ru, this message translates to:
  /// **'Прогресс дня'**
  String get dayProgress;

  /// No description provided for @stepsCount.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, =0{Пока ни одного шага} =1{1 маленький шаг} few{{count} маленьких шага} many{{count} маленьких шагов} other{{count} маленьких шага}}'**
  String stepsCount(int count);

  /// No description provided for @dayZero.
  ///
  /// In ru, this message translates to:
  /// **'День ещё тихий. Один пункт или короткий таймер — уже достаточно.'**
  String get dayZero;

  /// No description provided for @dayOne.
  ///
  /// In ru, this message translates to:
  /// **'Один шаг. Уже забота о доме.'**
  String get dayOne;

  /// No description provided for @dayFew.
  ///
  /// In ru, this message translates to:
  /// **'Несколько тихих шагов. Можно остановиться.'**
  String get dayFew;

  /// No description provided for @dayMany.
  ///
  /// In ru, this message translates to:
  /// **'День уже стал спокойнее.'**
  String get dayMany;

  /// No description provided for @dayFull.
  ///
  /// In ru, this message translates to:
  /// **'Этого достаточно. Можно спокойно остановиться.'**
  String get dayFull;

  /// No description provided for @morningRoutine.
  ///
  /// In ru, this message translates to:
  /// **'Утренняя рутина'**
  String get morningRoutine;

  /// No description provided for @eveningRoutine.
  ///
  /// In ru, this message translates to:
  /// **'Вечерняя рутина'**
  String get eveningRoutine;

  /// No description provided for @morningLead.
  ///
  /// In ru, this message translates to:
  /// **'Короткий старт. Необязательно закрывать весь список.'**
  String get morningLead;

  /// No description provided for @eveningLead.
  ///
  /// In ru, this message translates to:
  /// **'Мягко закрыть день. Столько, сколько есть сил.'**
  String get eveningLead;

  /// No description provided for @zoneOfWeek.
  ///
  /// In ru, this message translates to:
  /// **'Зона недели'**
  String get zoneOfWeek;

  /// No description provided for @openZone.
  ///
  /// In ru, this message translates to:
  /// **'Открыть зону'**
  String get openZone;

  /// No description provided for @minutesButton.
  ///
  /// In ru, this message translates to:
  /// **'15 минут'**
  String get minutesButton;

  /// No description provided for @timerFocus.
  ///
  /// In ru, this message translates to:
  /// **'Короткий фокус. Можно остановиться раньше.'**
  String get timerFocus;

  /// No description provided for @timer.
  ///
  /// In ru, this message translates to:
  /// **'Таймер'**
  String get timer;

  /// No description provided for @minutesChip.
  ///
  /// In ru, this message translates to:
  /// **'{count} мин'**
  String minutesChip(int count);

  /// No description provided for @start.
  ///
  /// In ru, this message translates to:
  /// **'Начать'**
  String get start;

  /// No description provided for @pause.
  ///
  /// In ru, this message translates to:
  /// **'Пауза'**
  String get pause;

  /// No description provided for @resume.
  ///
  /// In ru, this message translates to:
  /// **'Продолжить'**
  String get resume;

  /// No description provided for @anotherRound.
  ///
  /// In ru, this message translates to:
  /// **'Ещё круг'**
  String get anotherRound;

  /// No description provided for @stop.
  ///
  /// In ru, this message translates to:
  /// **'Остановить'**
  String get stop;

  /// No description provided for @stopTitle.
  ///
  /// In ru, this message translates to:
  /// **'Остановить таймер?'**
  String get stopTitle;

  /// No description provided for @stopBody.
  ///
  /// In ru, this message translates to:
  /// **'Можно сохранить уже сделанное или просто выйти — без долга на потом.'**
  String get stopBody;

  /// No description provided for @markDone.
  ///
  /// In ru, this message translates to:
  /// **'Отметить выполненным'**
  String get markDone;

  /// No description provided for @leaveQuietly.
  ///
  /// In ru, this message translates to:
  /// **'Просто выйти'**
  String get leaveQuietly;

  /// No description provided for @enoughTitle.
  ///
  /// In ru, this message translates to:
  /// **'Этого достаточно'**
  String get enoughTitle;

  /// No description provided for @enoughBody.
  ///
  /// In ru, this message translates to:
  /// **'Время вышло. Можно выдохнуть.'**
  String get enoughBody;

  /// No description provided for @timerIdleHint.
  ///
  /// In ru, this message translates to:
  /// **'Пять, десять или пятнадцать минут — выберите то, что по силам.'**
  String get timerIdleHint;

  /// No description provided for @timerRunningHint.
  ///
  /// In ru, this message translates to:
  /// **'Можно остановиться в любой момент.'**
  String get timerRunningHint;

  /// No description provided for @timerPausedHint.
  ///
  /// In ru, this message translates to:
  /// **'Пауза. Вернуться можно когда угодно.'**
  String get timerPausedHint;

  /// No description provided for @timerBanner.
  ///
  /// In ru, this message translates to:
  /// **'Таймер · {time}'**
  String timerBanner(String time);

  /// No description provided for @addStep.
  ///
  /// In ru, this message translates to:
  /// **'Добавить'**
  String get addStep;

  /// No description provided for @newStepHint.
  ///
  /// In ru, this message translates to:
  /// **'Новый маленький шаг'**
  String get newStepHint;

  /// No description provided for @delete.
  ///
  /// In ru, this message translates to:
  /// **'Удалить'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In ru, this message translates to:
  /// **'Изменить'**
  String get edit;

  /// No description provided for @editStepTitle.
  ///
  /// In ru, this message translates to:
  /// **'Изменить шаг'**
  String get editStepTitle;

  /// No description provided for @save.
  ///
  /// In ru, this message translates to:
  /// **'Сохранить'**
  String get save;

  /// No description provided for @move.
  ///
  /// In ru, this message translates to:
  /// **'Переместить'**
  String get move;

  /// No description provided for @emptyTitle.
  ///
  /// In ru, this message translates to:
  /// **'Здесь пока тихо'**
  String get emptyTitle;

  /// No description provided for @emptySteps.
  ///
  /// In ru, this message translates to:
  /// **'Добавьте только то, что сейчас по силам. Список может остаться коротким.'**
  String get emptySteps;

  /// No description provided for @activeNow.
  ///
  /// In ru, this message translates to:
  /// **'Сейчас'**
  String get activeNow;

  /// No description provided for @makeActive.
  ///
  /// In ru, this message translates to:
  /// **'Сделать зоной недели'**
  String get makeActive;

  /// No description provided for @theme.
  ///
  /// In ru, this message translates to:
  /// **'Тема'**
  String get theme;

  /// No description provided for @themeLight.
  ///
  /// In ru, this message translates to:
  /// **'Светлая'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ru, this message translates to:
  /// **'Тёмная'**
  String get themeDark;

  /// No description provided for @themeSystem.
  ///
  /// In ru, this message translates to:
  /// **'Как в системе'**
  String get themeSystem;

  /// No description provided for @language.
  ///
  /// In ru, this message translates to:
  /// **'Язык'**
  String get language;

  /// No description provided for @russian.
  ///
  /// In ru, this message translates to:
  /// **'Русский'**
  String get russian;

  /// No description provided for @english.
  ///
  /// In ru, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @resetProgress.
  ///
  /// In ru, this message translates to:
  /// **'Сбросить прогресс'**
  String get resetProgress;

  /// No description provided for @resetTitle.
  ///
  /// In ru, this message translates to:
  /// **'Начать с чистого листа'**
  String get resetTitle;

  /// No description provided for @resetBody.
  ///
  /// In ru, this message translates to:
  /// **'Отметки снимутся, списки останутся. Ничего не потеряется из шагов, которые вы придумали.'**
  String get resetBody;

  /// No description provided for @resetConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Сбросить отметки'**
  String get resetConfirm;

  /// No description provided for @cancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get cancel;

  /// No description provided for @progressCleared.
  ///
  /// In ru, this message translates to:
  /// **'Лист обновлён'**
  String get progressCleared;

  /// No description provided for @doneOf.
  ///
  /// In ru, this message translates to:
  /// **'{done} из {total}'**
  String doneOf(int done, int total);

  /// No description provided for @zoneStart.
  ///
  /// In ru, this message translates to:
  /// **'Один пункт — уже достаточно.'**
  String get zoneStart;

  /// No description provided for @zoneKeep.
  ///
  /// In ru, this message translates to:
  /// **'Можно остановиться в любой момент.'**
  String get zoneKeep;

  /// No description provided for @zoneCalm.
  ///
  /// In ru, this message translates to:
  /// **'Зона уже спокойнее. Этого достаточно.'**
  String get zoneCalm;

  /// No description provided for @stepSaved.
  ///
  /// In ru, this message translates to:
  /// **'Шаг отмечен'**
  String get stepSaved;

  /// No description provided for @zonesLead.
  ///
  /// In ru, this message translates to:
  /// **'В фокусе одна комната. Остальные могут подождать.'**
  String get zonesLead;

  /// No description provided for @addZone.
  ///
  /// In ru, this message translates to:
  /// **'Добавить зону'**
  String get addZone;

  /// No description provided for @zoneNameHint.
  ///
  /// In ru, this message translates to:
  /// **'Название зоны'**
  String get zoneNameHint;

  /// No description provided for @renameZone.
  ///
  /// In ru, this message translates to:
  /// **'Переименовать зону'**
  String get renameZone;

  /// No description provided for @deleteZone.
  ///
  /// In ru, this message translates to:
  /// **'Удалить зону'**
  String get deleteZone;

  /// No description provided for @deleteZoneTitle.
  ///
  /// In ru, this message translates to:
  /// **'Удалить эту зону?'**
  String get deleteZoneTitle;

  /// No description provided for @deleteZoneBody.
  ///
  /// In ru, this message translates to:
  /// **'«{name}» уйдёт вместе с задачами. Остальные комнаты останутся.'**
  String deleteZoneBody(String name);

  /// No description provided for @settingsLead.
  ///
  /// In ru, this message translates to:
  /// **'Всё можно поменять. Ничего не нужно успевать.'**
  String get settingsLead;

  /// No description provided for @activeZone.
  ///
  /// In ru, this message translates to:
  /// **'Зона недели'**
  String get activeZone;

  /// No description provided for @autoZoneRotation.
  ///
  /// In ru, this message translates to:
  /// **'Автосмена зоны раз в неделю'**
  String get autoZoneRotation;

  /// No description provided for @autoZoneNow.
  ///
  /// In ru, this message translates to:
  /// **'Сейчас: {zone}'**
  String autoZoneNow(String zone);

  /// No description provided for @nextZoneChange.
  ///
  /// In ru, this message translates to:
  /// **'Следующая смена: понедельник'**
  String get nextZoneChange;

  /// No description provided for @newZoneWeek.
  ///
  /// In ru, this message translates to:
  /// **'Новая зона недели: {zone}'**
  String newZoneWeek(String zone);

  /// No description provided for @appearance.
  ///
  /// In ru, this message translates to:
  /// **'Оформление'**
  String get appearance;

  /// No description provided for @reminders.
  ///
  /// In ru, this message translates to:
  /// **'Напоминания'**
  String get reminders;

  /// No description provided for @remindersLead.
  ///
  /// In ru, this message translates to:
  /// **'Тихие сигналы в выбранные дни. Можно выключить или добавить свои.'**
  String get remindersLead;

  /// No description provided for @morningReminder.
  ///
  /// In ru, this message translates to:
  /// **'Утреннее напоминание'**
  String get morningReminder;

  /// No description provided for @eveningReminder.
  ///
  /// In ru, this message translates to:
  /// **'Вечернее напоминание'**
  String get eveningReminder;

  /// No description provided for @zoneReminder.
  ///
  /// In ru, this message translates to:
  /// **'Напоминание о зоне недели'**
  String get zoneReminder;

  /// No description provided for @zoneReminderWhen.
  ///
  /// In ru, this message translates to:
  /// **'По понедельникам'**
  String get zoneReminderWhen;

  /// No description provided for @everyDay.
  ///
  /// In ru, this message translates to:
  /// **'Каждый день'**
  String get everyDay;

  /// No description provided for @weekdays.
  ///
  /// In ru, this message translates to:
  /// **'По будням'**
  String get weekdays;

  /// No description provided for @weekends.
  ///
  /// In ru, this message translates to:
  /// **'По выходным'**
  String get weekends;

  /// No description provided for @addReminder.
  ///
  /// In ru, this message translates to:
  /// **'Добавить напоминание'**
  String get addReminder;

  /// No description provided for @reminderTitleHint.
  ///
  /// In ru, this message translates to:
  /// **'О чём напомнить'**
  String get reminderTitleHint;

  /// No description provided for @reminderBodyHint.
  ///
  /// In ru, this message translates to:
  /// **'Короткая фраза, можно оставить пустой'**
  String get reminderBodyHint;

  /// No description provided for @reminderDays.
  ///
  /// In ru, this message translates to:
  /// **'Дни'**
  String get reminderDays;

  /// No description provided for @reminderOn.
  ///
  /// In ru, this message translates to:
  /// **'Включено'**
  String get reminderOn;

  /// No description provided for @reminderLimit.
  ///
  /// In ru, this message translates to:
  /// **'Двенадцати напоминаний достаточно.'**
  String get reminderLimit;

  /// No description provided for @deleteReminder.
  ///
  /// In ru, this message translates to:
  /// **'Удалить напоминание'**
  String get deleteReminder;

  /// No description provided for @dayMon.
  ///
  /// In ru, this message translates to:
  /// **'Пн'**
  String get dayMon;

  /// No description provided for @dayTue.
  ///
  /// In ru, this message translates to:
  /// **'Вт'**
  String get dayTue;

  /// No description provided for @dayWed.
  ///
  /// In ru, this message translates to:
  /// **'Ср'**
  String get dayWed;

  /// No description provided for @dayThu.
  ///
  /// In ru, this message translates to:
  /// **'Чт'**
  String get dayThu;

  /// No description provided for @dayFri.
  ///
  /// In ru, this message translates to:
  /// **'Пт'**
  String get dayFri;

  /// No description provided for @daySat.
  ///
  /// In ru, this message translates to:
  /// **'Сб'**
  String get daySat;

  /// No description provided for @daySun.
  ///
  /// In ru, this message translates to:
  /// **'Вс'**
  String get daySun;

  /// No description provided for @reminderPermission.
  ///
  /// In ru, this message translates to:
  /// **'Без разрешения системы напоминание останется выключенным.'**
  String get reminderPermission;

  /// No description provided for @stability.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления и батарея'**
  String get stability;

  /// No description provided for @stabilityLead.
  ///
  /// In ru, this message translates to:
  /// **'На некоторых телефонах напоминания тише, если система экономит батарею. Это можно поправить спокойно.'**
  String get stabilityLead;

  /// No description provided for @allowExactAlarms.
  ///
  /// In ru, this message translates to:
  /// **'Разрешить точные уведомления'**
  String get allowExactAlarms;

  /// No description provided for @exactAlarmsGranted.
  ///
  /// In ru, this message translates to:
  /// **'Точные уведомления разрешены'**
  String get exactAlarmsGranted;

  /// No description provided for @exactAlarmsNotGranted.
  ///
  /// In ru, this message translates to:
  /// **'Точные уведомления пока недоступны. Напоминания всё равно можно поставить, иногда с небольшой задержкой.'**
  String get exactAlarmsNotGranted;

  /// No description provided for @openBatterySettings.
  ///
  /// In ru, this message translates to:
  /// **'Отключить оптимизацию батареи'**
  String get openBatterySettings;

  /// No description provided for @batteryHint.
  ///
  /// In ru, this message translates to:
  /// **'На Xiaomi, Samsung и Huawei откройте настройки батареи для Home Flow и разрешите работу в фоне.'**
  String get batteryHint;

  /// No description provided for @openAppSettings.
  ///
  /// In ru, this message translates to:
  /// **'Настройки приложения'**
  String get openAppSettings;

  /// No description provided for @systemSettingsFailed.
  ///
  /// In ru, this message translates to:
  /// **'Системный экран не открылся. Можно заглянуть в настройки приложения вручную.'**
  String get systemSettingsFailed;

  /// No description provided for @showDiagnostics.
  ///
  /// In ru, this message translates to:
  /// **'Состояние уведомлений и виджета'**
  String get showDiagnostics;

  /// No description provided for @hideDiagnostics.
  ///
  /// In ru, this message translates to:
  /// **'Скрыть состояние'**
  String get hideDiagnostics;

  /// No description provided for @diagnosticsLoading.
  ///
  /// In ru, this message translates to:
  /// **'Смотрим…'**
  String get diagnosticsLoading;

  /// No description provided for @diagnosticsReady.
  ///
  /// In ru, this message translates to:
  /// **'Планировщик'**
  String get diagnosticsReady;

  /// No description provided for @diagnosticsNotifications.
  ///
  /// In ru, this message translates to:
  /// **'Разрешение на показ'**
  String get diagnosticsNotifications;

  /// No description provided for @diagnosticsExact.
  ///
  /// In ru, this message translates to:
  /// **'Точные будильники'**
  String get diagnosticsExact;

  /// No description provided for @diagnosticsTimezone.
  ///
  /// In ru, this message translates to:
  /// **'Часовой пояс'**
  String get diagnosticsTimezone;

  /// No description provided for @diagnosticsYes.
  ///
  /// In ru, this message translates to:
  /// **'да'**
  String get diagnosticsYes;

  /// No description provided for @diagnosticsNo.
  ///
  /// In ru, this message translates to:
  /// **'нет'**
  String get diagnosticsNo;

  /// No description provided for @diagnosticsUnknown.
  ///
  /// In ru, this message translates to:
  /// **'неизвестно'**
  String get diagnosticsUnknown;

  /// No description provided for @refreshTimezone.
  ///
  /// In ru, this message translates to:
  /// **'Обновить часовой пояс'**
  String get refreshTimezone;

  /// No description provided for @timezoneRefreshed.
  ///
  /// In ru, this message translates to:
  /// **'Часовой пояс обновлён'**
  String get timezoneRefreshed;

  /// No description provided for @deskWidget.
  ///
  /// In ru, this message translates to:
  /// **'Виджет'**
  String get deskWidget;

  /// No description provided for @deskWidgetLead.
  ///
  /// In ru, this message translates to:
  /// **'На рабочем столе: зона недели, шаги дня и кнопка «15 минут».'**
  String get deskWidgetLead;

  /// No description provided for @addDeskWidget.
  ///
  /// In ru, this message translates to:
  /// **'Добавить виджет'**
  String get addDeskWidget;

  /// No description provided for @deskWidgetHint.
  ///
  /// In ru, this message translates to:
  /// **'Зажмите пустое место на рабочем столе и выберите виджет Home Flow.'**
  String get deskWidgetHint;

  /// No description provided for @data.
  ///
  /// In ru, this message translates to:
  /// **'Данные'**
  String get data;

  /// No description provided for @backupLead.
  ///
  /// In ru, this message translates to:
  /// **'Файл со всем домом. Его можно сохранить и открыть на этом или другом устройстве.'**
  String get backupLead;

  /// No description provided for @exportHome.
  ///
  /// In ru, this message translates to:
  /// **'Экспортировать дом'**
  String get exportHome;

  /// No description provided for @importHome.
  ///
  /// In ru, this message translates to:
  /// **'Импортировать дом'**
  String get importHome;

  /// No description provided for @importTitle.
  ///
  /// In ru, this message translates to:
  /// **'Заменить текущий дом?'**
  String get importTitle;

  /// No description provided for @importBody.
  ///
  /// In ru, this message translates to:
  /// **'Текущие данные будут заменены. Продолжить?'**
  String get importBody;

  /// No description provided for @importConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Заменить'**
  String get importConfirm;

  /// No description provided for @homeExported.
  ///
  /// In ru, this message translates to:
  /// **'Дом экспортирован'**
  String get homeExported;

  /// No description provided for @homeImported.
  ///
  /// In ru, this message translates to:
  /// **'Дом импортирован'**
  String get homeImported;

  /// No description provided for @backupRejected.
  ///
  /// In ru, this message translates to:
  /// **'Этот файл не похож на дом. Ничего не изменилось.'**
  String get backupRejected;

  /// No description provided for @backupShareFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не получилось передать файл. Дом на устройстве на месте.'**
  String get backupShareFailed;

  /// No description provided for @localBackups.
  ///
  /// In ru, this message translates to:
  /// **'Резервные копии'**
  String get localBackups;

  /// No description provided for @localBackupsLead.
  ///
  /// In ru, this message translates to:
  /// **'Тихие копии на этом устройстве. Их можно вернуть, если что-то пойдёт не так.'**
  String get localBackupsLead;

  /// No description provided for @localBackupsEmpty.
  ///
  /// In ru, this message translates to:
  /// **'Пока нет копий. Они появятся после изменений или по кнопке ниже.'**
  String get localBackupsEmpty;

  /// No description provided for @createLocalBackup.
  ///
  /// In ru, this message translates to:
  /// **'Создать бэкап сейчас'**
  String get createLocalBackup;

  /// No description provided for @localBackupCreated.
  ///
  /// In ru, this message translates to:
  /// **'Копия сохранена'**
  String get localBackupCreated;

  /// No description provided for @localBackupCreateFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не получилось сохранить копию. Дом на месте.'**
  String get localBackupCreateFailed;

  /// No description provided for @localBackupSlot.
  ///
  /// In ru, this message translates to:
  /// **'Копия {index}'**
  String localBackupSlot(int index);

  /// No description provided for @localBackupUnknownTime.
  ///
  /// In ru, this message translates to:
  /// **'Время не записано'**
  String get localBackupUnknownTime;

  /// No description provided for @restoreLocalBackup.
  ///
  /// In ru, this message translates to:
  /// **'Восстановить'**
  String get restoreLocalBackup;

  /// No description provided for @restoreLocalTitle.
  ///
  /// In ru, this message translates to:
  /// **'Вернуть эту копию?'**
  String get restoreLocalTitle;

  /// No description provided for @restoreLocalBody.
  ///
  /// In ru, this message translates to:
  /// **'Текущий дом сначала сохранится в новую копию, затем будет заменён.'**
  String get restoreLocalBody;

  /// No description provided for @restoreLocalConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Восстановить'**
  String get restoreLocalConfirm;

  /// No description provided for @localBackupRestored.
  ///
  /// In ru, this message translates to:
  /// **'Дом восстановлен из копии'**
  String get localBackupRestored;

  /// No description provided for @localBackupRestoreFailed.
  ///
  /// In ru, this message translates to:
  /// **'Эту копию прочитать не удалось. Дом не меняли.'**
  String get localBackupRestoreFailed;

  /// No description provided for @recoveredFromBackup.
  ///
  /// In ru, this message translates to:
  /// **'Основной снимок был повреждён. Дом подняли из резервной копии.'**
  String get recoveredFromBackup;

  /// No description provided for @recoveredWithSeed.
  ///
  /// In ru, this message translates to:
  /// **'Снимок прочитать не удалось. Открыт тихий демо-дом. Свой дом можно вернуть из файла.'**
  String get recoveredWithSeed;

  /// No description provided for @weeklyZoneHint.
  ///
  /// In ru, this message translates to:
  /// **'На этой неделе внимание здесь.'**
  String get weeklyZoneHint;

  /// No description provided for @zoneMissing.
  ///
  /// In ru, this message translates to:
  /// **'Эта зона не найдена.'**
  String get zoneMissing;

  /// No description provided for @onboardingSkip.
  ///
  /// In ru, this message translates to:
  /// **'Пропустить'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In ru, this message translates to:
  /// **'Дальше'**
  String get onboardingNext;

  /// No description provided for @onboardingBack.
  ///
  /// In ru, this message translates to:
  /// **'Назад'**
  String get onboardingBack;

  /// No description provided for @onboardingStart.
  ///
  /// In ru, this message translates to:
  /// **'Начать'**
  String get onboardingStart;

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In ru, this message translates to:
  /// **'Тихий дом'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingWelcomeBody.
  ///
  /// In ru, this message translates to:
  /// **'Одна зона в неделю. 15 минут — и достаточно.'**
  String get onboardingWelcomeBody;

  /// No description provided for @onboardingZonesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Ваши зоны'**
  String get onboardingZonesTitle;

  /// No description provided for @onboardingZonesBody.
  ///
  /// In ru, this message translates to:
  /// **'Можно оставить демо-комнаты или настроить дом под себя. Одна зона всегда останется.'**
  String get onboardingZonesBody;

  /// No description provided for @onboardingZonesActiveHint.
  ///
  /// In ru, this message translates to:
  /// **'Какая комната будет первой зоной недели?'**
  String get onboardingZonesActiveHint;

  /// No description provided for @onboardingRoutinesTitle.
  ///
  /// In ru, this message translates to:
  /// **'Рутины'**
  String get onboardingRoutinesTitle;

  /// No description provided for @onboardingRoutinesBody.
  ///
  /// In ru, this message translates to:
  /// **'Короткие списки на утро и вечер. Можно оставить, отключить одну или пройти дальше.'**
  String get onboardingRoutinesBody;

  /// No description provided for @onboardingRoutineKeep.
  ///
  /// In ru, this message translates to:
  /// **'Оставить'**
  String get onboardingRoutineKeep;

  /// No description provided for @onboardingRoutineOff.
  ///
  /// In ru, this message translates to:
  /// **'Пока без неё'**
  String get onboardingRoutineOff;

  /// No description provided for @onboardingRemindersTitle.
  ///
  /// In ru, this message translates to:
  /// **'Напоминания'**
  String get onboardingRemindersTitle;

  /// No description provided for @onboardingRemindersBody.
  ///
  /// In ru, this message translates to:
  /// **'Мягкий сигнал утром или вечером. Можно пропустить — всегда включите позже в настройках.'**
  String get onboardingRemindersBody;

  /// No description provided for @onboardingReminderTime.
  ///
  /// In ru, this message translates to:
  /// **'Время'**
  String get onboardingReminderTime;

  /// No description provided for @onboardingDoneTitle.
  ///
  /// In ru, this message translates to:
  /// **'Дом готов'**
  String get onboardingDoneTitle;

  /// No description provided for @onboardingDoneBody.
  ///
  /// In ru, this message translates to:
  /// **'Сегодня уже можно сделать один маленький шаг — или просто посмотреть.'**
  String get onboardingDoneBody;

  /// No description provided for @onboardingGoToday.
  ///
  /// In ru, this message translates to:
  /// **'Перейти к сегодня'**
  String get onboardingGoToday;

  /// No description provided for @onboardingStepOf.
  ///
  /// In ru, this message translates to:
  /// **'Шаг {current} из {total}'**
  String onboardingStepOf(int current, int total);

  /// No description provided for @sync.
  ///
  /// In ru, this message translates to:
  /// **'Синхронизация'**
  String get sync;

  /// No description provided for @syncLead.
  ///
  /// In ru, this message translates to:
  /// **'Можно ничего не подключать. Дом и так живёт на этом устройстве.'**
  String get syncLead;

  /// No description provided for @syncOff.
  ///
  /// In ru, this message translates to:
  /// **'Облако в этой сборке не подключено. Всё хранится на устройстве.'**
  String get syncOff;

  /// No description provided for @syncSignedOut.
  ///
  /// In ru, this message translates to:
  /// **'Не подключено. Войти можно, когда будет удобно.'**
  String get syncSignedOut;

  /// No description provided for @syncAnonymous.
  ///
  /// In ru, this message translates to:
  /// **'Подключено анонимно. Google сохранит дом, если сменится телефон.'**
  String get syncAnonymous;

  /// No description provided for @syncLinked.
  ///
  /// In ru, this message translates to:
  /// **'Подключено как {name}'**
  String syncLinked(String name);

  /// No description provided for @syncLinkedGoogle.
  ///
  /// In ru, this message translates to:
  /// **'Подключено через Google.'**
  String get syncLinkedGoogle;

  /// No description provided for @syncSignIn.
  ///
  /// In ru, this message translates to:
  /// **'Войти'**
  String get syncSignIn;

  /// No description provided for @syncGoogle.
  ///
  /// In ru, this message translates to:
  /// **'Через Google'**
  String get syncGoogle;

  /// No description provided for @syncLinkGoogle.
  ///
  /// In ru, this message translates to:
  /// **'Привязать Google'**
  String get syncLinkGoogle;

  /// No description provided for @syncSignOut.
  ///
  /// In ru, this message translates to:
  /// **'Выйти'**
  String get syncSignOut;

  /// No description provided for @syncChooseTitle.
  ///
  /// In ru, this message translates to:
  /// **'В облаке уже есть дом'**
  String get syncChooseTitle;

  /// No description provided for @syncChooseBody.
  ///
  /// In ru, this message translates to:
  /// **'Можно оставить дом с этого устройства или взять тот, что в облаке.'**
  String get syncChooseBody;

  /// No description provided for @syncKeepLocal.
  ///
  /// In ru, this message translates to:
  /// **'Оставить этот'**
  String get syncKeepLocal;

  /// No description provided for @syncTakeCloud.
  ///
  /// In ru, this message translates to:
  /// **'Взять из облака'**
  String get syncTakeCloud;

  /// No description provided for @syncPendingChoice.
  ///
  /// In ru, this message translates to:
  /// **'В облаке другая версия. Выбрать можно и позже, дом на устройстве на месте.'**
  String get syncPendingChoice;

  /// No description provided for @syncOffline.
  ///
  /// In ru, this message translates to:
  /// **'Сети нет. Дом остаётся на устройстве.'**
  String get syncOffline;

  /// No description provided for @syncFailed.
  ///
  /// In ru, this message translates to:
  /// **'Не получилось связаться с облаком. Дом на устройстве в порядке.'**
  String get syncFailed;

  /// No description provided for @syncNotReady.
  ///
  /// In ru, this message translates to:
  /// **'Синхронизация в этой сборке ещё не настроена.'**
  String get syncNotReady;

  /// No description provided for @moreItems.
  ///
  /// In ru, this message translates to:
  /// **'{count, plural, =1{Ещё 1 пункт} few{Ещё {count} пункта} many{Ещё {count} пунктов} other{Ещё {count} пункта}}'**
  String moreItems(int count);

  /// No description provided for @dataPolicy.
  ///
  /// In ru, this message translates to:
  /// **'Политика данных'**
  String get dataPolicy;

  /// No description provided for @dataPolicyUpdated.
  ///
  /// In ru, this message translates to:
  /// **'Актуально на {date}'**
  String dataPolicyUpdated(String date);

  /// No description provided for @dataPolicyContact.
  ///
  /// In ru, this message translates to:
  /// **'Контакт'**
  String get dataPolicyContact;

  /// No description provided for @dataPolicyOpenUrl.
  ///
  /// In ru, this message translates to:
  /// **'Открыть в браузере'**
  String get dataPolicyOpenUrl;

  /// No description provided for @dataPolicyOpenFailed.
  ///
  /// In ru, this message translates to:
  /// **'Ссылку открыть не удалось. Политика есть и на экране ниже.'**
  String get dataPolicyOpenFailed;

  /// No description provided for @dataPolicyLead.
  ///
  /// In ru, this message translates to:
  /// **'Полный текст откроется в браузере.'**
  String get dataPolicyLead;

  /// No description provided for @dataPolicyWrite.
  ///
  /// In ru, this message translates to:
  /// **'Написать'**
  String get dataPolicyWrite;

  /// No description provided for @dataPolicyMailSubject.
  ///
  /// In ru, this message translates to:
  /// **'Данные «Тихий дом»'**
  String get dataPolicyMailSubject;

  /// No description provided for @dataPolicyWhoTitle.
  ///
  /// In ru, this message translates to:
  /// **'Кто обрабатывает данные'**
  String get dataPolicyWhoTitle;

  /// No description provided for @dataPolicyWhoBody.
  ///
  /// In ru, this message translates to:
  /// **'Дом ведётся на телефоне. Отдельного сервера разработчика, куда приложение само отправляет списки, нет — пока вы сами не включите необязательную синхронизацию. Пакет com.homeflow.home_flow. По вопросам напишите на valera7623@gmail.com.'**
  String get dataPolicyWhoBody;

  /// No description provided for @dataPolicyWhatTitle.
  ///
  /// In ru, this message translates to:
  /// **'Какие данные обрабатываются'**
  String get dataPolicyWhatTitle;

  /// No description provided for @dataPolicyWhatBody.
  ///
  /// In ru, this message translates to:
  /// **'На телефоне хранятся зоны, задачи, рутины, сессии таймера, тема, язык, напоминания, прогресс дня и локальные копии. Виджет читает короткий снимок на этом устройстве. Напоминания локальные. Облако (Firebase) включается только вами и только если оно подключено в сборке. Рекламы и рекламного идентификатора нет.'**
  String get dataPolicyWhatBody;

  /// No description provided for @dataPolicyPermissionsTitle.
  ///
  /// In ru, this message translates to:
  /// **'Зачем нужны разрешения'**
  String get dataPolicyPermissionsTitle;

  /// No description provided for @dataPolicyPermissionsBody.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления — для локальных напоминаний после вашего согласия. После перезагрузки расписание восстанавливается. Точный будильник — если система разрешила. Интернет — чтобы открыть политику в браузере и, при включённой синхронизации, связаться с Firebase.'**
  String get dataPolicyPermissionsBody;

  /// No description provided for @dataPolicyShareTitle.
  ///
  /// In ru, this message translates to:
  /// **'Передача третьим лицам'**
  String get dataPolicyShareTitle;

  /// No description provided for @dataPolicyShareBody.
  ///
  /// In ru, this message translates to:
  /// **'Рекламных сервисов нет. Данные уходят с телефона только если вы сами экспортируете файл, отправите его через «Поделиться», включите облако или если сработает резервная копия системы. Системное резервное копирование Android для приложения выключено.'**
  String get dataPolicyShareBody;

  /// No description provided for @dataPolicyRetentionTitle.
  ///
  /// In ru, this message translates to:
  /// **'Срок хранения и удаление'**
  String get dataPolicyRetentionTitle;

  /// No description provided for @dataPolicyRetentionBody.
  ///
  /// In ru, this message translates to:
  /// **'Списки и отметки можно менять и сбрасывать в приложении. Удаление приложения стирает его данные с устройства.'**
  String get dataPolicyRetentionBody;

  /// No description provided for @dataPolicyLimitTitle.
  ///
  /// In ru, this message translates to:
  /// **'Ограничение'**
  String get dataPolicyLimitTitle;

  /// No description provided for @dataPolicyLimitBody.
  ///
  /// In ru, this message translates to:
  /// **'«Тихий дом» — спокойный помощник для маленьких шагов. Это не список долгов и не требование закрывать все пункты за день.'**
  String get dataPolicyLimitBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

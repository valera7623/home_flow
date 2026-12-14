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

  /// No description provided for @onboardingStart.
  ///
  /// In ru, this message translates to:
  /// **'Начать'**
  String get onboardingStart;

  /// No description provided for @onboardingZoneTitle.
  ///
  /// In ru, this message translates to:
  /// **'Одна зона в фокусе'**
  String get onboardingZoneTitle;

  /// No description provided for @onboardingZoneBody.
  ///
  /// In ru, this message translates to:
  /// **'На неделе в центре одна комната. Остальные могут подождать.'**
  String get onboardingZoneBody;

  /// No description provided for @onboardingTimerTitle.
  ///
  /// In ru, this message translates to:
  /// **'15 минут — и достаточно'**
  String get onboardingTimerTitle;

  /// No description provided for @onboardingTimerBody.
  ///
  /// In ru, this message translates to:
  /// **'Короткий таймер для одного дела. Можно остановиться раньше.'**
  String get onboardingTimerBody;

  /// No description provided for @onboardingCalmTitle.
  ///
  /// In ru, this message translates to:
  /// **'Без вины и перфекционизма'**
  String get onboardingCalmTitle;

  /// No description provided for @onboardingCalmBody.
  ///
  /// In ru, this message translates to:
  /// **'Незакрытый список — не долг. Один шаг уже забота о доме.'**
  String get onboardingCalmBody;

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

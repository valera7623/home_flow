// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Quiet Home';

  @override
  String get today => 'Today';

  @override
  String get zones => 'Zones';

  @override
  String get settings => 'Settings';

  @override
  String get goodMorning => 'Good morning';

  @override
  String get goodAfternoon => 'Good afternoon';

  @override
  String get goodEvening => 'Good evening';

  @override
  String get goodNight => 'Good night';

  @override
  String get homeLead => 'One small step already changes the day.';

  @override
  String get dayProgress => 'Today';

  @override
  String stepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count small steps',
      one: '1 small step',
      zero: 'No steps yet',
    );
    return '$_temp0';
  }

  @override
  String get dayZero =>
      'The day is still quiet. One item, or a short timer, is already enough.';

  @override
  String get dayOne => 'One step. That is already care for the home.';

  @override
  String get dayFew => 'A few quiet steps. It is fine to stop.';

  @override
  String get dayMany => 'The day already feels calmer.';

  @override
  String get dayFull => 'That is enough. It is fine to stop.';

  @override
  String get morningRoutine => 'Morning routine';

  @override
  String get eveningRoutine => 'Evening routine';

  @override
  String get morningLead => 'A short start. The whole list is optional.';

  @override
  String get eveningLead => 'Close the day gently. Only as much as you have.';

  @override
  String get zoneOfWeek => 'Zone of the week';

  @override
  String get openZone => 'Open zone';

  @override
  String get minutesButton => '15 minutes';

  @override
  String get timerFocus => 'A short focus. You can stop early.';

  @override
  String get timer => 'Timer';

  @override
  String minutesChip(int count) {
    return '$count min';
  }

  @override
  String get start => 'Start';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get anotherRound => 'Another round';

  @override
  String get stop => 'Stop';

  @override
  String get stopTitle => 'Stop the timer?';

  @override
  String get stopBody =>
      'You can keep what you already did, or leave it. Nothing is owed later.';

  @override
  String get markDone => 'Mark as done';

  @override
  String get leaveQuietly => 'Just leave';

  @override
  String get enoughTitle => 'This is enough';

  @override
  String get enoughBody => 'Time is up. You can exhale.';

  @override
  String get timerIdleHint => 'Five, ten, or fifteen minutes — pick what fits.';

  @override
  String get timerRunningHint => 'You can stop whenever you want.';

  @override
  String get timerPausedHint => 'Paused. Come back whenever.';

  @override
  String timerBanner(String time) {
    return 'Timer · $time';
  }

  @override
  String get addStep => 'Add';

  @override
  String get newStepHint => 'A new small step';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get editStepTitle => 'Edit step';

  @override
  String get save => 'Save';

  @override
  String get move => 'Move';

  @override
  String get emptyTitle => 'Quiet for now';

  @override
  String get emptySteps =>
      'Add only what you can do right now. A short list is welcome.';

  @override
  String get activeNow => 'Now';

  @override
  String get makeActive => 'Make this the weekly zone';

  @override
  String get theme => 'Theme';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeSystem => 'System';

  @override
  String get language => 'Language';

  @override
  String get russian => 'Русский';

  @override
  String get english => 'English';

  @override
  String get resetProgress => 'Reset progress';

  @override
  String get resetTitle => 'Start with a clear page';

  @override
  String get resetBody =>
      'Checks will clear. Your lists stay. Nothing you wrote is deleted.';

  @override
  String get resetConfirm => 'Clear checks';

  @override
  String get cancel => 'Cancel';

  @override
  String get progressCleared => 'Page refreshed';

  @override
  String doneOf(int done, int total) {
    return '$done of $total';
  }

  @override
  String get zoneStart => 'One item is already enough.';

  @override
  String get zoneKeep => 'You can stop at any moment.';

  @override
  String get zoneCalm => 'This zone is already calmer. That is enough.';

  @override
  String get stepSaved => 'Step saved';

  @override
  String get zonesLead => 'One room is in focus. The others can wait.';

  @override
  String get addZone => 'Add zone';

  @override
  String get zoneNameHint => 'Zone name';

  @override
  String get renameZone => 'Rename zone';

  @override
  String get deleteZone => 'Delete zone';

  @override
  String get deleteZoneTitle => 'Delete this zone?';

  @override
  String deleteZoneBody(String name) {
    return '\"$name\" goes away with its tasks. The other rooms stay.';
  }

  @override
  String get settingsLead =>
      'Everything here can change. Nothing has to be finished.';

  @override
  String get activeZone => 'Zone of the week';

  @override
  String get autoZoneRotation => 'Rotate the zone each week';

  @override
  String autoZoneNow(String zone) {
    return 'Now: $zone';
  }

  @override
  String get nextZoneChange => 'Next change: Monday';

  @override
  String newZoneWeek(String zone) {
    return 'New zone of the week: $zone';
  }

  @override
  String get appearance => 'Appearance';

  @override
  String get reminders => 'Reminders';

  @override
  String get remindersLead =>
      'Quiet notes on the days you choose. Turn them off, or add your own.';

  @override
  String get morningReminder => 'Morning reminder';

  @override
  String get eveningReminder => 'Evening reminder';

  @override
  String get zoneReminder => 'Weekly zone reminder';

  @override
  String get zoneReminderWhen => 'On Mondays';

  @override
  String get everyDay => 'Every day';

  @override
  String get weekdays => 'Weekdays';

  @override
  String get weekends => 'Weekends';

  @override
  String get addReminder => 'Add reminder';

  @override
  String get reminderTitleHint => 'What to remember';

  @override
  String get reminderBodyHint => 'A short line, or leave it empty';

  @override
  String get reminderDays => 'Days';

  @override
  String get reminderOn => 'On';

  @override
  String get reminderLimit => 'Twelve reminders is enough.';

  @override
  String get deleteReminder => 'Delete reminder';

  @override
  String get dayMon => 'Mon';

  @override
  String get dayTue => 'Tue';

  @override
  String get dayWed => 'Wed';

  @override
  String get dayThu => 'Thu';

  @override
  String get dayFri => 'Fri';

  @override
  String get daySat => 'Sat';

  @override
  String get daySun => 'Sun';

  @override
  String get reminderPermission =>
      'Without the system\'s permission, the reminder stays off.';

  @override
  String get stability => 'Notifications and battery';

  @override
  String get stabilityLead =>
      'On some phones reminders stay quieter if the system saves battery. You can adjust that gently.';

  @override
  String get allowExactAlarms => 'Allow exact notifications';

  @override
  String get exactAlarmsGranted => 'Exact notifications are allowed';

  @override
  String get exactAlarmsNotGranted =>
      'Exact notifications are not available yet. Reminders can still be set, sometimes with a short delay.';

  @override
  String get openBatterySettings => 'Turn off battery optimization';

  @override
  String get batteryHint =>
      'On Xiaomi, Samsung and Huawei, open battery settings for Home Flow and allow background work.';

  @override
  String get openAppSettings => 'App settings';

  @override
  String get systemSettingsFailed =>
      'The system screen did not open. You can open the app settings by hand.';

  @override
  String get showDiagnostics => 'Notification and widget status';

  @override
  String get hideDiagnostics => 'Hide status';

  @override
  String get diagnosticsLoading => 'Checking…';

  @override
  String get diagnosticsReady => 'Scheduler';

  @override
  String get diagnosticsNotifications => 'Display permission';

  @override
  String get diagnosticsExact => 'Exact alarms';

  @override
  String get diagnosticsTimezone => 'Time zone';

  @override
  String get diagnosticsYes => 'yes';

  @override
  String get diagnosticsNo => 'no';

  @override
  String get diagnosticsUnknown => 'unknown';

  @override
  String get refreshTimezone => 'Refresh time zone';

  @override
  String get timezoneRefreshed => 'Time zone refreshed';

  @override
  String get deskWidget => 'Home screen';

  @override
  String get deskWidgetLead =>
      'On your home screen: the weekly zone, today\'s steps, and a 15-minute button.';

  @override
  String get addDeskWidget => 'Add widget';

  @override
  String get deskWidgetHint =>
      'Press and hold an empty spot on the home screen, then choose the Home Flow widget.';

  @override
  String get data => 'Data';

  @override
  String get backupLead =>
      'A file of the whole home. You can keep it and open it on this device or another.';

  @override
  String get exportHome => 'Export home';

  @override
  String get importHome => 'Import home';

  @override
  String get importTitle => 'Replace the current home?';

  @override
  String get importBody => 'The current data will be replaced. Continue?';

  @override
  String get importConfirm => 'Replace';

  @override
  String get homeExported => 'Home exported';

  @override
  String get homeImported => 'Home imported';

  @override
  String get backupRejected =>
      'This file does not look like a home. Nothing changed.';

  @override
  String get backupShareFailed =>
      'The file could not be shared. The home on this device is unchanged.';

  @override
  String get localBackups => 'Backups';

  @override
  String get localBackupsLead =>
      'Quiet copies on this device. You can restore one if something goes wrong.';

  @override
  String get localBackupsEmpty =>
      'No copies yet. They appear after changes, or when you tap the button below.';

  @override
  String get createLocalBackup => 'Create a backup now';

  @override
  String get localBackupCreated => 'Backup saved';

  @override
  String get localBackupCreateFailed =>
      'The backup could not be saved. The home is unchanged.';

  @override
  String localBackupSlot(int index) {
    return 'Backup $index';
  }

  @override
  String get localBackupUnknownTime => 'Time unknown';

  @override
  String get restoreLocalBackup => 'Restore';

  @override
  String get restoreLocalTitle => 'Restore this backup?';

  @override
  String get restoreLocalBody =>
      'The current home will be saved as a new copy first, then replaced.';

  @override
  String get restoreLocalConfirm => 'Restore';

  @override
  String get localBackupRestored => 'Home restored from the backup';

  @override
  String get localBackupRestoreFailed =>
      'That backup could not be read. Nothing changed.';

  @override
  String get recoveredFromBackup =>
      'The main snapshot was damaged. The home was restored from a backup.';

  @override
  String get recoveredWithSeed =>
      'The snapshot could not be read. A quiet demo home is open. You can restore yours from a file.';

  @override
  String get weeklyZoneHint => 'This week, attention rests here.';

  @override
  String get zoneMissing => 'This zone could not be found.';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingStart => 'Begin';

  @override
  String get onboardingWelcomeTitle => 'Quiet Home';

  @override
  String get onboardingWelcomeBody =>
      'One zone a week. Fifteen minutes is enough.';

  @override
  String get onboardingZonesTitle => 'Your zones';

  @override
  String get onboardingZonesBody =>
      'Keep the demo rooms or shape the home to fit you. At least one zone always stays.';

  @override
  String get onboardingZonesActiveHint =>
      'Which room will be the first weekly zone?';

  @override
  String get onboardingRoutinesTitle => 'Routines';

  @override
  String get onboardingRoutinesBody =>
      'Short morning and evening lists. Keep them, turn one off, or continue.';

  @override
  String get onboardingRoutineKeep => 'Keep';

  @override
  String get onboardingRoutineOff => 'Not for now';

  @override
  String get onboardingRemindersTitle => 'Reminders';

  @override
  String get onboardingRemindersBody =>
      'A gentle morning or evening nudge. You can skip — turn them on later in Settings.';

  @override
  String get onboardingReminderTime => 'Time';

  @override
  String get onboardingDoneTitle => 'Your home is ready';

  @override
  String get onboardingDoneBody =>
      'Today you can take one small step — or simply look around.';

  @override
  String get onboardingGoToday => 'Go to Today';

  @override
  String onboardingStepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get sync => 'Sync';

  @override
  String get syncLead =>
      'You can leave this off. The home already lives on this device.';

  @override
  String get syncOff =>
      'Cloud is not connected in this build. Everything stays on the device.';

  @override
  String get syncSignedOut => 'Not connected. Sign in whenever you like.';

  @override
  String get syncAnonymous =>
      'Connected anonymously. Google keeps the home if you change phones.';

  @override
  String syncLinked(String name) {
    return 'Connected as $name';
  }

  @override
  String get syncLinkedGoogle => 'Connected with Google.';

  @override
  String get syncSignIn => 'Sign in';

  @override
  String get syncGoogle => 'With Google';

  @override
  String get syncLinkGoogle => 'Link Google';

  @override
  String get syncSignOut => 'Sign out';

  @override
  String get syncChooseTitle => 'A home is already in the cloud';

  @override
  String get syncChooseBody =>
      'You can keep the home on this device, or take the one from the cloud.';

  @override
  String get syncKeepLocal => 'Keep this one';

  @override
  String get syncTakeCloud => 'Take the cloud one';

  @override
  String get syncPendingChoice =>
      'The cloud has another version. You can choose later. This device is unchanged.';

  @override
  String get syncOffline => 'No network. The home stays on the device.';

  @override
  String get syncFailed =>
      'The cloud could not be reached. The home on this device is fine.';

  @override
  String get syncNotReady => 'Sync is not set up in this build.';

  @override
  String moreItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more',
      one: '1 more',
    );
    return '$_temp0';
  }

  @override
  String get dataPolicy => 'Data policy';

  @override
  String dataPolicyUpdated(String date) {
    return 'Updated $date';
  }

  @override
  String get dataPolicyContact => 'Contact';

  @override
  String get dataPolicyOpenUrl => 'Open in browser';

  @override
  String get dataPolicyOpenFailed =>
      'Could not open the link. The policy is also on the screen below.';

  @override
  String get dataPolicyLead => 'The full text opens in the browser.';

  @override
  String get dataPolicyWrite => 'Write';

  @override
  String get dataPolicyMailSubject => 'Quiet Home data';

  @override
  String get dataPolicyWhoTitle => 'Who processes the data';

  @override
  String get dataPolicyWhoBody =>
      'The home lives on the phone. There is no developer server that receives your lists by itself — unless you turn on optional sync. Package com.homeflow.home_flow. For questions write to valera7623@gmail.com.';

  @override
  String get dataPolicyWhatTitle => 'What data is processed';

  @override
  String get dataPolicyWhatBody =>
      'The phone stores zones, tasks, routines, timer sessions, theme, language, reminders, day progress and local backups. The widget reads a short snapshot on this device. Reminders are local. Cloud (Firebase) starts only if you turn it on and the build supports it. There are no ads and no advertising ID.';

  @override
  String get dataPolicyPermissionsTitle => 'Why permissions are needed';

  @override
  String get dataPolicyPermissionsBody =>
      'Notifications are for local reminders after you agree. After a reboot, schedules are restored. Exact alarms are used only if the system allows them. Internet opens this policy in a browser and, if sync is on, talks to Firebase.';

  @override
  String get dataPolicyShareTitle => 'Sharing with others';

  @override
  String get dataPolicyShareBody =>
      'There are no ad networks. Data leaves the phone only if you export a file, share it, turn on cloud sync, or if the system backup runs. Android auto-backup for this app is off.';

  @override
  String get dataPolicyRetentionTitle => 'Retention and deletion';

  @override
  String get dataPolicyRetentionBody =>
      'You can edit and reset lists in the app. Uninstalling removes the app data from the device.';

  @override
  String get dataPolicyLimitTitle => 'Limit';

  @override
  String get dataPolicyLimitBody =>
      'Quiet Home is a calm helper for small steps. It is not a debt list and does not require finishing every item in a day.';
}

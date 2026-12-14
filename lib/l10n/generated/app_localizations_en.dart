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
  String get weeklyZoneHint => 'This week, attention rests here.';

  @override
  String get zoneMissing => 'This zone could not be found.';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingStart => 'Begin';

  @override
  String get onboardingZoneTitle => 'One zone in focus';

  @override
  String get onboardingZoneBody =>
      'This week, one room is in the center. The others can wait.';

  @override
  String get onboardingTimerTitle => '15 minutes is enough';

  @override
  String get onboardingTimerBody =>
      'A short timer for one thing. You can stop earlier.';

  @override
  String get onboardingCalmTitle => 'No guilt, no perfection';

  @override
  String get onboardingCalmBody =>
      'An open list is not a debt. One step is already care for the home.';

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
}

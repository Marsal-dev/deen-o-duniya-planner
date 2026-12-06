import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ur'),
    Locale('ur', 'IN')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Deen o Duniya Planner'**
  String get appTitle;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @routine.
  ///
  /// In en, this message translates to:
  /// **'Routine'**
  String get routine;

  /// No description provided for @prayers.
  ///
  /// In en, this message translates to:
  /// **'Prayers'**
  String get prayers;

  /// No description provided for @ibadat.
  ///
  /// In en, this message translates to:
  /// **'Ibadat'**
  String get ibadat;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @newRoutine.
  ///
  /// In en, this message translates to:
  /// **'New Routine'**
  String get newRoutine;

  /// No description provided for @planTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Plan Tomorrow'**
  String get planTomorrow;

  /// No description provided for @noRoutinesYet.
  ///
  /// In en, this message translates to:
  /// **'No routines yet'**
  String get noRoutinesYet;

  /// No description provided for @createFirstRoutine.
  ///
  /// In en, this message translates to:
  /// **'Create your first daily routine'**
  String get createFirstRoutine;

  /// No description provided for @tasksCompleted.
  ///
  /// In en, this message translates to:
  /// **'tasks completed'**
  String get tasksCompleted;

  /// No description provided for @moreTasks.
  ///
  /// In en, this message translates to:
  /// **'more tasks'**
  String get moreTasks;

  /// No description provided for @continuedYesterday.
  ///
  /// In en, this message translates to:
  /// **'Continued from yesterday'**
  String get continuedYesterday;

  /// No description provided for @weekdayTemplate.
  ///
  /// In en, this message translates to:
  /// **'Weekday template'**
  String get weekdayTemplate;

  /// No description provided for @prayerTimes.
  ///
  /// In en, this message translates to:
  /// **'Prayer Times'**
  String get prayerTimes;

  /// No description provided for @currentPrayer.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get currentPrayer;

  /// No description provided for @nextPrayer.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextPrayer;

  /// No description provided for @prayerTimesComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Prayer Times (Phase 2)'**
  String get prayerTimesComingSoon;

  /// No description provided for @prayerTimesPhase2.
  ///
  /// In en, this message translates to:
  /// **'Full prayer times with adhan will be available in Phase 2'**
  String get prayerTimesPhase2;

  /// No description provided for @ibadatComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Ibadat (Phase 3)'**
  String get ibadatComingSoon;

  /// No description provided for @ibadatPhase3.
  ///
  /// In en, this message translates to:
  /// **'Quran, Azkar, Tasbeeh, Fasting will be available in Phase 3'**
  String get ibadatPhase3;

  /// No description provided for @worldlyLife.
  ///
  /// In en, this message translates to:
  /// **'Worldly Life'**
  String get worldlyLife;

  /// No description provided for @todoList.
  ///
  /// In en, this message translates to:
  /// **'To-Do List'**
  String get todoList;

  /// No description provided for @todoListDesc.
  ///
  /// In en, this message translates to:
  /// **'Manage your daily tasks'**
  String get todoListDesc;

  /// No description provided for @studyWorkTimer.
  ///
  /// In en, this message translates to:
  /// **'Study/Work Timer'**
  String get studyWorkTimer;

  /// No description provided for @timerDesc.
  ///
  /// In en, this message translates to:
  /// **'Pomodoro and focus timers'**
  String get timerDesc;

  /// No description provided for @waterReminder.
  ///
  /// In en, this message translates to:
  /// **'Water Reminder'**
  String get waterReminder;

  /// No description provided for @waterDesc.
  ///
  /// In en, this message translates to:
  /// **'Stay hydrated throughout the day'**
  String get waterDesc;

  /// No description provided for @exercise.
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get exercise;

  /// No description provided for @exerciseDesc.
  ///
  /// In en, this message translates to:
  /// **'Track your workouts'**
  String get exerciseDesc;

  /// No description provided for @sleepTracker.
  ///
  /// In en, this message translates to:
  /// **'Sleep Tracker'**
  String get sleepTracker;

  /// No description provided for @sleepDesc.
  ///
  /// In en, this message translates to:
  /// **'Monitor your sleep patterns'**
  String get sleepDesc;

  /// No description provided for @medicineReminder.
  ///
  /// In en, this message translates to:
  /// **'Medicine Reminder'**
  String get medicineReminder;

  /// No description provided for @medicineDesc.
  ///
  /// In en, this message translates to:
  /// **'Never miss a dose'**
  String get medicineDesc;

  /// No description provided for @expenseTracker.
  ///
  /// In en, this message translates to:
  /// **'Expense Tracker'**
  String get expenseTracker;

  /// No description provided for @expenseDesc.
  ///
  /// In en, this message translates to:
  /// **'Track income and expenses'**
  String get expenseDesc;

  /// No description provided for @loanRecord.
  ///
  /// In en, this message translates to:
  /// **'Loan Record'**
  String get loanRecord;

  /// No description provided for @loanDesc.
  ///
  /// In en, this message translates to:
  /// **'Manage loans given/taken'**
  String get loanDesc;

  /// No description provided for @reportsMotivation.
  ///
  /// In en, this message translates to:
  /// **'Reports & Motivation'**
  String get reportsMotivation;

  /// No description provided for @nightMuhasaba.
  ///
  /// In en, this message translates to:
  /// **'Night Muhasaba'**
  String get nightMuhasaba;

  /// No description provided for @muhasabaDesc.
  ///
  /// In en, this message translates to:
  /// **'Daily self-accountability'**
  String get muhasabaDesc;

  /// No description provided for @streaks.
  ///
  /// In en, this message translates to:
  /// **'Streaks'**
  String get streaks;

  /// No description provided for @streaksDesc.
  ///
  /// In en, this message translates to:
  /// **'Build consistent habits'**
  String get streaksDesc;

  /// No description provided for @weeklyMonthlyReports.
  ///
  /// In en, this message translates to:
  /// **'Weekly/Monthly Reports'**
  String get weeklyMonthlyReports;

  /// No description provided for @reportsDesc.
  ///
  /// In en, this message translates to:
  /// **'Track your progress'**
  String get reportsDesc;

  /// No description provided for @homeWidget.
  ///
  /// In en, this message translates to:
  /// **'Home Widget'**
  String get homeWidget;

  /// No description provided for @widgetDesc.
  ///
  /// In en, this message translates to:
  /// **'Quick access from home screen'**
  String get widgetDesc;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Backup & Restore'**
  String get backupRestore;

  /// No description provided for @backupData.
  ///
  /// In en, this message translates to:
  /// **'Backup Data'**
  String get backupData;

  /// No description provided for @backupDesc.
  ///
  /// In en, this message translates to:
  /// **'Export all data to file'**
  String get backupDesc;

  /// No description provided for @restoreData.
  ///
  /// In en, this message translates to:
  /// **'Restore Data'**
  String get restoreData;

  /// No description provided for @restoreDesc.
  ///
  /// In en, this message translates to:
  /// **'Import data from backup'**
  String get restoreDesc;

  /// No description provided for @preReminder.
  ///
  /// In en, this message translates to:
  /// **'Pre-Reminder'**
  String get preReminder;

  /// No description provided for @snooze.
  ///
  /// In en, this message translates to:
  /// **'Snooze'**
  String get snooze;

  /// No description provided for @markDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get markDone;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get later;

  /// No description provided for @doLater.
  ///
  /// In en, this message translates to:
  /// **'Do Later'**
  String get doLater;

  /// No description provided for @islamicDate.
  ///
  /// In en, this message translates to:
  /// **'Islamic Date'**
  String get islamicDate;

  /// No description provided for @gregorianDate.
  ///
  /// In en, this message translates to:
  /// **'Gregorian Date'**
  String get gregorianDate;

  /// No description provided for @adjustHijriDate.
  ///
  /// In en, this message translates to:
  /// **'Adjust Hijri Date'**
  String get adjustHijriDate;

  /// No description provided for @hijriAdjustmentDesc.
  ///
  /// In en, this message translates to:
  /// **'Adjust for moon sighting difference'**
  String get hijriAdjustmentDesc;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get days;

  /// No description provided for @forbiddenTimes.
  ///
  /// In en, this message translates to:
  /// **'Forbidden Times'**
  String get forbiddenTimes;

  /// No description provided for @forbiddenTimesDesc.
  ///
  /// In en, this message translates to:
  /// **'Nafl prayers not allowed during these periods'**
  String get forbiddenTimesDesc;

  /// No description provided for @sunrisePeriod.
  ///
  /// In en, this message translates to:
  /// **'Sunrise Period'**
  String get sunrisePeriod;

  /// No description provided for @zawalToKubra.
  ///
  /// In en, this message translates to:
  /// **'Zawal to Kubra'**
  String get zawalToKubra;

  /// No description provided for @sunsetPeriod.
  ///
  /// In en, this message translates to:
  /// **'Sunset Period'**
  String get sunsetPeriod;

  /// No description provided for @noNaflAfterFajrAsr.
  ///
  /// In en, this message translates to:
  /// **'No Nafl after Fajr/Asr'**
  String get noNaflAfterFajrAsr;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @quran.
  ///
  /// In en, this message translates to:
  /// **'Quran'**
  String get quran;

  /// No description provided for @azkar.
  ///
  /// In en, this message translates to:
  /// **'Azkar'**
  String get azkar;

  /// No description provided for @tasbeeh.
  ///
  /// In en, this message translates to:
  /// **'Tasbeeh'**
  String get tasbeeh;

  /// No description provided for @fasting.
  ///
  /// In en, this message translates to:
  /// **'Fasting'**
  String get fasting;

  /// No description provided for @islamicCalendar.
  ///
  /// In en, this message translates to:
  /// **'Islamic Calendar'**
  String get islamicCalendar;

  /// No description provided for @qibla.
  ///
  /// In en, this message translates to:
  /// **'Qibla'**
  String get qibla;

  /// No description provided for @zakat.
  ///
  /// In en, this message translates to:
  /// **'Zakat'**
  String get zakat;

  /// No description provided for @todayVerse.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Verse'**
  String get todayVerse;

  /// No description provided for @todayHadith.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Hadith'**
  String get todayHadith;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @routinePlanner.
  ///
  /// In en, this message translates to:
  /// **'Routine Planner'**
  String get routinePlanner;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @routineType.
  ///
  /// In en, this message translates to:
  /// **'Routine Type'**
  String get routineType;

  /// No description provided for @howToStartRoutine.
  ///
  /// In en, this message translates to:
  /// **'How would you like to start?'**
  String get howToStartRoutine;

  /// No description provided for @continueYesterdayDesc.
  ///
  /// In en, this message translates to:
  /// **'Copy yesterday\'s tasks'**
  String get continueYesterdayDesc;

  /// No description provided for @weekdayTemplateDesc.
  ///
  /// In en, this message translates to:
  /// **'Use a saved weekly template'**
  String get weekdayTemplateDesc;

  /// No description provided for @newRoutineDesc.
  ///
  /// In en, this message translates to:
  /// **'Create from scratch'**
  String get newRoutineDesc;

  /// No description provided for @noTasksYet.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet'**
  String get noTasksYet;

  /// No description provided for @addTasksToRoutine.
  ///
  /// In en, this message translates to:
  /// **'Add tasks to build your routine'**
  String get addTasksToRoutine;

  /// No description provided for @addFirstTask.
  ///
  /// In en, this message translates to:
  /// **'Add First Task'**
  String get addFirstTask;

  /// No description provided for @addTask.
  ///
  /// In en, this message translates to:
  /// **'Add Task'**
  String get addTask;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @editTask.
  ///
  /// In en, this message translates to:
  /// **'Edit Task'**
  String get editTask;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @deleteTask.
  ///
  /// In en, this message translates to:
  /// **'Delete Task'**
  String get deleteTask;

  /// No description provided for @deleteTaskConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this task?'**
  String get deleteTaskConfirm;

  /// No description provided for @taskTitle.
  ///
  /// In en, this message translates to:
  /// **'Task Title'**
  String get taskTitle;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @urdu.
  ///
  /// In en, this message translates to:
  /// **'Urdu'**
  String get urdu;

  /// No description provided for @romanUrdu.
  ///
  /// In en, this message translates to:
  /// **'Roman Urdu'**
  String get romanUrdu;

  /// No description provided for @enterTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter task title'**
  String get enterTaskTitle;

  /// No description provided for @enterTaskTitleUrdu.
  ///
  /// In en, this message translates to:
  /// **'Task title in Urdu'**
  String get enterTaskTitleUrdu;

  /// No description provided for @enterTaskTitleRoman.
  ///
  /// In en, this message translates to:
  /// **'Task title in Roman Urdu'**
  String get enterTaskTitleRoman;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @enterDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter description'**
  String get enterDescription;

  /// No description provided for @enterDescriptionUrdu.
  ///
  /// In en, this message translates to:
  /// **'Description in Urdu'**
  String get enterDescriptionUrdu;

  /// No description provided for @enterDescriptionRoman.
  ///
  /// In en, this message translates to:
  /// **'Description in Roman Urdu'**
  String get enterDescriptionRoman;

  /// No description provided for @timeType.
  ///
  /// In en, this message translates to:
  /// **'Time Type'**
  String get timeType;

  /// No description provided for @fixedTime.
  ///
  /// In en, this message translates to:
  /// **'Fixed Time'**
  String get fixedTime;

  /// No description provided for @relativeToPrayer.
  ///
  /// In en, this message translates to:
  /// **'Relative to Prayer'**
  String get relativeToPrayer;

  /// No description provided for @selectTime.
  ///
  /// In en, this message translates to:
  /// **'Select Time'**
  String get selectTime;

  /// No description provided for @selectPrayer.
  ///
  /// In en, this message translates to:
  /// **'Select Prayer'**
  String get selectPrayer;

  /// No description provided for @after.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get after;

  /// No description provided for @before.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get before;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get minutes;

  /// No description provided for @min.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get min;

  /// No description provided for @notificationSettings.
  ///
  /// In en, this message translates to:
  /// **'Notification Settings'**
  String get notificationSettings;

  /// No description provided for @notificationType.
  ///
  /// In en, this message translates to:
  /// **'Notification Type'**
  String get notificationType;

  /// No description provided for @useAzan.
  ///
  /// In en, this message translates to:
  /// **'Use Azan'**
  String get useAzan;

  /// No description provided for @useAzanDesc.
  ///
  /// In en, this message translates to:
  /// **'Play Azan instead of ringtone'**
  String get useAzanDesc;

  /// No description provided for @customRingtone.
  ///
  /// In en, this message translates to:
  /// **'Custom Ringtone'**
  String get customRingtone;

  /// No description provided for @selectRingtone.
  ///
  /// In en, this message translates to:
  /// **'Select Ringtone'**
  String get selectRingtone;

  /// No description provided for @ringDuration.
  ///
  /// In en, this message translates to:
  /// **'Ring Duration'**
  String get ringDuration;

  /// No description provided for @seconds.
  ///
  /// In en, this message translates to:
  /// **'seconds'**
  String get seconds;

  /// No description provided for @enableSnooze.
  ///
  /// In en, this message translates to:
  /// **'Enable Snooze'**
  String get enableSnooze;

  /// No description provided for @snoozeDuration.
  ///
  /// In en, this message translates to:
  /// **'Snooze Duration'**
  String get snoozeDuration;

  /// No description provided for @preReminderDesc.
  ///
  /// In en, this message translates to:
  /// **'Notify before task time'**
  String get preReminderDesc;

  /// No description provided for @preReminderMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes Before'**
  String get preReminderMinutes;

  /// No description provided for @dismissChallenge.
  ///
  /// In en, this message translates to:
  /// **'Dismiss Challenge'**
  String get dismissChallenge;

  /// No description provided for @challengeType.
  ///
  /// In en, this message translates to:
  /// **'Challenge Type'**
  String get challengeType;

  /// No description provided for @question.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get question;

  /// No description provided for @answer.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get answer;

  /// No description provided for @longPressDuration.
  ///
  /// In en, this message translates to:
  /// **'Long Press Duration'**
  String get longPressDuration;

  /// No description provided for @milliseconds.
  ///
  /// In en, this message translates to:
  /// **'ms'**
  String get milliseconds;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @addAtLeastOneTask.
  ///
  /// In en, this message translates to:
  /// **'Please add at least one task'**
  String get addAtLeastOneTask;

  /// No description provided for @routineSaved.
  ///
  /// In en, this message translates to:
  /// **'Routine saved successfully'**
  String get routineSaved;

  /// No description provided for @routineCreatedFromYesterday.
  ///
  /// In en, this message translates to:
  /// **'Routine created from yesterday'**
  String get routineCreatedFromYesterday;

  /// No description provided for @routineCreatedFromTemplate.
  ///
  /// In en, this message translates to:
  /// **'Routine created from template'**
  String get routineCreatedFromTemplate;

  /// No description provided for @noYesterdayRoutine.
  ///
  /// In en, this message translates to:
  /// **'No routine found for yesterday'**
  String get noYesterdayRoutine;

  /// No description provided for @noTemplatesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No templates available'**
  String get noTemplatesAvailable;

  /// No description provided for @noTemplatesYet.
  ///
  /// In en, this message translates to:
  /// **'No templates yet'**
  String get noTemplatesYet;

  /// No description provided for @noTemplateForToday.
  ///
  /// In en, this message translates to:
  /// **'No template for today'**
  String get noTemplateForToday;

  /// No description provided for @selectTemplate.
  ///
  /// In en, this message translates to:
  /// **'Select Template'**
  String get selectTemplate;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose light, dark, or system theme'**
  String get themeDesc;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageDesc.
  ///
  /// In en, this message translates to:
  /// **'Select app language'**
  String get languageDesc;

  /// No description provided for @fontSize.
  ///
  /// In en, this message translates to:
  /// **'Font Size'**
  String get fontSize;

  /// No description provided for @fontSizeDesc.
  ///
  /// In en, this message translates to:
  /// **'Adjust text size'**
  String get fontSizeDesc;

  /// No description provided for @calculationMethod.
  ///
  /// In en, this message translates to:
  /// **'Calculation Method'**
  String get calculationMethod;

  /// No description provided for @calculationMethodDesc.
  ///
  /// In en, this message translates to:
  /// **'Prayer time calculation method'**
  String get calculationMethodDesc;

  /// No description provided for @asrMethod.
  ///
  /// In en, this message translates to:
  /// **'Asr Method'**
  String get asrMethod;

  /// No description provided for @asrMethodDesc.
  ///
  /// In en, this message translates to:
  /// **'Shadow length for Asr calculation'**
  String get asrMethodDesc;

  /// No description provided for @prayerAdjustments.
  ///
  /// In en, this message translates to:
  /// **'Prayer Adjustments'**
  String get prayerAdjustments;

  /// No description provided for @prayerAdjustmentsDesc.
  ///
  /// In en, this message translates to:
  /// **'Manual minute adjustments for each prayer'**
  String get prayerAdjustmentsDesc;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @hijriAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Hijri Adjustment'**
  String get hijriAdjustment;

  /// No description provided for @enableNotifications.
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications'**
  String get enableNotifications;

  /// No description provided for @enableNotificationsDesc.
  ///
  /// In en, this message translates to:
  /// **'Receive task and prayer notifications'**
  String get enableNotificationsDesc;

  /// No description provided for @morningPlanningTime.
  ///
  /// In en, this message translates to:
  /// **'Morning Planning Time'**
  String get morningPlanningTime;

  /// No description provided for @permissions.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get permissions;

  /// No description provided for @permissionsDesc.
  ///
  /// In en, this message translates to:
  /// **'Check and grant required permissions'**
  String get permissionsDesc;

  /// No description provided for @womensFeatures.
  ///
  /// In en, this message translates to:
  /// **'Women\'s Features'**
  String get womensFeatures;

  /// No description provided for @womensPauseMode.
  ///
  /// In en, this message translates to:
  /// **'Pause Mode'**
  String get womensPauseMode;

  /// No description provided for @pauseActive.
  ///
  /// In en, this message translates to:
  /// **'Pause active'**
  String get pauseActive;

  /// No description provided for @pauseScheduled.
  ///
  /// In en, this message translates to:
  /// **'Pause scheduled for'**
  String get pauseScheduled;

  /// No description provided for @pauseInactive.
  ///
  /// In en, this message translates to:
  /// **'Pause inactive'**
  String get pauseInactive;

  /// No description provided for @silentPhoneDuringPrayer.
  ///
  /// In en, this message translates to:
  /// **'Silent During Prayer'**
  String get silentPhoneDuringPrayer;

  /// No description provided for @silentPhoneDuringPrayerDesc.
  ///
  /// In en, this message translates to:
  /// **'Automatically silence phone during prayer times'**
  String get silentPhoneDuringPrayerDesc;

  /// No description provided for @dataManagement.
  ///
  /// In en, this message translates to:
  /// **'Data Management'**
  String get dataManagement;

  /// No description provided for @backupDataDesc.
  ///
  /// In en, this message translates to:
  /// **'Export all data to a backup file'**
  String get backupDataDesc;

  /// No description provided for @restoreDataDesc.
  ///
  /// In en, this message translates to:
  /// **'Import data from a backup file'**
  String get restoreDataDesc;

  /// No description provided for @clearAllData.
  ///
  /// In en, this message translates to:
  /// **'Clear All Data'**
  String get clearAllData;

  /// No description provided for @clearAllDataDesc.
  ///
  /// In en, this message translates to:
  /// **'Delete all app data permanently'**
  String get clearAllDataDesc;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved to'**
  String get backupSaved;

  /// No description provided for @backupFailed.
  ///
  /// In en, this message translates to:
  /// **'Backup failed'**
  String get backupFailed;

  /// No description provided for @restoreConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will replace all current data. Continue?'**
  String get restoreConfirm;

  /// No description provided for @filePickerComingSoon.
  ///
  /// In en, this message translates to:
  /// **'File picker coming soon'**
  String get filePickerComingSoon;

  /// No description provided for @clearAllDataComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Clear all data coming soon'**
  String get clearAllDataComingSoon;

  /// No description provided for @clearAllDataConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete ALL data. This cannot be undone.'**
  String get clearAllDataConfirm;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @religiousFramework.
  ///
  /// In en, this message translates to:
  /// **'Religious Framework'**
  String get religiousFramework;

  /// No description provided for @religiousFrameworkDesc.
  ///
  /// In en, this message translates to:
  /// **'Ahl-e-Sunnat wal Jamaat, Hanafi Fiqh, Barelvi Maslak'**
  String get religiousFrameworkDesc;

  /// No description provided for @references.
  ///
  /// In en, this message translates to:
  /// **'References'**
  String get references;

  /// No description provided for @referencesDesc.
  ///
  /// In en, this message translates to:
  /// **'Kanz-ul-Iman, Bahar-e-Shariat, Fatawa Razawiyya'**
  String get referencesDesc;

  /// No description provided for @disclaimer.
  ///
  /// In en, this message translates to:
  /// **'Disclaimer'**
  String get disclaimer;

  /// No description provided for @disclaimerDesc.
  ///
  /// In en, this message translates to:
  /// **'All religious content is placeholder. Consult a qualified Sunni Hanafi Barelvi scholar.'**
  String get disclaimerDesc;

  /// No description provided for @ringtonePickerComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Ringtone picker coming soon'**
  String get ringtonePickerComingSoon;

  /// No description provided for @permissionsChecked.
  ///
  /// In en, this message translates to:
  /// **'Permissions checked'**
  String get permissionsChecked;

  /// No description provided for @disablePauseConfirm.
  ///
  /// In en, this message translates to:
  /// **'Disable pause mode?'**
  String get disablePauseConfirm;

  /// No description provided for @disablePauseMode.
  ///
  /// In en, this message translates to:
  /// **'Disable Pause Mode'**
  String get disablePauseMode;

  /// No description provided for @enablePauseMode.
  ///
  /// In en, this message translates to:
  /// **'Enable Pause Mode'**
  String get enablePauseMode;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'Start Date'**
  String get startDate;

  /// No description provided for @durationDays.
  ///
  /// In en, this message translates to:
  /// **'Duration (Days)'**
  String get durationDays;

  /// No description provided for @noRoutineToday.
  ///
  /// In en, this message translates to:
  /// **'No Routine Today'**
  String get noRoutineToday;

  /// No description provided for @noRoutineTodayDesc.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have a routine set up for today'**
  String get noRoutineTodayDesc;

  /// No description provided for @todaysRoutine.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Routine'**
  String get todaysRoutine;

  /// No description provided for @allTasksCompleted.
  ///
  /// In en, this message translates to:
  /// **'All Tasks Completed'**
  String get allTasksCompleted;

  /// No description provided for @greatJob.
  ///
  /// In en, this message translates to:
  /// **'Great job!'**
  String get greatJob;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @prayerSettings.
  ///
  /// In en, this message translates to:
  /// **'Prayer Settings'**
  String get prayerSettings;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @setLocation.
  ///
  /// In en, this message translates to:
  /// **'Set Location'**
  String get setLocation;

  /// No description provided for @latitude.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get latitude;

  /// No description provided for @longitude.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get longitude;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @relativePosition.
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get relativePosition;

  /// No description provided for @selectFixedTime.
  ///
  /// In en, this message translates to:
  /// **'Select Fixed Time'**
  String get selectFixedTime;

  /// No description provided for @light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// No description provided for @dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// No description provided for @system.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// No description provided for @continueYesterday.
  ///
  /// In en, this message translates to:
  /// **'Continue from Yesterday'**
  String get continueYesterday;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {

  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'ur': {
  switch (locale.countryCode) {
    case 'IN': return AppLocalizationsUrIn();
   }
  break;
   }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'ur': return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}

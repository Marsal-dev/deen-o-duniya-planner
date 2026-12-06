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

  /// No description provided for @qiblaDirection.
  ///
  /// In en, this message translates to:
  /// **'Qibla Direction'**
  String get qiblaDirection;

  /// No description provided for @direction.
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get direction;

  /// No description provided for @distance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distance;

  /// No description provided for @kaaba.
  ///
  /// In en, this message translates to:
  /// **'Kaaba'**
  String get kaaba;

  /// No description provided for @makkah.
  ///
  /// In en, this message translates to:
  /// **'Makkah'**
  String get makkah;

  /// No description provided for @sunnahPrayers.
  ///
  /// In en, this message translates to:
  /// **'Sunnah Prayers'**
  String get sunnahPrayers;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View All'**
  String get viewAll;

  /// No description provided for @timeRemaining.
  ///
  /// In en, this message translates to:
  /// **'Time Remaining'**
  String get timeRemaining;

  /// No description provided for @prayerType.
  ///
  /// In en, this message translates to:
  /// **'Prayer Type'**
  String get prayerType;

  /// No description provided for @rakats.
  ///
  /// In en, this message translates to:
  /// **'Rakats'**
  String get rakats;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @setReminder.
  ///
  /// In en, this message translates to:
  /// **'Set Reminder'**
  String get setReminder;

  /// No description provided for @tasbih.
  ///
  /// In en, this message translates to:
  /// **'Tasbih'**
  String get tasbih;

  /// No description provided for @duas.
  ///
  /// In en, this message translates to:
  /// **'Duas'**
  String get duas;

  /// No description provided for @dailyAyah.
  ///
  /// In en, this message translates to:
  /// **'Daily Ayah'**
  String get dailyAyah;

  /// No description provided for @surahs.
  ///
  /// In en, this message translates to:
  /// **'Surahs'**
  String get surahs;

  /// No description provided for @bookmarks.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks'**
  String get bookmarks;

  /// No description provided for @noBookmarks.
  ///
  /// In en, this message translates to:
  /// **'No Bookmarks Yet'**
  String get noBookmarks;

  /// No description provided for @bookmarksDesc.
  ///
  /// In en, this message translates to:
  /// **'Bookmark verses to access them quickly'**
  String get bookmarksDesc;

  /// No description provided for @morningAzkar.
  ///
  /// In en, this message translates to:
  /// **'Morning Azkar'**
  String get morningAzkar;

  /// No description provided for @eveningAzkar.
  ///
  /// In en, this message translates to:
  /// **'Evening Azkar'**
  String get eveningAzkar;

  /// No description provided for @sleepAzkar.
  ///
  /// In en, this message translates to:
  /// **'Sleep Azkar'**
  String get sleepAzkar;

  /// No description provided for @progress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progress;

  /// No description provided for @complete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get complete;

  /// No description provided for @count.
  ///
  /// In en, this message translates to:
  /// **'Count'**
  String get count;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @tasbihComplete.
  ///
  /// In en, this message translates to:
  /// **'Tasbih Complete!'**
  String get tasbihComplete;

  /// No description provided for @tapToCountLongPressReset.
  ///
  /// In en, this message translates to:
  /// **'Tap to count, long press to reset'**
  String get tapToCountLongPressReset;

  /// No description provided for @quickTargets.
  ///
  /// In en, this message translates to:
  /// **'Quick Targets'**
  String get quickTargets;

  /// No description provided for @multipleCounters.
  ///
  /// In en, this message translates to:
  /// **'Multiple Counters'**
  String get multipleCounters;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @morningEvening.
  ///
  /// In en, this message translates to:
  /// **'Morning & Evening'**
  String get morningEvening;

  /// No description provided for @protection.
  ///
  /// In en, this message translates to:
  /// **'Protection'**
  String get protection;

  /// No description provided for @needsWishes.
  ///
  /// In en, this message translates to:
  /// **'Needs & Wishes'**
  String get needsWishes;

  /// No description provided for @forgiveness.
  ///
  /// In en, this message translates to:
  /// **'Forgiveness'**
  String get forgiveness;

  /// No description provided for @parentsFamily.
  ///
  /// In en, this message translates to:
  /// **'Parents & Family'**
  String get parentsFamily;

  /// No description provided for @noDuasInCategory.
  ///
  /// In en, this message translates to:
  /// **'No duas in this category yet'**
  String get noDuasInCategory;

  /// No description provided for @hijri.
  ///
  /// In en, this message translates to:
  /// **'Hijri'**
  String get hijri;

  /// No description provided for @gregorian.
  ///
  /// In en, this message translates to:
  /// **'Gregorian'**
  String get gregorian;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @islamicEvents.
  ///
  /// In en, this message translates to:
  /// **'Islamic Events'**
  String get islamicEvents;

  /// No description provided for @islamicNewYear.
  ///
  /// In en, this message translates to:
  /// **'Islamic New Year'**
  String get islamicNewYear;

  /// No description provided for @taziyah.
  ///
  /// In en, this message translates to:
  /// **'Taziyah'**
  String get taziyah;

  /// No description provided for @ashura.
  ///
  /// In en, this message translates to:
  /// **'Ashura'**
  String get ashura;

  /// No description provided for @arbaeen.
  ///
  /// In en, this message translates to:
  /// **'Arbaeen'**
  String get arbaeen;

  /// No description provided for @eidMiladUnNabi.
  ///
  /// In en, this message translates to:
  /// **'Eid Milad un Nabi ﷺ'**
  String get eidMiladUnNabi;

  /// No description provided for @ursGhausUlAzam.
  ///
  /// In en, this message translates to:
  /// **'Urs Ghaus ul Azam'**
  String get ursGhausUlAzam;

  /// No description provided for @startOfRajab.
  ///
  /// In en, this message translates to:
  /// **'Start of Rajab'**
  String get startOfRajab;

  /// No description provided for @shabEMeraj.
  ///
  /// In en, this message translates to:
  /// **'Shab-e-Meraj'**
  String get shabEMeraj;

  /// No description provided for @shabEBaraat.
  ///
  /// In en, this message translates to:
  /// **'Shab-e-Barat'**
  String get shabEBaraat;

  /// No description provided for @ramadanBegins.
  ///
  /// In en, this message translates to:
  /// **'Ramadan Begins'**
  String get ramadanBegins;

  /// No description provided for @laylatulQadr.
  ///
  /// In en, this message translates to:
  /// **'Laylatul Qadr'**
  String get laylatulQadr;

  /// No description provided for @eidUlFitr.
  ///
  /// In en, this message translates to:
  /// **'Eid ul Fitr'**
  String get eidUlFitr;

  /// No description provided for @dhulQadahBegins.
  ///
  /// In en, this message translates to:
  /// **'Dhul Qadah Begins'**
  String get dhulQadahBegins;

  /// No description provided for @dhulHijjahBegins.
  ///
  /// In en, this message translates to:
  /// **'Dhul Hijjah Begins'**
  String get dhulHijjahBegins;

  /// No description provided for @yaumAlTarwiyah.
  ///
  /// In en, this message translates to:
  /// **'Yaum al-Tarwiyah'**
  String get yaumAlTarwiyah;

  /// No description provided for @yaumAlArafah.
  ///
  /// In en, this message translates to:
  /// **'Yaum al-Arafah'**
  String get yaumAlArafah;

  /// No description provided for @eidUlAdha.
  ///
  /// In en, this message translates to:
  /// **'Eid ul Adha'**
  String get eidUlAdha;

  /// No description provided for @eidAlGhadir.
  ///
  /// In en, this message translates to:
  /// **'Eid al-Ghadir'**
  String get eidAlGhadir;

  /// No description provided for @ursDataGanjBakhsh.
  ///
  /// In en, this message translates to:
  /// **'Urs Data Ganj Bakhsh'**
  String get ursDataGanjBakhsh;

  /// No description provided for @ursAalaHazrat.
  ///
  /// In en, this message translates to:
  /// **'Urs Aala Hazrat'**
  String get ursAalaHazrat;

  /// No description provided for @ursKhwajaMoinuddinChishti.
  ///
  /// In en, this message translates to:
  /// **'Urs Khwaja Moinuddin Chishti'**
  String get ursKhwajaMoinuddinChishti;

  /// No description provided for @giyarweenSharif.
  ///
  /// In en, this message translates to:
  /// **'Giyarween Sharif'**
  String get giyarweenSharif;

  /// No description provided for @ursBibiFatima.
  ///
  /// In en, this message translates to:
  /// **'Urs Bibi Fatima'**
  String get ursBibiFatima;

  /// No description provided for @martyrdomImamHussain.
  ///
  /// In en, this message translates to:
  /// **'Martyrdom of Imam Hussain'**
  String get martyrdomImamHussain;

  /// No description provided for @dayBeforeAshura.
  ///
  /// In en, this message translates to:
  /// **'Day before Ashura'**
  String get dayBeforeAshura;

  /// No description provided for @fortyDaysAfterAshura.
  ///
  /// In en, this message translates to:
  /// **'40 days after Ashura'**
  String get fortyDaysAfterAshura;

  /// No description provided for @birthOfProphet.
  ///
  /// In en, this message translates to:
  /// **'Birth of Prophet Muhammad ﷺ'**
  String get birthOfProphet;

  /// No description provided for @hazratAbdulQadirJilani.
  ///
  /// In en, this message translates to:
  /// **'Hazrat Abdul Qadir Jilani'**
  String get hazratAbdulQadirJilani;

  /// No description provided for @sacredMonthBegins.
  ///
  /// In en, this message translates to:
  /// **'Sacred month begins'**
  String get sacredMonthBegins;

  /// No description provided for @nightOfAscension.
  ///
  /// In en, this message translates to:
  /// **'Night of Ascension'**
  String get nightOfAscension;

  /// No description provided for @nightOfForgiveness.
  ///
  /// In en, this message translates to:
  /// **'Night of Forgiveness'**
  String get nightOfForgiveness;

  /// No description provided for @firstFast.
  ///
  /// In en, this message translates to:
  /// **'First fast'**
  String get firstFast;

  /// No description provided for @nightOfPower.
  ///
  /// In en, this message translates to:
  /// **'Night of Power'**
  String get nightOfPower;

  /// No description provided for @festivalBreakingFast.
  ///
  /// In en, this message translates to:
  /// **'Festival of Breaking Fast'**
  String get festivalBreakingFast;

  /// No description provided for @sacredMonth.
  ///
  /// In en, this message translates to:
  /// **'Sacred month'**
  String get sacredMonth;

  /// No description provided for @hajjSeason.
  ///
  /// In en, this message translates to:
  /// **'Hajj season'**
  String get hajjSeason;

  /// No description provided for @hajjBegins.
  ///
  /// In en, this message translates to:
  /// **'Hajj begins'**
  String get hajjBegins;

  /// No description provided for @dayOfArafah.
  ///
  /// In en, this message translates to:
  /// **'Day of Arafah'**
  String get dayOfArafah;

  /// No description provided for @festivalOfSacrifice.
  ///
  /// In en, this message translates to:
  /// **'Festival of Sacrifice'**
  String get festivalOfSacrifice;

  /// No description provided for @eventOfGhadirKhumm.
  ///
  /// In en, this message translates to:
  /// **'Event of Ghadir Khumm'**
  String get eventOfGhadirKhumm;

  /// No description provided for @hazratAliHujwiri.
  ///
  /// In en, this message translates to:
  /// **'Hazrat Ali Hujwiri (Data Sahib)'**
  String get hazratAliHujwiri;

  /// No description provided for @imamAhmadRazaKhan.
  ///
  /// In en, this message translates to:
  /// **'Imam Ahmad Raza Khan Barelvi'**
  String get imamAhmadRazaKhan;

  /// No description provided for @gharibNawaz.
  ///
  /// In en, this message translates to:
  /// **'Gharib Nawaz Ajmer Sharif'**
  String get gharibNawaz;

  /// No description provided for @daughterOfProphet.
  ///
  /// In en, this message translates to:
  /// **'Daughter of Prophet ﷺ'**
  String get daughterOfProphet;

  /// No description provided for @arabicFont.
  ///
  /// In en, this message translates to:
  /// **'Arabic Font'**
  String get arabicFont;

  /// No description provided for @quranFont.
  ///
  /// In en, this message translates to:
  /// **'Quran Font'**
  String get quranFont;

  /// No description provided for @audioSettings.
  ///
  /// In en, this message translates to:
  /// **'Audio Settings'**
  String get audioSettings;

  /// No description provided for @masterVolume.
  ///
  /// In en, this message translates to:
  /// **'Master Volume'**
  String get masterVolume;

  /// No description provided for @adhanVolume.
  ///
  /// In en, this message translates to:
  /// **'Adhan Volume'**
  String get adhanVolume;

  /// No description provided for @azkarVolume.
  ///
  /// In en, this message translates to:
  /// **'Azkar Volume'**
  String get azkarVolume;

  /// No description provided for @tasbihVolume.
  ///
  /// In en, this message translates to:
  /// **'Tasbih Volume'**
  String get tasbihVolume;

  /// No description provided for @adhanEnabled.
  ///
  /// In en, this message translates to:
  /// **'Adhan Audio'**
  String get adhanEnabled;

  /// No description provided for @adhanEnabledDesc.
  ///
  /// In en, this message translates to:
  /// **'Enable/disable adhan audio playback'**
  String get adhanEnabledDesc;

  /// No description provided for @azkarEnabled.
  ///
  /// In en, this message translates to:
  /// **'Azkar Audio'**
  String get azkarEnabled;

  /// No description provided for @azkarEnabledDesc.
  ///
  /// In en, this message translates to:
  /// **'Enable/disable azkar audio playback'**
  String get azkarEnabledDesc;

  /// No description provided for @tasbihEnabled.
  ///
  /// In en, this message translates to:
  /// **'Tasbih Audio'**
  String get tasbihEnabled;

  /// No description provided for @tasbihEnabledDesc.
  ///
  /// In en, this message translates to:
  /// **'Enable/disable tasbih audio feedback'**
  String get tasbihEnabledDesc;

  /// No description provided for @adhanSound.
  ///
  /// In en, this message translates to:
  /// **'Adhan Sound'**
  String get adhanSound;

  /// No description provided for @playInBackground.
  ///
  /// In en, this message translates to:
  /// **'Play in Background'**
  String get playInBackground;

  /// No description provided for @playInBackgroundDesc.
  ///
  /// In en, this message translates to:
  /// **'Continue audio when app is minimized'**
  String get playInBackgroundDesc;

  /// No description provided for @privacySecurity.
  ///
  /// In en, this message translates to:
  /// **'Privacy & Security'**
  String get privacySecurity;

  /// No description provided for @appLock.
  ///
  /// In en, this message translates to:
  /// **'App Lock'**
  String get appLock;

  /// No description provided for @changePin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get changePin;

  /// No description provided for @changePinDesc.
  ///
  /// In en, this message translates to:
  /// **'Change your app lock PIN'**
  String get changePinDesc;

  /// No description provided for @biometricLock.
  ///
  /// In en, this message translates to:
  /// **'Biometric Lock'**
  String get biometricLock;

  /// No description provided for @autoLockTimeout.
  ///
  /// In en, this message translates to:
  /// **'Auto Lock Timeout'**
  String get autoLockTimeout;

  /// No description provided for @setPin.
  ///
  /// In en, this message translates to:
  /// **'Set PIN'**
  String get setPin;

  /// No description provided for @enterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter PIN'**
  String get enterPin;

  /// No description provided for @confirmPin.
  ///
  /// In en, this message translates to:
  /// **'Confirm PIN'**
  String get confirmPin;

  /// No description provided for @enterCurrentPin.
  ///
  /// In en, this message translates to:
  /// **'Enter Current PIN'**
  String get enterCurrentPin;

  /// No description provided for @pin.
  ///
  /// In en, this message translates to:
  /// **'PIN'**
  String get pin;

  /// No description provided for @pinsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'PINs do not match'**
  String get pinsDoNotMatch;

  /// No description provided for @pinSetSuccess.
  ///
  /// In en, this message translates to:
  /// **'PIN set successfully'**
  String get pinSetSuccess;

  /// No description provided for @pinRemoved.
  ///
  /// In en, this message translates to:
  /// **'PIN removed'**
  String get pinRemoved;

  /// No description provided for @pinChanged.
  ///
  /// In en, this message translates to:
  /// **'PIN changed successfully'**
  String get pinChanged;

  /// No description provided for @invalidPinChange.
  ///
  /// In en, this message translates to:
  /// **'Invalid PIN or PINs do not match'**
  String get invalidPinChange;

  /// No description provided for @incorrectPin.
  ///
  /// In en, this message translates to:
  /// **'Incorrect PIN'**
  String get incorrectPin;

  /// No description provided for @removePin.
  ///
  /// In en, this message translates to:
  /// **'Remove PIN'**
  String get removePin;

  /// No description provided for @shareBackup.
  ///
  /// In en, this message translates to:
  /// **'Share Backup'**
  String get shareBackup;

  /// No description provided for @shareBackupDesc.
  ///
  /// In en, this message translates to:
  /// **'Share backup file via other apps'**
  String get shareBackupDesc;

  /// No description provided for @manageBackups.
  ///
  /// In en, this message translates to:
  /// **'Manage Backups'**
  String get manageBackups;

  /// No description provided for @manageBackupsDesc.
  ///
  /// In en, this message translates to:
  /// **'View and delete local backup files'**
  String get manageBackupsDesc;

  /// No description provided for @autoBackup.
  ///
  /// In en, this message translates to:
  /// **'Auto Backup'**
  String get autoBackup;

  /// No description provided for @enabled.
  ///
  /// In en, this message translates to:
  /// **'Enabled'**
  String get enabled;

  /// No description provided for @disabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get disabled;

  /// No description provided for @tasbihSettings.
  ///
  /// In en, this message translates to:
  /// **'Tasbih Settings'**
  String get tasbihSettings;

  /// No description provided for @hapticFeedback.
  ///
  /// In en, this message translates to:
  /// **'Haptic Feedback'**
  String get hapticFeedback;

  /// No description provided for @hapticFeedbackDesc.
  ///
  /// In en, this message translates to:
  /// **'Vibration on tasbih count'**
  String get hapticFeedbackDesc;

  /// No description provided for @sound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get sound;

  /// No description provided for @soundDesc.
  ///
  /// In en, this message translates to:
  /// **'Audio feedback on tasbih count'**
  String get soundDesc;

  /// No description provided for @keepScreenOn.
  ///
  /// In en, this message translates to:
  /// **'Keep Screen On'**
  String get keepScreenOn;

  /// No description provided for @keepScreenOnDesc.
  ///
  /// In en, this message translates to:
  /// **'Prevent screen timeout during tasbih'**
  String get keepScreenOnDesc;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @currentPin.
  ///
  /// In en, this message translates to:
  /// **'Current PIN'**
  String get currentPin;

  /// No description provided for @newPin.
  ///
  /// In en, this message translates to:
  /// **'New PIN'**
  String get newPin;

  /// No description provided for @noBackupsFound.
  ///
  /// In en, this message translates to:
  /// **'No backups found'**
  String get noBackupsFound;

  /// No description provided for @clearAllDataFinalConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete ALL your data. This action cannot be undone.'**
  String get clearAllDataFinalConfirm;

  /// No description provided for @allDataCleared.
  ///
  /// In en, this message translates to:
  /// **'All data has been cleared'**
  String get allDataCleared;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @chartComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Chart coming soon'**
  String get chartComingSoon;

  /// No description provided for @noDataAvailable.
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get noDataAvailable;

  /// No description provided for @totalExpenses.
  ///
  /// In en, this message translates to:
  /// **'Total Expenses'**
  String get totalExpenses;

  /// No description provided for @expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenses;

  /// No description provided for @tasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasks;

  /// No description provided for @water.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get water;

  /// No description provided for @weeklyProgress.
  ///
  /// In en, this message translates to:
  /// **'Weekly Progress'**
  String get weeklyProgress;

  /// No description provided for @week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get week;

  /// No description provided for @noExpenseData.
  ///
  /// In en, this message translates to:
  /// **'No expense data available'**
  String get noExpenseData;

  /// No description provided for @moneyTaken.
  ///
  /// In en, this message translates to:
  /// **'Money Taken'**
  String get moneyTaken;

  /// No description provided for @dueDate.
  ///
  /// In en, this message translates to:
  /// **'Due Date'**
  String get dueDate;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @taskCompletion.
  ///
  /// In en, this message translates to:
  /// **'Task Completion'**
  String get taskCompletion;

  /// No description provided for @waterIntake.
  ///
  /// In en, this message translates to:
  /// **'Water Intake'**
  String get waterIntake;

  /// No description provided for @waterStreak.
  ///
  /// In en, this message translates to:
  /// **'Water Streak'**
  String get waterStreak;

  /// No description provided for @exerciseStreak.
  ///
  /// In en, this message translates to:
  /// **'Exercise Streak'**
  String get exerciseStreak;

  /// No description provided for @prayerStreak.
  ///
  /// In en, this message translates to:
  /// **'Prayer Streak'**
  String get prayerStreak;

  /// No description provided for @fastingStreak.
  ///
  /// In en, this message translates to:
  /// **'Fasting Streak'**
  String get fastingStreak;

  /// No description provided for @tasbihStreak.
  ///
  /// In en, this message translates to:
  /// **'Tasbih Streak'**
  String get tasbihStreak;

  /// No description provided for @totalDhikr.
  ///
  /// In en, this message translates to:
  /// **'Total Dhikr'**
  String get totalDhikr;

  /// No description provided for @streak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get streak;

  /// No description provided for @weeklyTrend.
  ///
  /// In en, this message translates to:
  /// **'Weekly Trend'**
  String get weeklyTrend;

  /// No description provided for @fasts.
  ///
  /// In en, this message translates to:
  /// **'fasts'**
  String get fasts;

  /// No description provided for @quranProgress.
  ///
  /// In en, this message translates to:
  /// **'Quran Progress'**
  String get quranProgress;

  /// No description provided for @bookmarksSaved.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks Saved'**
  String get bookmarksSaved;

  /// No description provided for @prayerCompletion.
  ///
  /// In en, this message translates to:
  /// **'Prayer Completion'**
  String get prayerCompletion;

  /// No description provided for @fastingCompletion.
  ///
  /// In en, this message translates to:
  /// **'Fasting Completion'**
  String get fastingCompletion;

  /// No description provided for @todo.
  ///
  /// In en, this message translates to:
  /// **'To-Do'**
  String get todo;

  /// No description provided for @timer.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get timer;

  /// No description provided for @sleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get sleep;

  /// No description provided for @medicine.
  ///
  /// In en, this message translates to:
  /// **'Medicine'**
  String get medicine;

  /// No description provided for @loans.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get loans;

  /// No description provided for @worldly.
  ///
  /// In en, this message translates to:
  /// **'Worldly Life'**
  String get worldly;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @pendingTasks.
  ///
  /// In en, this message translates to:
  /// **'Pending Tasks'**
  String get pendingTasks;

  /// No description provided for @completedTasks.
  ///
  /// In en, this message translates to:
  /// **'Completed Tasks'**
  String get completedTasks;

  /// No description provided for @noTodosYet.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet'**
  String get noTodosYet;

  /// No description provided for @addTodo.
  ///
  /// In en, this message translates to:
  /// **'Add Task'**
  String get addTodo;

  /// No description provided for @editTodo.
  ///
  /// In en, this message translates to:
  /// **'Edit Task'**
  String get editTodo;

  /// No description provided for @title.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get title;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @priority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get priority;

  /// No description provided for @low.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get low;

  /// No description provided for @medium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get medium;

  /// No description provided for @high.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get high;

  /// No description provided for @pomodoro.
  ///
  /// In en, this message translates to:
  /// **'Pomodoro'**
  String get pomodoro;

  /// No description provided for @shortBreak.
  ///
  /// In en, this message translates to:
  /// **'Short Break'**
  String get shortBreak;

  /// No description provided for @longBreak.
  ///
  /// In en, this message translates to:
  /// **'Long Break'**
  String get longBreak;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// No description provided for @running.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get running;

  /// No description provided for @finished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get finished;

  /// No description provided for @tapToStart.
  ///
  /// In en, this message translates to:
  /// **'Tap to Start'**
  String get tapToStart;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @customTimer.
  ///
  /// In en, this message translates to:
  /// **'Custom Timer'**
  String get customTimer;

  /// No description provided for @todayEntries.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Entries'**
  String get todayEntries;

  /// No description provided for @totalMinutes.
  ///
  /// In en, this message translates to:
  /// **'Total Minutes'**
  String get totalMinutes;

  /// No description provided for @caloriesBurned.
  ///
  /// In en, this message translates to:
  /// **'Calories Burned'**
  String get caloriesBurned;

  /// No description provided for @todayWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Workouts'**
  String get todayWorkouts;

  /// No description provided for @addExercise.
  ///
  /// In en, this message translates to:
  /// **'Add Exercise'**
  String get addExercise;

  /// No description provided for @editExercise.
  ///
  /// In en, this message translates to:
  /// **'Edit Exercise'**
  String get editExercise;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @calories.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get calories;

  /// No description provided for @totalSleep.
  ///
  /// In en, this message translates to:
  /// **'Total Sleep'**
  String get totalSleep;

  /// No description provided for @target.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get target;

  /// No description provided for @sleepRecords.
  ///
  /// In en, this message translates to:
  /// **'Sleep Records'**
  String get sleepRecords;

  /// No description provided for @addSleep.
  ///
  /// In en, this message translates to:
  /// **'Add Sleep'**
  String get addSleep;

  /// No description provided for @editSleep.
  ///
  /// In en, this message translates to:
  /// **'Edit Sleep'**
  String get editSleep;

  /// No description provided for @sleepTime.
  ///
  /// In en, this message translates to:
  /// **'Sleep Time'**
  String get sleepTime;

  /// No description provided for @wakeTime.
  ///
  /// In en, this message translates to:
  /// **'Wake Time'**
  String get wakeTime;

  /// No description provided for @todayMedicines.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Medicines'**
  String get todayMedicines;

  /// No description provided for @addMedicine.
  ///
  /// In en, this message translates to:
  /// **'Add Medicine'**
  String get addMedicine;

  /// No description provided for @editMedicine.
  ///
  /// In en, this message translates to:
  /// **'Edit Medicine'**
  String get editMedicine;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @dosage.
  ///
  /// In en, this message translates to:
  /// **'Dosage'**
  String get dosage;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @frequencyHours.
  ///
  /// In en, this message translates to:
  /// **'Frequency (Hours)'**
  String get frequencyHours;

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get hours;

  /// No description provided for @todayExpenses.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Expenses'**
  String get todayExpenses;

  /// No description provided for @byCategory.
  ///
  /// In en, this message translates to:
  /// **'By Category'**
  String get byCategory;

  /// No description provided for @allExpenses.
  ///
  /// In en, this message translates to:
  /// **'All Expenses'**
  String get allExpenses;

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add Expense'**
  String get addExpense;

  /// No description provided for @editExpense.
  ///
  /// In en, this message translates to:
  /// **'Edit Expense'**
  String get editExpense;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @moneyGiven.
  ///
  /// In en, this message translates to:
  /// **'Money Given'**
  String get moneyGiven;

  /// No description provided for @moneyGivenList.
  ///
  /// In en, this message translates to:
  /// **'Money Given List'**
  String get moneyGivenList;

  /// No description provided for @moneyTakenList.
  ///
  /// In en, this message translates to:
  /// **'Money Taken List'**
  String get moneyTakenList;

  /// No description provided for @remaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get remaining;

  /// No description provided for @personName.
  ///
  /// In en, this message translates to:
  /// **'Person Name'**
  String get personName;

  /// No description provided for @totalAmount.
  ///
  /// In en, this message translates to:
  /// **'Total Amount'**
  String get totalAmount;

  /// No description provided for @paidAmount.
  ///
  /// In en, this message translates to:
  /// **'Paid Amount'**
  String get paidAmount;

  /// No description provided for @addLoan.
  ///
  /// In en, this message translates to:
  /// **'Add Loan'**
  String get addLoan;

  /// No description provided for @editLoan.
  ///
  /// In en, this message translates to:
  /// **'Edit Loan'**
  String get editLoan;

  /// No description provided for @set.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get set;

  /// No description provided for @taken.
  ///
  /// In en, this message translates to:
  /// **'Taken'**
  String get taken;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @muhasaba.
  ///
  /// In en, this message translates to:
  /// **'Muhasaba'**
  String get muhasaba;

  /// No description provided for @weeklyReport.
  ///
  /// In en, this message translates to:
  /// **'Weekly Report'**
  String get weeklyReport;

  /// No description provided for @monthlyReport.
  ///
  /// In en, this message translates to:
  /// **'Monthly Report'**
  String get monthlyReport;

  /// No description provided for @playAudio.
  ///
  /// In en, this message translates to:
  /// **'Play Audio'**
  String get playAudio;

  /// No description provided for @bookmark.
  ///
  /// In en, this message translates to:
  /// **'Bookmark'**
  String get bookmark;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @resetAll.
  ///
  /// In en, this message translates to:
  /// **'Reset All'**
  String get resetAll;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Export Data'**
  String get exportData;

  /// No description provided for @resetAllCounters.
  ///
  /// In en, this message translates to:
  /// **'Reset All Counters'**
  String get resetAllCounters;

  /// No description provided for @resetAllConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to reset all counters?'**
  String get resetAllConfirmation;

  /// No description provided for @dataExported.
  ///
  /// In en, this message translates to:
  /// **'Data exported successfully'**
  String get dataExported;

  /// No description provided for @deleteCounterConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Delete this counter?'**
  String get deleteCounterConfirmation;

  /// No description provided for @addNewCounter.
  ///
  /// In en, this message translates to:
  /// **'Add New Counter'**
  String get addNewCounter;

  /// No description provided for @noCountersYet.
  ///
  /// In en, this message translates to:
  /// **'No counters yet'**
  String get noCountersYet;

  /// No description provided for @addFirstCounter.
  ///
  /// In en, this message translates to:
  /// **'Add First Counter'**
  String get addFirstCounter;

  /// No description provided for @decrement.
  ///
  /// In en, this message translates to:
  /// **'Decrement'**
  String get decrement;

  /// No description provided for @targetReached.
  ///
  /// In en, this message translates to:
  /// **'Target Reached!'**
  String get targetReached;

  /// No description provided for @nextAyah.
  ///
  /// In en, this message translates to:
  /// **'Next Ayah'**
  String get nextAyah;

  /// No description provided for @arabicText.
  ///
  /// In en, this message translates to:
  /// **'Arabic Text'**
  String get arabicText;

  /// No description provided for @urduTranslation.
  ///
  /// In en, this message translates to:
  /// **'Urdu Translation'**
  String get urduTranslation;

  /// No description provided for @transliteration.
  ///
  /// In en, this message translates to:
  /// **'Transliteration'**
  String get transliteration;

  /// No description provided for @vibration.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get vibration;

  /// No description provided for @heavy.
  ///
  /// In en, this message translates to:
  /// **'Heavy'**
  String get heavy;

  /// No description provided for @deleteCounter.
  ///
  /// In en, this message translates to:
  /// **'Delete Counter'**
  String get deleteCounter;

  /// No description provided for @juz.
  ///
  /// In en, this message translates to:
  /// **'Juz'**
  String get juz;

  /// No description provided for @translation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get translation;

  /// No description provided for @increaseFont.
  ///
  /// In en, this message translates to:
  /// **'Increase Font'**
  String get increaseFont;

  /// No description provided for @decreaseFont.
  ///
  /// In en, this message translates to:
  /// **'Decrease Font'**
  String get decreaseFont;

  /// No description provided for @nightMode.
  ///
  /// In en, this message translates to:
  /// **'Night Mode'**
  String get nightMode;

  /// No description provided for @previousAyah.
  ///
  /// In en, this message translates to:
  /// **'Previous Ayah'**
  String get previousAyah;

  /// No description provided for @searchQuran.
  ///
  /// In en, this message translates to:
  /// **'Search Quran'**
  String get searchQuran;

  /// No description provided for @ayahs.
  ///
  /// In en, this message translates to:
  /// **'Ayahs'**
  String get ayahs;

  /// No description provided for @page.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get page;

  /// No description provided for @ayah.
  ///
  /// In en, this message translates to:
  /// **'Ayah'**
  String get ayah;

  /// No description provided for @noResultsFound.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get noResultsFound;

  /// No description provided for @tasbihDesc.
  ///
  /// In en, this message translates to:
  /// **'Multiple dhikr counters with targets'**
  String get tasbihDesc;

  /// No description provided for @duasDesc.
  ///
  /// In en, this message translates to:
  /// **'Categorized duas with Urdu & Roman Urdu'**
  String get duasDesc;

  /// No description provided for @calendarDesc.
  ///
  /// In en, this message translates to:
  /// **'Hijri calendar with Islamic events'**
  String get calendarDesc;

  /// No description provided for @quranDesc.
  ///
  /// In en, this message translates to:
  /// **'Read Quran with translation & transliteration'**
  String get quranDesc;

  /// No description provided for @azkarDesc.
  ///
  /// In en, this message translates to:
  /// **'Morning, evening & sleep azkar with audio'**
  String get azkarDesc;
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

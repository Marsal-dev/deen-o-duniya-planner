import 'package:flutter/material.dart';

class AppConstants {
  static const String appName = 'Deen o Duniya Planner';
  static const String appNameUrdu = 'دین و دنیا پلینر';
  static const String packageName = 'com.deenoduniya.planner';

  static const List<Locale> supportedLocales = [
    Locale('en', 'US'),
    Locale('ur', 'PK'),
    Locale('ur', 'IN'), // Roman Urdu uses same locale but different fonts
  ];

  static const List<String> supportedLanguages = ['English', 'اردو', 'Roman Urdu'];

  // Prayer names
  static const List<String> prayerNamesEn = [
    'Fajr', 'Sunrise', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'
  ];
  static const List<String> prayerNamesUrdu = [
    'فجر', 'طلوع آفتاب', 'ظہر', 'عصر', 'مغرب', 'عشاء'
  ];
  static const List<String> prayerNamesRoman = [
    'Fajr', 'Tulu', 'Zohr', 'Asr', 'Maghrib', 'Isha'
  ];

  // Sunnah/Nawafil prayers
  static const List<String> sunnahPrayersEn = [
    'Fajr Sunnah (2)',
    'Dhuhr Sunnah Muakkadah (4+2)',
    'Asr Sunnah Ghair Muakkadah (4)',
    'Maghrib Sunnah Muakkadah (2)',
    'Isha Sunnah Muakkadah (2)',
    'Witr Wajib (3)',
    'Tahajjud (8)',
    'Ishraq (2-4)',
    'Chasht (4-8)',
    'Salat uz Zawal (4)',
    'Awwabin (6-20)',
    'Salat ut Tasbeeh (4)',
    'Taraweeh (20)',
    'Jumma (2 Khutbah + 2 Farz + 4+2 Sunnah + 2 Nafl)',
    'Eid (2 Rakats + 6 Takbeerat)',
  ];
  static const List<String> sunnahPrayersUrdu = [
    'فجر سنة (۲)',
    'ظہر سنة مؤکدہ (۴+۲)',
    'عصر سنة غیر مؤکدہ (۴)',
    'مغرب سنة مؤکدہ (۲)',
    'عشاء سنة مؤکدہ (۲)',
    'وتر واجب (۳)',
    'تهجد (۸)',
    'اشراق (۲-۴)',
    'چاشت (۴-۸)',
    'صلۃ الزوال (۴)',
    'اوابین (۶-۲۰)',
    'صلۃ التسبیح (۴)',
    'تراویح (۲۰)',
    'جمعرہ (۲ خطبہ + ۲ فرض + ۴+۲ سنة + ۲ نفل)',
    'عید (۲ رکعت + ۶ تکبیرات)',
  ];
  static const List<String> sunnahPrayersRoman = [
    'Fajr Sunnat (2)',
    'Zohr Sunnat Muakkadah (4+2)',
    'Asr Sunnat Ghair Muakkadah (4)',
    'Maghrib Sunnat Muakkadah (2)',
    'Isha Sunnat Muakkadah (2)',
    'Witr Wajib (3)',
    'Tahajjud (8)',
    'Ishraq (2-4)',
    'Chasht (4-8)',
    'Salat uz Zawal (4)',
    'Awwabin (6-20)',
    'Salat ut Tasbeeh (4)',
    'Taraweeh (20)',
    'Juma (2 Khutbah + 2 Farz + 4+2 Sunnat + 2 Nafl)',
    'Eid (2 Rakat + 6 Takbeerat)',
  ];

  // Islamic months
  static const List<String> hijriMonthsEn = [
    'Muharram', 'Safar', 'Rabi al-Awwal', 'Rabi al-Thani',
    'Jumada al-Awwal', 'Jumada al-Thani', 'Rajab', 'Sha\'ban',
    'Ramadan', 'Shawwal', 'Dhu al-Qi\'dah', 'Dhu al-Hijjah'
  ];
  static const List<String> hijriMonthsUrdu = [
    'محرم', 'صفر', 'ربیع الاول', 'ربیع الثانی',
    'جمادی الاول', 'جمادی الثانی', 'رجب', 'شعبان',
    'رمضان', 'شوال', 'ذوالقعدہ', 'ذوالحجہ'
  ];
  static const List<String> hijriMonthsRoman = [
    'Muharram', 'Safar', 'Rabi ul Awwal', 'Rabi us Sani',
    'Jamadi ul Awwal', 'Jamadi us Sani', 'Rajab', 'Shaban',
    'Ramzan', 'Shawwal', 'Zil Qadah', 'Zil Hajj'
  ];

  // Islamic events
  static const Map<String, List<IslamicEvent>> islamicEvents = {
    'en': [
      IslamicEvent('Islamic New Year', '1 Muharram', 'Hijri New Year'),
      IslamicEvent('Ashura', '10 Muharram', 'Day of Ashura'),
      IslamicEvent('Urs Data Ganj Bakhsh', '20 Safar', 'Death anniversary of Data Ganj Bakhsh'),
      IslamicEvent('Urs Aala Hazrat', '25 Safar', 'Death anniversary of Imam Ahmed Raza Khan'),
      IslamicEvent('Eid Milad-un-Nabi', '12 Rabi al-Awwal', 'Birth of Prophet Muhammad ﷺ'),
      IslamicEvent('Giyarween Shareef', '11 Rabi al-Thani', 'Anniversary of Abdul Qadir Jilani'),
      IslamicEvent('Urs Khwaja Gharib Nawaz', '6 Rajab', 'Death anniversary of Khwaja Moinuddin Chishti'),
      IslamicEvent('Shab-e-Meraj', '27 Rajab', 'Night of Ascension'),
      IslamicEvent('Shab-e-Barat', '15 Sha\'ban', 'Night of Forgiveness'),
      IslamicEvent('Ramadan Begins', '1 Ramadan', 'Start of fasting month'),
      IslamicEvent('Laylat ul-Qadr (21st)', '21 Ramadan', 'Night of Power'),
      IslamicEvent('Laylat ul-Qadr (23rd)', '23 Ramadan', 'Night of Power'),
      IslamicEvent('Laylat ul-Qadr (25th)', '25 Ramadan', 'Night of Power'),
      IslamicEvent('Laylat ul-Qadr (27th)', '27 Ramadan', 'Night of Power'),
      IslamicEvent('Laylat ul-Qadr (29th)', '29 Ramadan', 'Night of Power'),
      IslamicEvent('Eid ul-Fitr', '1 Shawwal', 'Festival of Breaking Fast'),
      IslamicEvent('Hajj Days Begin', '8 Dhu al-Hijjah', 'Start of Hajj'),
      IslamicEvent('Day of Arafah', '9 Dhu al-Hijjah', 'Day of Arafah'),
      IslamicEvent('Eid ul-Adha', '10 Dhu al-Hijjah', 'Festival of Sacrifice'),
      IslamicEvent('Days of Tashriq', '11-13 Dhu al-Hijjah', 'Days of Tashriq'),
      IslamicEvent('Martyrdom of Abu Bakr', '22 Jumada al-Thani', 'First Caliph'),
      IslamicEvent('Martyrdom of Umar', '26 Dhu al-Hijjah', 'Second Caliph'),
      IslamicEvent('Martyrdom of Uthman', '18 Dhu al-Hijjah', 'Third Caliph'),
      IslamicEvent('Martyrdom of Ali', '21 Ramadan', 'Fourth Caliph'),
      IslamicEvent('Birth of Fatima', '20 Jumada al-Thani', 'Daughter of Prophet ﷺ'),
      IslamicEvent('Birth of Hasan', '15 Ramadan', 'Grandson of Prophet ﷺ'),
      IslamicEvent('Birth of Husayn', '3 Sha\'ban', 'Grandson of Prophet ﷺ'),
    ],
    'ur': [
      IslamicEvent('ہجری نیا سال', '۱ محرم', 'ہجری نیا سال'),
      IslamicEvent('عاشورہ', '۱۰ محرم', 'یوم عاشورہ'),
      IslamicEvent('عرس داتا گنج بخش', '۲۰ صفر', 'داتا گنج بخش کا عرس'),
      IslamicEvent('عرس اعلیٰ حاضرت', '۲۵ صفر', 'امام احمد رضا خان کا عرس'),
      IslamicEvent('عید میلاد النبی', '۱۲ ربیع الاول', 'حضور ﷺ کی ولادت'),
      IslamicEvent('گیارویں شریف', '۱۱ ربیع الثانی', 'حضرت عبدالقادر جیلانی کا عرس'),
      IslamicEvent('عرس خواجہ غریب نواز', '۶ رجب', 'خواجہ معین الدین چشتی کا عرس'),
      IslamicEvent('شب معراج', '۲۷ رجب', 'شب معراج'),
      IslamicEvent('شب برات', '۱۵ شعبان', 'مغفirat کی رات'),
      IslamicEvent('رمضان کا آغاز', '۱ رمضان', 'رۆزے کا مہینہ شروع'),
      IslamicEvent('شہبت القدر (۲۱)', '۲۱ رمضان', 'شہبت القدر'),
      IslamicEvent('شہبت القدر (۲۳)', '۲۳ رمضان', 'شہبت القدر'),
      IslamicEvent('شہبت القدر (۲۵)', '۲۵ رمضان', 'شہبت القدر'),
      IslamicEvent('شہبت القدر (۲۷)', '۲۷ رمضان', 'شہبت القدر'),
      IslamicEvent('شہبت القدر (۲۹)', '۲۹ رمضان', 'شہبت القدر'),
      IslamicEvent('عید الفطر', '۱ شوال', 'عید الفطر'),
      IslamicEvent('حج کے دن کا آغاز', '۸ ذوالحجہ', 'حج کے دن کا آغاز'),
      IslamicEvent('یوم عرفہ', '۹ ذوالحجہ', 'یوم عرفہ'),
      IslamicEvent('عید الاضحیٰ', '۱۰ ذوالحجہ', 'عید الاضحیٰ'),
      IslamicEvent('ایام تشریق', '۱۱-۱۳ ذوالحجہ', 'ایام تشریق'),
      IslamicEvent('شہادت ابو بکر', '۲۲ جمادی الثانی', 'پہلا خلیفہ'),
      IslamicEvent('شہادت عمر', '۲۶ ذوالحجہ', 'دوسرا خلیفہ'),
      IslamicEvent('شہادت عثمان', '۱۸ ذوالحجہ', 'تیسرا خلیفہ'),
      IslamicEvent('شہادت علی', '۲۱ رمضان', 'چوتھا خلیفہ'),
      IslamicEvent('ولادت فاطمہ', '۲۰ جمادی الثانی', 'حضور ﷺ کی بیٹی'),
      IslamicEvent('ولادت حسن', '۱۵ رمضان', 'حضور ﷺ کے نواسے'),
      IslamicEvent('ولادت حسین', '۳ شعبان', 'حضور ﷺ کے نواسے'),
    ],
    'roman': [
      IslamicEvent('Hijri Naya Saal', '1 Muharram', 'Hijri New Year'),
      IslamicEvent('Ashura', '10 Muharram', 'Youm-e-Ashura'),
      IslamicEvent('Urs Data Ganj Bakhsh', '20 Safar', 'Data Ganj Bakhsh ka Urs'),
      IslamicEvent('Urs Aala Hazrat', '25 Safar', 'Imam Ahmed Raza Khan ka Urs'),
      IslamicEvent('Eid Milad-un-Nabi', '12 Rabi ul Awwal', 'Hazoor ﷺ ki Wiladat'),
      IslamicEvent('Giyarween Shareef', '11 Rabi us Sani', 'Hazrat Abdul Qadir Jilani ka Urs'),
      IslamicEvent('Urs Khwaja Gharib Nawaz', '6 Rajab', 'Khwaja Moinuddin Chishti ka Urs'),
      IslamicEvent('Shab-e-Meraj', '27 Rajab', 'Shab-e-Meraj'),
      IslamicEvent('Shab-e-Barat', '15 Shaban', 'Maghfirat ki Raat'),
      IslamicEvent('Ramzan ka Aaghaz', '1 Ramzan', 'Rozey ka mahina shuru'),
      IslamicEvent('Shab-e-Qadr (21)', '21 Ramzan', 'Shab-e-Qadr'),
      IslamicEvent('Shab-e-Qadr (23)', '23 Ramzan', 'Shab-e-Qadr'),
      IslamicEvent('Shab-e-Qadr (25)', '25 Ramzan', 'Shab-e-Qadr'),
      IslamicEvent('Shab-e-Qadr (27)', '27 Ramzan', 'Shab-e-Qadr'),
      IslamicEvent('Shab-e-Qadr (29)', '29 Ramzan', 'Shab-e-Qadr'),
      IslamicEvent('Eid ul-Fitr', '1 Shawwal', 'Eid ul-Fitr'),
      IslamicEvent('Hajj ke Din ka Aaghaz', '8 Zil Hajj', 'Hajj ke din ka aaghaz'),
      IslamicEvent('Youm-e-Arafah', '9 Zil Hajj', 'Youm-e-Arafah'),
      IslamicEvent('Eid ul-Adha', '10 Zil Hajj', 'Eid ul-Adha'),
      IslamicEvent('Ayyam-e-Tashriq', '11-13 Zil Hajj', 'Ayyam-e-Tashriq'),
      IslamicEvent('Shahadat Abu Bakr', '22 Jamadi us Sani', 'Pehla Khalifa'),
      IslamicEvent('Shahadat Umar', '26 Zil Hajj', 'Doosra Khalifa'),
      IslamicEvent('Shahadat Usman', '18 Zil Hajj', 'Teesra Khalifa'),
      IslamicEvent('Shahadat Ali', '21 Ramzan', 'Chautha Khalifa'),
      IslamicEvent('Wiladat Fatima', '20 Jamadi us Sani', 'Hazoor ﷺ ki beti'),
      IslamicEvent('Wiladat Hasan', '15 Ramzan', 'Hazoor ﷺ ke nawase'),
      IslamicEvent('Wiladat Husayn', '3 Shaban', 'Hazoor ﷺ ke nawase'),
    ],
  };

  // Calculation methods
  static const Map<String, String> calculationMethods = {
    'karachi': 'University of Islamic Sciences, Karachi',
    'isna': 'Islamic Society of North America (ISNA)',
    'mwl': 'Muslim World League (MWL)',
    'makkah': 'Umm al-Qura University, Makkah',
    'egypt': 'Egyptian General Authority of Survey',
    'tehran': 'Institute of Geophysics, University of Tehran',
    'jafari': 'Shia Ithna-Ashari (Jafari)',
  };
  static const String defaultCalculationMethod = 'karachi';

  // Asr methods
  static const Map<String, String> asrMethods = {
    'standard': 'Standard (Shadow 1x)',
    'hanafi': 'Hanafi (Shadow 2x)',
  };
  static const String defaultAsrMethod = 'hanafi';

  // Notification types
  static const List<NotificationType> notificationTypes = [
    NotificationType.fullScreen,
    NotificationType.normal,
    NotificationType.vibrationOnly,
    NotificationType.silent,
  ];

  // Task status
  static const List<TaskStatus> taskStatuses = [
    TaskStatus.pending,
    TaskStatus.done,
    TaskStatus.skipped,
    TaskStatus.later,
  ];

  // Routine types
  static const List<RoutineType> routineTypes = [
    RoutineType.continueYesterday,
    RoutineType.newRoutine,
    RoutineType.weekdayTemplate,
  ];

  // Colors - Green and Golden theme
  static const Color primaryGreen = Color(0xFF1B5E20);
  static const Color primaryGreenLight = Color(0xFF2E7D32);
  static const Color primaryGreenDark = Color(0xFF103D14);
  static const Color accentGold = Color(0xFFFFB300);
  static const Color accentGoldDark = Color(0xFFF57F17);
  static const Color accentGoldLight = Color(0xFFFFF3E0);

  // Dark mode colors
  static const Color darkSurface = Color(0xFF121212);
  static const Color darkSurfaceVariant = Color(0xFF1E1E1E);
  static const Color darkPrimaryGreen = Color(0xFF4CAF50);
  static const Color darkAccentGold = Color(0xFFFFD54F);

  // Font scales
  static const List<double> fontScales = [0.85, 1.0, 1.15, 1.3, 1.5];
  static const double defaultFontScale = 1.0;
}

class IslamicEvent {
  final String name;
  final String date;
  final String description;

  const IslamicEvent(this.name, this.date, this.description);
}

enum NotificationType {
  fullScreen('Full Screen Alarm'),
  normal('Normal'),
  vibrationOnly('Vibration Only'),
  silent('Silent');

  final String label;
  const NotificationType(this.label);
}

enum TaskStatus {
  pending('Pending'),
  done('Done'),
  skipped('Skipped'),
  later('Later');

  final String label;
  const TaskStatus(this.label);
}

enum RoutineType {
  continueYesterday('Continue Yesterday\'s Routine'),
  newRoutine('Make New Routine'),
  weekdayTemplate('Weekday Template');

  final String label;
  const RoutineType(this.label);
}

// Renamed from ThemeMode to avoid clash with Flutter's ThemeMode
enum AppThemeMode {
  system('System'),
  light('Light'),
  dark('Dark');

  final String label;
  const AppThemeMode(this.label);
}

class AppRoutes {
  static const String home = '/';
  static const String settings = '/settings';
  static const String routinePlanner = '/routine-planner';
  static const String prayerTimes = '/prayer-times';
  static const String ibadat = '/ibadat';
  static const String quran = '/quran';
  static const String azkar = '/azkar';
  static const String tasbih = '/tasbih';
  static const String calendar = '/calendar';
  static const String worldly = '/worldly';
  static const String reports = '/reports';
}
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/constants.dart';

class AppSettings extends ChangeNotifier {
  // Theme - use Flutter's ThemeMode for MaterialApp, but store as AppThemeMode
  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  // Locale
  Locale _locale = const Locale('en', 'US');
  Locale get locale => _locale;

  // Font scale
  double _fontScale = AppConstants.defaultFontScale;
  double get fontScale => _fontScale;

  // Font family for Arabic/Quran text
  String _arabicFontFamily = 'Amiri';
  String get arabicFontFamily => _arabicFontFamily;

  String _quranFontFamily = 'KFGQPC';
  String get quranFontFamily => _quranFontFamily;

  // Prayer calculation
  String _calculationMethod = AppConstants.defaultCalculationMethod;
  String get calculationMethod => _calculationMethod;

  String _asrMethod = AppConstants.defaultAsrMethod;
  String get asrMethod => _asrMethod;

  // Manual minute adjustments for each prayer
  final Map<String, int> _prayerAdjustments = {
    'Fajr': 0,
    'Sunrise': 0,
    'Dhuhr': 0,
    'Asr': 0,
    'Maghrib': 0,
    'Isha': 0,
  };
  Map<String, int> get prayerAdjustments => _prayerAdjustments;

  // Location (for prayer times)
  double _latitude = 24.8607; // Default Karachi
  double _longitude = 67.0011;
  double get latitude => _latitude;
  double get longitude => _longitude;

  // Hijri adjustment
  int _hijriAdjustment = 0;
  int get hijriAdjustment => _hijriAdjustment;

  // Notifications
  bool _notificationsEnabled = true;
  bool get notificationsEnabled => _notificationsEnabled;

  TimeOfDay _morningPlanningTime = const TimeOfDay(hour: 6, minute: 0);
  TimeOfDay get morningPlanningTime => _morningPlanningTime;

  // Women's pause mode
  bool _womensPauseMode = false;
  DateTime? _pauseStartDate;
  int _pauseDurationDays = 0;
  bool get womensPauseMode => _womensPauseMode;
  DateTime? get pauseStartDate => _pauseStartDate;
  int get pauseDurationDays => _pauseDurationDays;

  // Silent phone during prayers
  bool _silentPhoneDuringPrayer = true;
  bool get silentPhoneDuringPrayer => _silentPhoneDuringPrayer;

  // Language
  String _languageCode = 'en';
  String get languageCode => _languageCode;

  // Backup
  String? _lastBackupPath;
  String? get lastBackupPath => _lastBackupPath;

  // Load settings from storage
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();

    _themeMode = _parseThemeMode(prefs.getString('themeMode')) ?? ThemeMode.system;
    _locale = Locale(prefs.getString('languageCode') ?? 'en');
    _languageCode = prefs.getString('languageCode') ?? 'en';
    _fontScale = prefs.getDouble('fontScale') ?? AppConstants.defaultFontScale;
    _arabicFontFamily = prefs.getString('arabicFontFamily') ?? 'Amiri';
    _quranFontFamily = prefs.getString('quranFontFamily') ?? 'KFGQPC';
    _calculationMethod = prefs.getString('calculationMethod') ?? AppConstants.defaultCalculationMethod;
    _asrMethod = prefs.getString('asrMethod') ?? AppConstants.defaultAsrMethod;
    _latitude = prefs.getDouble('latitude') ?? 24.8607;
    _longitude = prefs.getDouble('longitude') ?? 67.0011;
    _hijriAdjustment = prefs.getInt('hijriAdjustment') ?? 0;
    _notificationsEnabled = prefs.getBool('notificationsEnabled') ?? true;
    _morningPlanningTime = TimeOfDay(
      hour: prefs.getInt('morningPlanningHour') ?? 6,
      minute: prefs.getInt('morningPlanningMinute') ?? 0,
    );
    _womensPauseMode = prefs.getBool('womensPauseMode') ?? false;
    _pauseStartDate = prefs.getString('pauseStartDate') != null
        ? DateTime.parse(prefs.getString('pauseStartDate')!)
        : null;
    _pauseDurationDays = prefs.getInt('pauseDurationDays') ?? 0;
    _silentPhoneDuringPrayer = prefs.getBool('silentPhoneDuringPrayer') ?? true;
    _lastBackupPath = prefs.getString('lastBackupPath');

    // Load prayer adjustments
    for (final prayer in _prayerAdjustments.keys) {
      _prayerAdjustments[prayer] = prefs.getInt('adjustment_$prayer') ?? 0;
    }

    notifyListeners();
  }

  ThemeMode? _parseThemeMode(String? value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  // Save individual settings
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('themeMode', _themeModeToString(mode));
    notifyListeners();
  }

  String _themeModeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
      default:
        return 'system';
    }
  }

  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    _languageCode = locale.languageCode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('languageCode', locale.languageCode);
    notifyListeners();
  }

  Future<void> setFontScale(double scale) async {
    _fontScale = scale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('fontScale', scale);
    notifyListeners();
  }

  Future<void> setCalculationMethod(String method) async {
    _calculationMethod = method;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('calculationMethod', method);
    notifyListeners();
  }

  Future<void> setAsrMethod(String method) async {
    _asrMethod = method;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('asrMethod', method);
    notifyListeners();
  }

  Future<void> setPrayerAdjustment(String prayer, int minutes) async {
    _prayerAdjustments[prayer] = minutes;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('adjustment_$prayer', minutes);
    notifyListeners();
  }

  Future<void> setLocation(double lat, double lon) async {
    _latitude = lat;
    _longitude = lon;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('latitude', lat);
    await prefs.setDouble('longitude', lon);
    notifyListeners();
  }

  Future<void> setHijriAdjustment(int days) async {
    _hijriAdjustment = days;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('hijriAdjustment', days);
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    _notificationsEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notificationsEnabled', enabled);
    notifyListeners();
  }

  Future<void> setMorningPlanningTime(TimeOfDay time) async {
    _morningPlanningTime = time;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('morningPlanningHour', time.hour);
    await prefs.setInt('morningPlanningMinute', time.minute);
    notifyListeners();
  }

  Future<void> setWomensPauseMode(bool enabled, {DateTime? startDate, int durationDays = 0}) async {
    _womensPauseMode = enabled;
    _pauseStartDate = startDate;
    _pauseDurationDays = durationDays;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('womensPauseMode', enabled);
    if (startDate != null) {
      await prefs.setString('pauseStartDate', startDate.toIso8601String());
    } else {
      await prefs.remove('pauseStartDate');
    }
    await prefs.setInt('pauseDurationDays', durationDays);
    notifyListeners();
  }

  Future<void> setSilentPhoneDuringPrayer(bool enabled) async {
    _silentPhoneDuringPrayer = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('silentPhoneDuringPrayer', enabled);
    notifyListeners();
  }

  Future<void> setLastBackupPath(String path) async {
    _lastBackupPath = path;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lastBackupPath', path);
    notifyListeners();
  }

  Future<void> setArabicFontFamily(String family) async {
    _arabicFontFamily = family;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('arabicFontFamily', family);
    notifyListeners();
  }

  Future<void> setQuranFontFamily(String family) async {
    _quranFontFamily = family;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('quranFontFamily', family);
    notifyListeners();
  }

  // Check if currently in women's pause period
  bool isInPausePeriod() {
    if (!_womensPauseMode || _pauseStartDate == null) return false;
    final now = DateTime.now();
    final endDate = _pauseStartDate!.add(Duration(days: _pauseDurationDays));
    return now.isAfter(_pauseStartDate!) && now.isBefore(endDate);
  }

  // Get adjusted prayer time
  DateTime getAdjustedPrayerTime(String prayer, DateTime baseTime) {
    final adjustment = _prayerAdjustments[prayer] ?? 0;
    return baseTime.add(Duration(minutes: adjustment));
  }
}
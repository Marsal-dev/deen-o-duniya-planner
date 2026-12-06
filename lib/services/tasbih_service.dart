import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/tasbih_models.dart';

/// Service for managing Tasbih/Dhikr counters with persistence
class TasbihService {
  static const String _countersKey = 'tasbih_counters';
  static const String _sessionsKey = 'tasbih_sessions';
  static const String _dailyStatsKey = 'tasbih_daily_stats_';
  static const String _settingsKey = 'tasbih_settings';

  /// Tasbih settings
  static bool _hapticEnabled = true;
  static bool _soundEnabled = true;
  static bool _keepScreenOn = true;
  static int _defaultVibrationPattern = 1;

  /// Getters for settings
  static bool get hapticEnabled => _hapticEnabled;
  static bool get soundEnabled => _soundEnabled;
  static bool get keepScreenOn => _keepScreenOn;
  static int get defaultVibrationPattern => _defaultVibrationPattern;

  /// Initialize tasbih service
  static Future<void> initialize() async {
    await loadSettings();
  }

  /// Load all settings
  static Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _hapticEnabled = prefs.getBool('tasbih_haptic') ?? true;
    _soundEnabled = prefs.getBool('tasbih_sound') ?? true;
    _keepScreenOn = prefs.getBool('tasbih_keep_screen_on') ?? true;
    _defaultVibrationPattern = prefs.getInt('tasbih_vibration_pattern') ?? 1;
  }

  /// Save settings
  static Future<void> saveSettings({
    bool? hapticEnabled,
    bool? soundEnabled,
    bool? keepScreenOn,
    int? vibrationPattern,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (hapticEnabled != null) {
      _hapticEnabled = hapticEnabled;
      await prefs.setBool('tasbih_haptic', hapticEnabled);
    }
    if (soundEnabled != null) {
      _soundEnabled = soundEnabled;
      await prefs.setBool('tasbih_sound', soundEnabled);
    }
    if (keepScreenOn != null) {
      _keepScreenOn = keepScreenOn;
      await prefs.setBool('tasbih_keep_screen_on', keepScreenOn);
    }
    if (vibrationPattern != null) {
      _defaultVibrationPattern = vibrationPattern;
      await prefs.setInt('tasbih_vibration_pattern', vibrationPattern);
    }
  }

  /// Load all counters from storage
  static Future<List<TasbihCounter>> loadCounters() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString(_countersKey);

    if (jsonString == null || jsonString.isEmpty) {
      // First run - return defaults
      return DefaultTasbihCounters.defaults;
    }

    try {
      final List<dynamic> jsonList = json.decode(jsonString);
      final counters = jsonList.map((j) => TasbihCounter.fromJson(j)).toList();

      // Ensure defaults exist (for new versions)
      final defaultIds = DefaultTasbihCounters.defaults.map((c) => c.id).toSet();
      final existingIds = counters.map((c) => c.id).toSet();

      for (final defaultCounter in DefaultTasbihCounters.defaults) {
        if (!existingIds.contains(defaultCounter.id)) {
          counters.add(defaultCounter);
        }
      }

      return counters;
    } catch (e) {
      return DefaultTasbihCounters.defaults;
    }
  }

  /// Save all counters to storage
  static Future<void> saveCounters(List<TasbihCounter> counters) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = json.encode(counters.map((c) => c.toJson()).toList());
    await prefs.setString(_countersKey, jsonString);
  }

  /// Get a specific counter by ID
  static Future<TasbihCounter?> getCounter(String id) async {
    final counters = await loadCounters();
    try {
      return counters.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Update a counter (increment, decrement, reset, or set count)
  static Future<TasbihCounter?> updateCounter(
    String id, {
    int? increment,
    int? decrement,
    bool? reset,
    int? setCount,
  }) async {
    final counters = await loadCounters();
    final index = counters.indexWhere((c) => c.id == id);

    if (index == -1) return null;

    final counter = counters[index];
    if (reset == true) {
      counter.reset();
    } else if (increment != null) {
      for (int i = 0; i < increment; i++) {
        counter.increment();
      }
    } else if (decrement != null) {
      for (int i = 0; i < decrement; i++) {
        counter.decrement();
      }
    } else if (setCount != null) {
      counter.setCount(setCount);
    }

    await saveCounters(counters);
    await _recordSession(counter.id, increment ?? decrement?.abs() ?? 0);
    await _updateDailyStats(counter.id, increment ?? decrement?.abs() ?? 0);

    return counter;
  }

  /// Create a new custom counter
  static Future<TasbihCounter> createCustomCounter({
    required String name,
    required String arabic,
    required String urdu,
    required String transliteration,
    required int target,
    int vibrationPattern = 1,
    bool soundEnabled = true,
  }) async {
    final counters = await loadCounters();
    final newCounter = TasbihCounter(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      arabic: arabic,
      urdu: urdu,
      transliteration: transliteration,
      type: DhikrType.custom,
      target: target,
      createdAt: DateTime.now(),
      isDefault: false,
      vibrationPattern: vibrationPattern,
      soundEnabled: soundEnabled,
    );

    counters.add(newCounter);
    await saveCounters(counters);
    return newCounter;
  }

  /// Delete a custom counter (cannot delete defaults)
  static Future<bool> deleteCounter(String id) async {
    final counters = await loadCounters();
    final counter = counters.firstWhere((c) => c.id == id, orElse: () => throw Exception('Not found'));

    if (counter.isDefault) return false;

    counters.removeWhere((c) => c.id == id);
    await saveCounters(counters);
    return true;
  }

  /// Record a session
  static Future<void> _recordSession(String counterId, int count) async {
    if (count <= 0) return;

    final prefs = await SharedPreferences.getInstance();
    final String key = '${_sessionsKey}_$counterId';
    final String? jsonString = prefs.getString(key);

    List<TasbihSession> sessions = [];
    if (jsonString != null && jsonString.isNotEmpty) {
      try {
        final List<dynamic> jsonList = json.decode(jsonString);
        sessions = jsonList.map((j) => TasbihSession.fromJson(j)).toList();
      } catch (e) {
        sessions = [];
      }
    }

    // Keep only last 100 sessions per counter
    final now = DateTime.now();
    sessions.add(TasbihSession(
      counterId: counterId,
      count: count,
      startTime: now.subtract(const Duration(seconds: 1)), // Approximate
      endTime: now,
    ));

    if (sessions.length > 100) {
      sessions = sessions.sublist(sessions.length - 100);
    }

    await prefs.setString(key, json.encode(sessions.map((s) => s.toJson()).toList()));
  }

  /// Get sessions for a counter
  static Future<List<TasbihSession>> getSessions(String counterId, {int limit = 50}) async {
    final prefs = await SharedPreferences.getInstance();
    final String key = '${_sessionsKey}_$counterId';
    final String? jsonString = prefs.getString(key);

    if (jsonString == null || jsonString.isEmpty) return [];

    try {
      final List<dynamic> jsonList = json.decode(jsonString);
      final sessions = jsonList.map((j) => TasbihSession.fromJson(j)).toList();
      sessions.sort((a, b) => b.endTime.compareTo(a.endTime));
      return sessions.take(limit).toList();
    } catch (e) {
      return [];
    }
  }

  /// Update daily stats
  static Future<void> _updateDailyStats(String counterId, int count) async {
    if (count <= 0) return;

    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now();
    final dateKey = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final String key = '$_dailyStatsKey$dateKey';

    DailyTasbihStats stats;
    final String? jsonString = prefs.getString(key);

    if (jsonString != null && jsonString.isNotEmpty) {
      try {
        stats = DailyTasbihStats.fromJson(json.decode(jsonString));
      } catch (e) {
        stats = DailyTasbihStats(date: today, counterTotals: {}, totalDhikr: 0, sessions: []);
      }
    } else {
      stats = DailyTasbihStats(date: today, counterTotals: {}, totalDhikr: 0, sessions: []);
    }

    stats.counterTotals[counterId] = (stats.counterTotals[counterId] ?? 0) + count;
    stats.totalDhikr += count;

    await prefs.setString(key, json.encode(stats.toJson()));
  }

  /// Get daily stats for a specific date
  static Future<DailyTasbihStats?> getDailyStats(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    final dateKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final String key = '$_dailyStatsKey$dateKey';
    final String? jsonString = prefs.getString(key);

    if (jsonString == null || jsonString.isEmpty) return null;

    try {
      return DailyTasbihStats.fromJson(json.decode(jsonString));
    } catch (e) {
      return null;
    }
  }

  /// Get stats for last N days
  static Future<List<DailyTasbihStats>> getLastNDaysStats(int days) async {
    final List<DailyTasbihStats> result = [];
    final now = DateTime.now();

    for (int i = 0; i < days; i++) {
      final date = now.subtract(Duration(days: i));
      final stats = await getDailyStats(date);
      if (stats != null) {
        result.add(stats);
      }
    }

    return result;
  }

  /// Get total dhikr count across all time
  static Future<int> getTotalDhikrCount() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) => k.startsWith(_dailyStatsKey)).toList();

    int total = 0;
    for (final key in keys) {
      final String? jsonString = prefs.getString(key);
      if (jsonString != null && jsonString.isNotEmpty) {
        try {
          final stats = DailyTasbihStats.fromJson(json.decode(jsonString));
          total += stats.totalDhikr;
        } catch (e) {
          // Ignore parse errors
        }
      }
    }

    return total;
  }

  /// Get streak (consecutive days with any dhikr)
  static Future<int> getStreak() async {
    final prefs = await SharedPreferences.getInstance();
    int streak = 0;
    DateTime currentDate = DateTime.now();

    while (true) {
      final dateKey = '${currentDate.year}-${currentDate.month.toString().padLeft(2, '0')}-${currentDate.day.toString().padLeft(2, '0')}';
      final String key = '$_dailyStatsKey$dateKey';
      final String? jsonString = prefs.getString(key);

      if (jsonString != null && jsonString.isNotEmpty) {
        try {
          final stats = DailyTasbihStats.fromJson(json.decode(jsonString));
          if (stats.totalDhikr > 0) {
            streak++;
            currentDate = currentDate.subtract(const Duration(days: 1));
            continue;
          }
        } catch (e) {
          // Ignore
        }
      }
      break;
    }

    return streak;
  }

  /// Reset all data (for testing or user request)
  static Future<void> resetAllData() async {
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) =>
      k.startsWith(_countersKey) ||
      k.startsWith(_sessionsKey) ||
      k.startsWith(_dailyStatsKey)
    ).toList();

    for (final key in keys) {
      await prefs.remove(key);
    }
  }

  /// Export all data as JSON
  static Future<Map<String, dynamic>> exportData() async {
    final counters = await loadCounters();
    final prefs = await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((k) => k.startsWith(_sessionsKey) || k.startsWith(_dailyStatsKey)).toList();

    final Map<String, dynamic> sessionsData = {};
    final Map<String, dynamic> statsData = {};

    for (final key in keys) {
      final String? jsonString = prefs.getString(key);
      if (jsonString != null) {
        if (key.startsWith(_sessionsKey)) {
          sessionsData[key] = json.decode(jsonString);
        } else {
          statsData[key] = json.decode(jsonString);
        }
      }
    }

    return {
      'counters': counters.map((c) => c.toJson()).toList(),
      'sessions': sessionsData,
      'dailyStats': statsData,
      'exportedAt': DateTime.now().toIso8601String(),
    };
  }

  /// Import data from JSON
  static Future<void> importData(Map<String, dynamic> data) async {
    if (data['counters'] != null) {
      final counters = (data['counters'] as List)
          .map((c) => TasbihCounter.fromJson(c))
          .toList();
      await saveCounters(counters);
    }

    if (data['sessions'] != null) {
      final prefs = await SharedPreferences.getInstance();
      for (final entry in (data['sessions'] as Map<String, dynamic>).entries) {
        await prefs.setString(entry.key, json.encode(entry.value));
      }
    }

    if (data['dailyStats'] != null) {
      final prefs = await SharedPreferences.getInstance();
      for (final entry in (data['dailyStats'] as Map<String, dynamic>).entries) {
        await prefs.setString(entry.key, json.encode(entry.value));
      }
    }
  }
}
import 'dart:async';
import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:flutter/foundation.dart';
import '../models/routine.dart';
import '../models/app_settings.dart';
import '../utils/constants.dart';
import 'notification_service.dart';

class AlarmService {
  AlarmService._();
  static final AlarmService instance = AlarmService._();

  bool _initialized = false;
  final Map<int, Timer> _ringingTimers = {};
  final Map<int, StreamController<String>> _alarmActionControllers = {};
  final Set<int> _scheduledAlarmIds = {};

  static const int _alarmBaseId = 100000;

  Future<void> init() async {
    if (_initialized) return;

    if (!kIsWeb) {
      await AndroidAlarmManager.initialize();
    }

    _initialized = true;
  }

  // Schedule an exact alarm for a task
  Future<void> scheduleTaskAlarm({
    required String taskId,
    required DateTime scheduledTime,
    required RoutineTask task,
    required AppSettings settings,
  }) async {
    if (!_initialized || kIsWeb) return;
    if (!settings.notificationsEnabled) return;

    final alarmId = _getAlarmId(taskId);
    final notification = task.notification;

    // Only schedule exact alarm for full-screen or normal notifications
    if (notification.type == NotificationType.silent) {
      // Use notification service instead
      return;
    }

    // Track this alarm ID
    _scheduledAlarmIds.add(alarmId);
    if (notification.type == NotificationType.fullScreen) {
      _scheduledAlarmIds.add(alarmId + 1); // timeout alarm
    }

    // Schedule the alarm
    await AndroidAlarmManager.oneShotAt(
      scheduledTime,
      alarmId,
      _alarmCallback,
      exact: true,
      allowWhileIdle: true,
      wakeup: true,
      rescheduleOnReboot: true,
      alarmClock: notification.type == NotificationType.fullScreen,
    );

    // If full-screen alarm, also schedule a timeout to stop ringing
    if (notification.type == NotificationType.fullScreen) {
      final timeoutTime = scheduledTime.add(Duration(seconds: notification.ringDurationSeconds));
      await AndroidAlarmManager.oneShotAt(
        timeoutTime,
        alarmId + 1,
        _alarmTimeoutCallback,
        exact: true,
        allowWhileIdle: true,
        wakeup: true,
      );
    }
  }

  // Schedule recurring prayer alarms
  Future<void> schedulePrayerAlarms({
    required Map<String, DateTime> prayerTimes,
    required AppSettings settings,
  }) async {
    if (!_initialized || kIsWeb) return;
    if (!settings.notificationsEnabled) return;

    for (final entry in prayerTimes.entries) {
      final prayerName = entry.key;
      final prayerTime = entry.value;

      if (settings.isInPausePeriod()) continue;

      final alarmId = _getPrayerAlarmId(prayerName);
      _scheduledAlarmIds.add(alarmId);

      await AndroidAlarmManager.oneShotAt(
        prayerTime,
        alarmId,
        _prayerAlarmCallback,
        exact: true,
        allowWhileIdle: true,
        wakeup: true,
        rescheduleOnReboot: true,
        alarmClock: true, // Show alarm clock icon in status bar
      );
    }
  }

  // Cancel a specific alarm
  Future<void> cancelAlarm(String taskId) async {
    if (!_initialized || kIsWeb) return;

    final alarmId = _getAlarmId(taskId);
    await AndroidAlarmManager.cancel(alarmId);
    await AndroidAlarmManager.cancel(alarmId + 1); // timeout

    _scheduledAlarmIds.remove(alarmId);
    _scheduledAlarmIds.remove(alarmId + 1);

    // Stop any ringing timer
    _stopRinging(alarmId);
  }

  // Cancel all alarms
  Future<void> cancelAllAlarms() async {
    if (!_initialized || kIsWeb) return;

    // Cancel each tracked alarm individually
    for (final alarmId in _scheduledAlarmIds) {
      await AndroidAlarmManager.cancel(alarmId);
    }
    _scheduledAlarmIds.clear();
    _stopAllRinging();
  }

  // Reschedule all alarms
  Future<void> rescheduleAllAlarms({
    required List<DailyRoutine> routines,
    required Map<String, DateTime> prayerTimes,
    required AppSettings settings,
  }) async {
    await cancelAllAlarms();

    for (final routine in routines) {
      for (final task in routine.tasks) {
        if (task.status == TaskStatus.pending) {
          final taskTime = task.calculateTimeForDate(routine.date, prayerTimes);
          if (taskTime != null && taskTime.isAfter(DateTime.now())) {
            await scheduleTaskAlarm(
              taskId: task.id,
              scheduledTime: taskTime,
              task: task,
              settings: settings,
            );
          }
        }
      }
    }

    await schedulePrayerAlarms(prayerTimes: prayerTimes, settings: settings);
  }

  // Register action handler for alarm
  Stream<String> registerAlarmActionHandler(String taskId) {
    final alarmId = _getAlarmId(taskId);
    final controller = StreamController<String>.broadcast();
    _alarmActionControllers[alarmId] = controller;
    return controller.stream;
  }

  void unregisterAlarmActionHandler(String taskId) {
    final alarmId = _getAlarmId(taskId);
    _alarmActionControllers[alarmId]?.close();
    _alarmActionControllers.remove(alarmId);
  }

  // Send action to alarm
  void sendAlarmAction(String taskId, String action) {
    final alarmId = _getAlarmId(taskId);
    _alarmActionControllers[alarmId]?.add(action);
  }

  // Check if alarm is currently ringing
  bool isAlarmRinging(String taskId) {
    final alarmId = _getAlarmId(taskId);
    return _ringingTimers.containsKey(alarmId);
  }

  // Get remaining ring time
  int? getRemainingRingTime(String taskId) {
    final alarmId = _getAlarmId(taskId);
    final timer = _ringingTimers[alarmId];
    if (timer == null) return null;
    // This is approximate since we can't easily get remaining time from Timer
    return null;
  }

  // Alarm callback (runs in background isolate)
  @pragma('vm:entry-point')
  static void _alarmCallback() {
    // This runs in a background isolate
    // We can't directly show UI here, but we can trigger a notification
    // The notification service will handle the full-screen intent
  }

  @pragma('vm:entry-point')
  static void _alarmTimeoutCallback() {
    // Timeout callback to stop ringing
  }

  @pragma('vm:entry-point')
  static void _prayerAlarmCallback() {
    // Prayer alarm callback
  }

  // Start ringing timer (called from foreground when alarm fires)
  void startRinging(int alarmId, int durationSeconds, VoidCallback onTimeout) {
    _stopRinging(alarmId);
    final timer = Timer(Duration(seconds: durationSeconds), () {
      _stopRinging(alarmId);
      onTimeout();
    });
    _ringingTimers[alarmId] = timer;
  }

  void _stopRinging(int alarmId) {
    _ringingTimers[alarmId]?.cancel();
    _ringingTimers.remove(alarmId);
  }

  void _stopAllRinging() {
    for (final timer in _ringingTimers.values) {
      timer.cancel();
    }
    _ringingTimers.clear();
  }

  int _getAlarmId(String taskId) {
    return _alarmBaseId + taskId.hashCode.abs();
  }

  int _getPrayerAlarmId(String prayerName) {
    return _alarmBaseId + 10000 + prayerName.hashCode.abs();
  }
}

// Dismiss challenge handler
class DismissChallengeHandler {
  static Future<bool> handleChallenge({
    required DismissChallenge challenge,
    required String userInput,
    required Duration longPressDuration,
  }) async {
    switch (challenge.type) {
      case ChallengeType.question:
        return userInput.trim().toLowerCase() == challenge.answer.trim().toLowerCase();
      case ChallengeType.longPress:
        return longPressDuration.inMilliseconds >= challenge.longPressDurationMs;
      case ChallengeType.none:
        return true;
    }
  }
}
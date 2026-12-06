import 'dart:async';
import 'dart:typed_data';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import '../models/routine.dart';
import '../models/app_settings.dart';
import '../utils/constants.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  bool _initialized = false;
  final Map<String, StreamController<String>> _actionControllers = {};

  Future<void> init() async {
    if (_initialized) return;

    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Karachi'));

    const AndroidInitializationSettings androidInit = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const DarwinInitializationSettings iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
      onDidReceiveBackgroundNotificationResponse: _onBackgroundNotificationResponse,
    );

    // Request permissions
    await _requestPermissions();

    // Create notification channels
    await _createNotificationChannels();

    _initialized = true;
  }

  Future<void> _requestPermissions() async {
    // Android 13+ notification permission
    if (await Permission.notification.isDenied) {
      await Permission.notification.request();
    }

    // Exact alarm permission (Android 12+)
    if (await Permission.scheduleExactAlarm.isDenied) {
      await Permission.scheduleExactAlarm.request();
    }

    // Full screen intent permission (Android 14+)
    if (await Permission.accessNotificationPolicy.isDenied) {
      await Permission.accessNotificationPolicy.request();
    }

    // Battery optimization (for reliable alarms)
    if (await Permission.ignoreBatteryOptimizations.isDenied) {
      await Permission.ignoreBatteryOptimizations.request();
    }
  }

  Future<void> _createNotificationChannels() async {
    const AndroidNotificationChannel prayerChannel = AndroidNotificationChannel(
      'prayer_times',
      'Prayer Times',
      description: 'Notifications for prayer times and adhan',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );

    const AndroidNotificationChannel routineChannel = AndroidNotificationChannel(
      'daily_routine',
      'Daily Routine',
      description: 'Notifications for daily routine tasks',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );

    const AndroidNotificationChannel alarmChannel = AndroidNotificationChannel(
      'full_screen_alarm',
      'Full Screen Alarms',
      description: 'Full screen alarms for important tasks',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      showBadge: true,
    );

    const AndroidNotificationChannel silentChannel = AndroidNotificationChannel(
      'silent_reminders',
      'Silent Reminders',
      description: 'Silent notifications for subtle reminders',
      importance: Importance.low,
      playSound: false,
      enableVibration: false,
    );

    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(prayerChannel);
    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(routineChannel);
    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(alarmChannel);
    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(silentChannel);
  }

  void _onNotificationResponse(NotificationResponse response) {
    final controller = _actionControllers[response.payload ?? ''];
    controller?.add(response.actionId ?? '');
  }

  @pragma('vm:entry-point')
  static void _onBackgroundNotificationResponse(NotificationResponse response) {
    // Handle background notification actions
  }

  // Schedule a task notification
  Future<void> scheduleTaskNotification({
    required String id,
    required DateTime scheduledTime,
    required RoutineTask task,
    required AppSettings settings,
    String? customTitle,
    String? customBody,
  }) async {
    if (!settings.notificationsEnabled) return;

    final notification = task.notification;
    final channelId = _getChannelId(notification.type);
    final title = customTitle ?? task.getTitle(settings.languageCode);
    final body = customBody ?? _getNotificationBody(task, settings);

    // Pre-reminder
    if (notification.hasPreReminder && notification.preReminderMinutes > 0) {
      final preTime = scheduledTime.subtract(Duration(minutes: notification.preReminderMinutes));
      if (preTime.isAfter(DateTime.now())) {
        await _scheduleNotification(
          id: '${id}_pre',
          title: '${AppLocalizationsKeys.preReminder} $title',
          body: body,
          scheduledTime: preTime,
          channelId: channelId,
          notification: notification,
          payload: id,
          isPreReminder: true,
        );
      }
    }

    // Main notification
    await _scheduleNotification(
      id: id,
      title: title,
      body: body,
      scheduledTime: scheduledTime,
      channelId: channelId,
      notification: notification,
      payload: id,
    );
  }

  Future<void> _scheduleNotification({
    required String id,
    required String title,
    required String body,
    required DateTime scheduledTime,
    required String channelId,
    required NotificationSettings notification,
    required String payload,
    bool isPreReminder = false,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelId,
      channelDescription: channelId,
      importance: _getImportance(notification.type),
      priority: _getPriority(notification.type),
      playSound: !isPreReminder && notification.type != NotificationType.silent,
      sound: _getNotificationSound(notification),
      vibrationPattern: notification.vibrate ? _getVibrationPattern(notification.type) : null,
      enableVibration: notification.vibrate && notification.type != NotificationType.silent,
      fullScreenIntent: notification.type == NotificationType.fullScreen,
      category: AndroidNotificationCategory.alarm,
      visibility: NotificationVisibility.public,
      timeoutAfter: notification.ringDurationSeconds * 1000,
      actions: _getNotificationActions(notification),
    );

    const iOSDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.timeSensitive,
    );

    final platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: iOSDetails,
    );

    await _notifications.zonedSchedule(
      id.hashCode,
      title,
      body,
      tz.TZDateTime.from(scheduledTime, tz.local),
      platformDetails,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: payload,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // Schedule recurring prayer notifications
  Future<void> schedulePrayerNotifications({
    required Map<String, DateTime> prayerTimes,
    required AppSettings settings,
  }) async {
    if (!settings.notificationsEnabled) return;

    for (final entry in prayerTimes.entries) {
      final prayerName = entry.key;
      final prayerTime = entry.value;

      // Skip if in women's pause mode
      if (settings.isInPausePeriod()) continue;

      await _scheduleNotification(
        id: 'prayer_$prayerName',
        title: _getPrayerNotificationTitle(prayerName, settings),
        body: _getPrayerNotificationBody(prayerName, settings),
        scheduledTime: prayerTime,
        channelId: 'prayer_times',
        notification: NotificationSettings(
          type: NotificationType.normal,
          useAzan: true,
          ringDurationSeconds: 60,
          vibrate: true,
        ),
        payload: 'prayer_$prayerName',
      );
    }
  }

  // Cancel notification
  Future<void> cancelNotification(String id) async {
    await _notifications.cancel(id.hashCode);
  }

  // Cancel all notifications
  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  // Reschedule all (after reboot or settings change)
  Future<void> rescheduleAll({
    required List<DailyRoutine> routines,
    required Map<String, DateTime> prayerTimes,
    required AppSettings settings,
  }) async {
    await cancelAllNotifications();

    // Reschedule routine tasks
    for (final routine in routines) {
      for (final task in routine.tasks) {
        if (task.status == TaskStatus.pending) {
          final taskTime = task.calculateTimeForDate(routine.date, prayerTimes);
          if (taskTime != null && taskTime.isAfter(DateTime.now())) {
            await scheduleTaskNotification(
              id: 'task_${task.id}',
              scheduledTime: taskTime,
              task: task,
              settings: settings,
            );
          }
        }
      }
    }

    // Reschedule prayer times
    await schedulePrayerNotifications(prayerTimes: prayerTimes, settings: settings);
  }

  // Show immediate notification (for testing)
  Future<void> showImmediateNotification({
    required String title,
    required String body,
    NotificationType type = NotificationType.normal,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      _getChannelId(type),
      _getChannelId(type),
      channelDescription: _getChannelId(type),
      importance: _getImportance(type),
      priority: _getPriority(type),
      playSound: type != NotificationType.silent,
      enableVibration: type != NotificationType.silent,
      fullScreenIntent: type == NotificationType.fullScreen,
    );

    const iOSDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    await _notifications.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      NotificationDetails(android: androidDetails, iOS: iOSDetails),
    );
  }

  // Register action handler for a specific notification
  Stream<String> registerActionHandler(String notificationId) {
    final controller = StreamController<String>.broadcast();
    _actionControllers[notificationId] = controller;
    return controller.stream;
  }

  void unregisterActionHandler(String notificationId) {
    _actionControllers[notificationId]?.close();
    _actionControllers.remove(notificationId);
  }

  // Helper methods
  String _getChannelId(NotificationType type) {
    switch (type) {
      case NotificationType.fullScreen:
        return 'full_screen_alarm';
      case NotificationType.silent:
        return 'silent_reminders';
      default:
        return 'daily_routine';
    }
  }

  Importance _getImportance(NotificationType type) {
    switch (type) {
      case NotificationType.fullScreen:
        return Importance.max;
      case NotificationType.silent:
        return Importance.low;
      default:
        return Importance.high;
    }
  }

  Priority _getPriority(NotificationType type) {
    switch (type) {
      case NotificationType.fullScreen:
        return Priority.max;
      case NotificationType.silent:
        return Priority.low;
      default:
        return Priority.high;
    }
  }

  AndroidNotificationSound? _getNotificationSound(NotificationSettings notification) {
    if (notification.type == NotificationType.silent) return null;
    if (notification.useAzan) {
      return RawResourceAndroidNotificationSound('azan');
    }
    if (notification.ringtonePath != null) {
      return UriAndroidNotificationSound(notification.ringtonePath!);
    }
    return null;
  }

  Int64List? _getVibrationPattern(NotificationType type) {
    switch (type) {
      case NotificationType.fullScreen:
        return Int64List.fromList([0, 500, 200, 500, 200, 500]);
      case NotificationType.vibrationOnly:
        return Int64List.fromList([0, 300, 100, 300]);
      default:
        return Int64List.fromList([0, 200, 100, 200]);
    }
  }

  List<AndroidNotificationAction> _getNotificationActions(NotificationSettings notification) {
    final actions = <AndroidNotificationAction>[];

    if (notification.hasSnooze) {
      actions.add(AndroidNotificationAction(
        'snooze',
        'Snooze',
        // icon: DrawableResourceAndroidBitmap('@drawable/ic_snooze'), // Requires drawable resource
      ));
    }

    actions.add(AndroidNotificationAction(
      'done',
      'Done',
      // icon: DrawableResourceAndroidBitmap('@drawable/ic_check'),
    ));

    actions.add(AndroidNotificationAction(
      'skip',
      'Skip',
      // icon: DrawableResourceAndroidBitmap('@drawable/ic_skip'),
    ));

    actions.add(AndroidNotificationAction(
      'later',
      'Later',
      // icon: DrawableResourceAndroidBitmap('@drawable/ic_later'),
    ));

    return actions;
  }

  String _getNotificationBody(RoutineTask task, AppSettings settings) {
    final desc = task.getDescription(settings.languageCode);
    if (desc.isNotEmpty) return desc;
    switch (settings.languageCode) {
      case 'ur':
        return 'وقت ہو گیا ہے';
      case 'roman':
        return 'Waqt ho gaya hai';
      default:
        return 'Time for your task';
    }
  }

  String _getPrayerNotificationTitle(String prayerName, AppSettings settings) {
    final names = _getPrayerNames(settings.languageCode);
    final index = AppConstants.prayerNamesEn.indexOf(prayerName);
    if (index >= 0 && index < names.length) {
      return names[index];
    }
    return prayerName;
  }

  String _getPrayerNotificationBody(String prayerName, AppSettings settings) {
    switch (settings.languageCode) {
      case 'ur':
        return 'نماز کا وقت ہو گیا ہے';
      case 'roman':
        return 'Namaz ka waqt ho gaya hai';
      default:
        return 'Prayer time has arrived';
    }
  }

  List<String> _getPrayerNames(String languageCode) {
    switch (languageCode) {
      case 'ur':
        return AppConstants.prayerNamesUrdu;
      case 'roman':
        return AppConstants.prayerNamesRoman;
      default:
        return AppConstants.prayerNamesEn;
    }
  }
}

// Localization keys (will be replaced by actual l10n)
class AppLocalizationsKeys {
  static const String preReminder = 'Reminder';
  static const String snooze = 'Snooze';
  static const String markDone = 'Done';
  static const String skip = 'Skip';
  static const String later = 'Later';
}
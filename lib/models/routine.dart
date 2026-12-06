import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../utils/constants.dart';

class RoutineTask {
  final String id;
  final String title;
  final String titleUrdu;
  final String titleRoman;
  final String description;
  final String descriptionUrdu;
  final String descriptionRoman;
  final TaskTimeType timeType;
  final TimeOfDay? fixedTime;
  final String? relativeToPrayer;
  final int relativeMinutes;
  final bool isRelativeAfter;
  final NotificationSettings notification;
  final TaskStatus status;
  final int order;
  final bool isPrayer;
  final String? prayerName;
  final String category;
  final DateTime createdAt;
  final DateTime updatedAt;

  RoutineTask({
    String? id,
    required this.title,
    this.titleUrdu = '',
    this.titleRoman = '',
    this.description = '',
    this.descriptionUrdu = '',
    this.descriptionRoman = '',
    required this.timeType,
    this.fixedTime,
    this.relativeToPrayer,
    this.relativeMinutes = 0,
    this.isRelativeAfter = true,
    required this.notification,
    this.status = TaskStatus.pending,
    this.order = 0,
    this.isPrayer = false,
    this.prayerName,
    this.category = 'general',
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  RoutineTask copyWith({
    String? title,
    String? titleUrdu,
    String? titleRoman,
    String? description,
    String? descriptionUrdu,
    String? descriptionRoman,
    TaskTimeType? timeType,
    TimeOfDay? fixedTime,
    String? relativeToPrayer,
    int? relativeMinutes,
    bool? isRelativeAfter,
    NotificationSettings? notification,
    TaskStatus? status,
    int? order,
    bool? isPrayer,
    String? prayerName,
    String? category,
    DateTime? updatedAt,
  }) {
    return RoutineTask(
      id: id,
      title: title ?? this.title,
      titleUrdu: titleUrdu ?? this.titleUrdu,
      titleRoman: titleRoman ?? this.titleRoman,
      description: description ?? this.description,
      descriptionUrdu: descriptionUrdu ?? this.descriptionUrdu,
      descriptionRoman: descriptionRoman ?? this.descriptionRoman,
      timeType: timeType ?? this.timeType,
      fixedTime: fixedTime ?? this.fixedTime,
      relativeToPrayer: relativeToPrayer ?? this.relativeToPrayer,
      relativeMinutes: relativeMinutes ?? this.relativeMinutes,
      isRelativeAfter: isRelativeAfter ?? this.isRelativeAfter,
      notification: notification ?? this.notification,
      status: status ?? this.status,
      order: order ?? this.order,
      isPrayer: isPrayer ?? this.isPrayer,
      prayerName: prayerName ?? this.prayerName,
      category: category ?? this.category,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'titleUrdu': titleUrdu,
      'titleRoman': titleRoman,
      'description': description,
      'descriptionUrdu': descriptionUrdu,
      'descriptionRoman': descriptionRoman,
      'timeType': timeType.name,
      'fixedTime': fixedTime != null
          ? '${fixedTime!.hour}:${fixedTime!.minute}'
          : null,
      'relativeToPrayer': relativeToPrayer,
      'relativeMinutes': relativeMinutes,
      'isRelativeAfter': isRelativeAfter,
      'notification': notification.toJson(),
      'status': status.name,
      'order': order,
      'isPrayer': isPrayer,
      'prayerName': prayerName,
      'category': category,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory RoutineTask.fromJson(Map<String, dynamic> json) {
    return RoutineTask(
      id: json['id'],
      title: json['title'] ?? '',
      titleUrdu: json['titleUrdu'] ?? '',
      titleRoman: json['titleRoman'] ?? '',
      description: json['description'] ?? '',
      descriptionUrdu: json['descriptionUrdu'] ?? '',
      descriptionRoman: json['descriptionRoman'] ?? '',
      timeType: TaskTimeType.values.firstWhere(
        (e) => e.name == json['timeType'],
        orElse: () => TaskTimeType.fixed,
      ),
      fixedTime: json['fixedTime'] != null
          ? _parseTimeOfDay(json['fixedTime'])
          : null,
      relativeToPrayer: json['relativeToPrayer'],
      relativeMinutes: json['relativeMinutes'] ?? 0,
      isRelativeAfter: json['isRelativeAfter'] ?? true,
      notification: NotificationSettings.fromJson(json['notification']),
      status: TaskStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => TaskStatus.pending,
      ),
      order: json['order'] ?? 0,
      isPrayer: json['isPrayer'] ?? false,
      prayerName: json['prayerName'],
      category: json['category'] ?? 'general',
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  static TimeOfDay _parseTimeOfDay(String time) {
    final parts = time.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  String getTitle(String languageCode) {
    switch (languageCode) {
      case 'ur':
        return titleUrdu.isNotEmpty ? titleUrdu : title;
      case 'roman':
        return titleRoman.isNotEmpty ? titleRoman : title;
      default:
        return title;
    }
  }

  String getDescription(String languageCode) {
    switch (languageCode) {
      case 'ur':
        return descriptionUrdu.isNotEmpty ? descriptionUrdu : description;
      case 'roman':
        return descriptionRoman.isNotEmpty ? descriptionRoman : description;
      default:
        return description;
    }
  }

  // Calculate actual time for a given date based on prayer times
  DateTime? calculateTimeForDate(DateTime date, Map<String, DateTime> prayerTimes) {
    switch (timeType) {
      case TaskTimeType.fixed:
        if (fixedTime == null) return null;
        return DateTime(date.year, date.month, date.day, fixedTime!.hour, fixedTime!.minute);
      case TaskTimeType.relativeToPrayer:
        if (relativeToPrayer == null || !prayerTimes.containsKey(relativeToPrayer)) {
          return null;
        }
        final prayerTime = prayerTimes[relativeToPrayer]!;
        return isRelativeAfter
            ? prayerTime.add(Duration(minutes: relativeMinutes))
            : prayerTime.subtract(Duration(minutes: relativeMinutes));
    }
  }
}

enum TaskTimeType {
  fixed('Fixed Time'),
  relativeToPrayer('Relative to Prayer');

  final String label;
  const TaskTimeType(this.label);
}

class NotificationSettings {
  final NotificationType type;
  final String? ringtonePath;
  final bool useAzan;
  final int ringDurationSeconds;
  final bool hasSnooze;
  final int snoozeMinutes;
  final bool hasPreReminder;
  final int preReminderMinutes;
  final DismissChallenge? dismissChallenge;
  final bool vibrate;

  NotificationSettings({
    this.type = NotificationType.normal,
    this.ringtonePath,
    this.useAzan = false,
    this.ringDurationSeconds = 30,
    this.hasSnooze = false,
    this.snoozeMinutes = 5,
    this.hasPreReminder = false,
    this.preReminderMinutes = 10,
    this.dismissChallenge,
    this.vibrate = true,
  });

  // Added copyWith method
  NotificationSettings copyWith({
    NotificationType? type,
    String? ringtonePath,
    bool? useAzan,
    int? ringDurationSeconds,
    bool? hasSnooze,
    int? snoozeMinutes,
    bool? hasPreReminder,
    int? preReminderMinutes,
    DismissChallenge? dismissChallenge,
    bool? vibrate,
  }) {
    return NotificationSettings(
      type: type ?? this.type,
      ringtonePath: ringtonePath ?? this.ringtonePath,
      useAzan: useAzan ?? this.useAzan,
      ringDurationSeconds: ringDurationSeconds ?? this.ringDurationSeconds,
      hasSnooze: hasSnooze ?? this.hasSnooze,
      snoozeMinutes: snoozeMinutes ?? this.snoozeMinutes,
      hasPreReminder: hasPreReminder ?? this.hasPreReminder,
      preReminderMinutes: preReminderMinutes ?? this.preReminderMinutes,
      dismissChallenge: dismissChallenge ?? this.dismissChallenge,
      vibrate: vibrate ?? this.vibrate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'ringtonePath': ringtonePath,
      'useAzan': useAzan,
      'ringDurationSeconds': ringDurationSeconds,
      'hasSnooze': hasSnooze,
      'snoozeMinutes': snoozeMinutes,
      'hasPreReminder': hasPreReminder,
      'preReminderMinutes': preReminderMinutes,
      'dismissChallenge': dismissChallenge?.toJson(),
      'vibrate': vibrate,
    };
  }

  factory NotificationSettings.fromJson(Map<String, dynamic> json) {
    return NotificationSettings(
      type: NotificationType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => NotificationType.normal,
      ),
      ringtonePath: json['ringtonePath'],
      useAzan: json['useAzan'] ?? false,
      ringDurationSeconds: json['ringDurationSeconds'] ?? 30,
      hasSnooze: json['hasSnooze'] ?? false,
      snoozeMinutes: json['snoozeMinutes'] ?? 5,
      hasPreReminder: json['hasPreReminder'] ?? false,
      preReminderMinutes: json['preReminderMinutes'] ?? 10,
      dismissChallenge: json['dismissChallenge'] != null
          ? DismissChallenge.fromJson(json['dismissChallenge'])
          : null,
      vibrate: json['vibrate'] ?? true,
    );
  }
}

class DismissChallenge {
  final ChallengeType type;
  final String question;
  final String answer;
  final int longPressDurationMs;

  DismissChallenge({
    required this.type,
    this.question = '',
    this.answer = '',
    this.longPressDurationMs = 3000,
  });

  // Added copyWith method
  DismissChallenge copyWith({
    ChallengeType? type,
    String? question,
    String? answer,
    int? longPressDurationMs,
  }) {
    return DismissChallenge(
      type: type ?? this.type,
      question: question ?? this.question,
      answer: answer ?? this.answer,
      longPressDurationMs: longPressDurationMs ?? this.longPressDurationMs,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type.name,
      'question': question,
      'answer': answer,
      'longPressDurationMs': longPressDurationMs,
    };
  }

  factory DismissChallenge.fromJson(Map<String, dynamic> json) {
    return DismissChallenge(
      type: ChallengeType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ChallengeType.none,
      ),
      question: json['question'] ?? '',
      answer: json['answer'] ?? '',
      longPressDurationMs: json['longPressDurationMs'] ?? 3000,
    );
  }
}

enum ChallengeType {
  none('None'),
  question('Question'),
  longPress('Long Press');

  final String label;
  const ChallengeType(this.label);
}

class DailyRoutine {
  final String id;
  final DateTime date;
  final List<RoutineTask> tasks;
  final RoutineType routineType;
  final String? templateId;
  final bool isCompleted;
  final int completedCount;
  final int skippedCount;
  final DateTime createdAt;
  final DateTime updatedAt;

  DailyRoutine({
    String? id,
    required this.date,
    this.tasks = const [],
    this.routineType = RoutineType.newRoutine,
    this.templateId,
    this.isCompleted = false,
    this.completedCount = 0,
    this.skippedCount = 0,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  DailyRoutine copyWith({
    DateTime? date,
    List<RoutineTask>? tasks,
    RoutineType? routineType,
    String? templateId,
    bool? isCompleted,
    int? completedCount,
    int? skippedCount,
    DateTime? updatedAt,
  }) {
    return DailyRoutine(
      id: id,
      date: date ?? this.date,
      tasks: tasks ?? this.tasks,
      routineType: routineType ?? this.routineType,
      templateId: templateId ?? this.templateId,
      isCompleted: isCompleted ?? this.isCompleted,
      completedCount: completedCount ?? this.completedCount,
      skippedCount: skippedCount ?? this.skippedCount,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'tasks': tasks.map((t) => t.toJson()).toList(),
      'routineType': routineType.name,
      'templateId': templateId,
      'isCompleted': isCompleted,
      'completedCount': completedCount,
      'skippedCount': skippedCount,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory DailyRoutine.fromJson(Map<String, dynamic> json) {
    return DailyRoutine(
      id: json['id'],
      date: DateTime.parse(json['date']),
      tasks: (json['tasks'] as List).map((t) => RoutineTask.fromJson(t)).toList(),
      routineType: RoutineType.values.firstWhere(
        (e) => e.name == json['routineType'],
        orElse: () => RoutineType.newRoutine,
      ),
      templateId: json['templateId'],
      isCompleted: json['isCompleted'] ?? false,
      completedCount: json['completedCount'] ?? 0,
      skippedCount: json['skippedCount'] ?? 0,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}

class WeeklyTemplate {
  final String id;
  final String name;
  final String nameUrdu;
  final String nameRoman;
  final Map<int, List<RoutineTask>> weekdayTasks; // 1=Monday ... 7=Sunday
  final DateTime createdAt;
  final DateTime updatedAt;

  WeeklyTemplate({
    String? id,
    required this.name,
    this.nameUrdu = '',
    this.nameRoman = '',
    required this.weekdayTasks,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'nameUrdu': nameUrdu,
      'nameRoman': nameRoman,
      'weekdayTasks': weekdayTasks.map(
        (k, v) => MapEntry(k.toString(), v.map((t) => t.toJson()).toList()),
      ),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory WeeklyTemplate.fromJson(Map<String, dynamic> json) {
    return WeeklyTemplate(
      id: json['id'],
      name: json['name'] ?? '',
      nameUrdu: json['nameUrdu'] ?? '',
      nameRoman: json['nameRoman'] ?? '',
      weekdayTasks: (json['weekdayTasks'] as Map).map(
        (k, v) => MapEntry(
          int.parse(k),
          (v as List).map((t) => RoutineTask.fromJson(t)).toList(),
        ),
      ),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  String getName(String languageCode) {
    switch (languageCode) {
      case 'ur':
        return nameUrdu.isNotEmpty ? nameUrdu : name;
      case 'roman':
        return nameRoman.isNotEmpty ? nameRoman : name;
      default:
        return name;
    }
  }
}
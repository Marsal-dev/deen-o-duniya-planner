import 'package:uuid/uuid.dart';

/// Timer state for pomodoro/timer
enum TimerState {
  stopped,
  running,
  paused,
  finished,
}

/// Todo Item model
class TodoItem {
  final String id;
  final String title;
  final String description;
  final bool isDone;
  final DateTime? dueDate;
  final int priority; // 1=low, 2=medium, 3=high
  final DateTime createdAt;
  final DateTime updatedAt;

  TodoItem({
    String? id,
    required this.title,
    this.description = '',
    this.isDone = false,
    this.dueDate,
    this.priority = 1,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  TodoItem copyWith({
    String? title,
    String? description,
    bool? isDone,
    DateTime? dueDate,
    int? priority,
    DateTime? updatedAt,
  }) {
    return TodoItem(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      isDone: isDone ?? this.isDone,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isDone': isDone,
      'dueDate': dueDate?.toIso8601String(),
      'priority': priority,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory TodoItem.fromJson(Map<String, dynamic> json) {
    return TodoItem(
      id: json['id'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      isDone: json['isDone'] ?? false,
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
      priority: json['priority'] ?? 1,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}

/// Water Entry model
class WaterEntry {
  final String id;
  final int amountMl;
  final DateTime time;

  WaterEntry({
    String? id,
    required this.amountMl,
    required this.time,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amountMl': amountMl,
      'time': time.toIso8601String(),
    };
  }

  factory WaterEntry.fromJson(Map<String, dynamic> json) {
    return WaterEntry(
      id: json['id'],
      amountMl: json['amountMl'] ?? 0,
      time: DateTime.parse(json['time']),
    );
  }
}

/// Exercise Entry model
class ExerciseEntry {
  final String id;
  final String name;
  final ExerciseType type;
  final int durationMinutes;
  final int caloriesBurned;
  final DateTime date;

  ExerciseEntry({
    String? id,
    required this.name,
    required this.type,
    required this.durationMinutes,
    required this.caloriesBurned,
    required this.date,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.name,
      'durationMinutes': durationMinutes,
      'caloriesBurned': caloriesBurned,
      'date': date.toIso8601String(),
    };
  }

  factory ExerciseEntry.fromJson(Map<String, dynamic> json) {
    return ExerciseEntry(
      id: json['id'],
      name: json['name'] ?? '',
      type: ExerciseType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ExerciseType.other,
      ),
      durationMinutes: json['durationMinutes'] ?? 0,
      caloriesBurned: json['caloriesBurned'] ?? 0,
      date: DateTime.parse(json['date']),
    );
  }
}

enum ExerciseType {
  walking,
  running,
  cycling,
  swimming,
  yoga,
  weightlifting,
  other,
}

/// Sleep Entry model
class SleepEntry {
  final String id;
  final DateTime date;
  final DateTime sleepTime;
  final DateTime wakeUpTime;
  final int quality; // 1-5

  SleepEntry({
    String? id,
    required this.date,
    required this.sleepTime,
    required this.wakeUpTime,
    this.quality = 3,
  }) : id = id ?? const Uuid().v4();

  Duration get duration => wakeUpTime.difference(sleepTime);

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'sleepTime': sleepTime.toIso8601String(),
      'wakeUpTime': wakeUpTime.toIso8601String(),
      'quality': quality,
    };
  }

  factory SleepEntry.fromJson(Map<String, dynamic> json) {
    return SleepEntry(
      id: json['id'],
      date: DateTime.parse(json['date']),
      sleepTime: DateTime.parse(json['sleepTime']),
      wakeUpTime: DateTime.parse(json['wakeUpTime']),
      quality: json['quality'] ?? 3,
    );
  }
}

/// Medicine Entry model
class MedicineEntry {
  final String id;
  final String name;
  final String dosage;
  final DateTime time;
  final int frequencyHours;
  final bool isTaken;

  MedicineEntry({
    String? id,
    required this.name,
    required this.dosage,
    required this.time,
    this.frequencyHours = 8,
    this.isTaken = false,
  }) : id = id ?? const Uuid().v4();

  MedicineEntry copyWith({
    String? name,
    String? dosage,
    DateTime? time,
    int? frequencyHours,
    bool? isTaken,
  }) {
    return MedicineEntry(
      id: id,
      name: name ?? this.name,
      dosage: dosage ?? this.dosage,
      time: time ?? this.time,
      frequencyHours: frequencyHours ?? this.frequencyHours,
      isTaken: isTaken ?? this.isTaken,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'dosage': dosage,
      'time': time.toIso8601String(),
      'frequencyHours': frequencyHours,
      'isTaken': isTaken,
    };
  }

  factory MedicineEntry.fromJson(Map<String, dynamic> json) {
    return MedicineEntry(
      id: json['id'],
      name: json['name'] ?? '',
      dosage: json['dosage'] ?? '',
      time: DateTime.parse(json['time']),
      frequencyHours: json['frequencyHours'] ?? 8,
      isTaken: json['isTaken'] ?? false,
    );
  }
}

/// Expense Entry model
class ExpenseEntry {
  final String id;
  final String title;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
  final String notes;

  ExpenseEntry({
    String? id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.notes = '',
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category': category.name,
      'date': date.toIso8601String(),
      'notes': notes,
    };
  }

  factory ExpenseEntry.fromJson(Map<String, dynamic> json) {
    return ExpenseEntry(
      id: json['id'],
      title: json['title'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      category: ExpenseCategory.values.firstWhere(
        (e) => e.name == json['category'],
        orElse: () => ExpenseCategory.other,
      ),
      date: DateTime.parse(json['date']),
      notes: json['notes'] ?? '',
    );
  }
}

enum ExpenseCategory {
  food,
  transport,
  shopping,
  bills,
  health,
  education,
  entertainment,
  other,
}

/// Loan Entry model
class LoanEntry {
  final String id;
  final String personName;
  final LoanType type;
  final double totalAmount;
  final double paidAmount;
  final double remainingAmount;
  final DateTime dueDate;
  final String notes;
  final DateTime createdAt;

  LoanEntry({
    String? id,
    required this.personName,
    required this.type,
    required this.totalAmount,
    required this.paidAmount,
    required this.remainingAmount,
    required this.dueDate,
    this.notes = '',
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'personName': personName,
      'type': type.name,
      'totalAmount': totalAmount,
      'paidAmount': paidAmount,
      'remainingAmount': remainingAmount,
      'dueDate': dueDate.toIso8601String(),
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory LoanEntry.fromJson(Map<String, dynamic> json) {
    return LoanEntry(
      id: json['id'],
      personName: json['personName'] ?? '',
      type: LoanType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => LoanType.given,
      ),
      totalAmount: (json['totalAmount'] ?? 0).toDouble(),
      paidAmount: (json['paidAmount'] ?? 0).toDouble(),
      remainingAmount: (json['remainingAmount'] ?? 0).toDouble(),
      dueDate: DateTime.parse(json['dueDate']),
      notes: json['notes'] ?? '',
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

enum LoanType {
  given, // Money given to others (we should receive)
  taken, // Money taken from others (we should pay back)
}
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:uuid/uuid.dart';
import '../models/app_settings.dart';
import '../models/routine.dart';
import '../models/worldly_models.dart';
import '../utils/constants.dart';

class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  Database? _database;
  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _database = await _initDatabase();
  }

  Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'deen_o_duniya.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Daily routines table
    await db.execute('''
      CREATE TABLE daily_routines (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL,
        tasks TEXT NOT NULL,
        routine_type TEXT NOT NULL,
        template_id TEXT,
        is_completed INTEGER NOT NULL,
        completed_count INTEGER NOT NULL,
        skipped_count INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Weekly templates table
    await db.execute('''
      CREATE TABLE weekly_templates (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        name_urdu TEXT,
        name_roman TEXT,
        weekday_tasks TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Prayer times cache table
    await db.execute('''
      CREATE TABLE prayer_times_cache (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        calculation_method TEXT NOT NULL,
        asr_method TEXT NOT NULL,
        prayer_times TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Quran bookmarks
    await db.execute('''
      CREATE TABLE quran_bookmarks (
        id TEXT PRIMARY KEY,
        surah_number INTEGER NOT NULL,
        ayah_number INTEGER NOT NULL,
        surah_name TEXT NOT NULL,
        note TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // Fasting records
    await db.execute('''
      CREATE TABLE fasting_records (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL,
        fast_type TEXT NOT NULL,
        is_completed INTEGER NOT NULL,
        sehri_time TEXT,
        iftar_time TEXT,
        notes TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // Expenses
    await db.execute('''
      CREATE TABLE expenses (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        description TEXT,
        is_income INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Loans
    await db.execute('''
      CREATE TABLE loans (
        id TEXT PRIMARY KEY,
        person_name TEXT NOT NULL,
        amount REAL NOT NULL,
        is_given INTEGER NOT NULL,
        date TEXT NOT NULL,
        due_date TEXT,
        description TEXT,
        is_settled INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Ibadat counters (tasbeeh, durood, etc.)
    await db.execute('''
      CREATE TABLE ibadat_counters (
        id TEXT PRIMARY KEY,
        counter_type TEXT NOT NULL,
        count INTEGER NOT NULL,
        date TEXT NOT NULL,
        target INTEGER,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Personal events
    await db.execute('''
      CREATE TABLE personal_events (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        title_urdu TEXT,
        title_roman TEXT,
        date TEXT NOT NULL,
        is_recurring INTEGER NOT NULL,
        recurrence_type TEXT,
        reminder_enabled INTEGER NOT NULL,
        reminder_time TEXT,
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Todo items
    await db.execute('''
      CREATE TABLE todos (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL,
        title TEXT NOT NULL,
        description TEXT,
        is_done INTEGER NOT NULL,
        due_date TEXT,
        priority INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Water entries
    await db.execute('''
      CREATE TABLE water_entries (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL,
        amount_ml INTEGER NOT NULL,
        time TEXT NOT NULL
      )
    ''');

    // Exercise entries
    await db.execute('''
      CREATE TABLE exercise_entries (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        duration_minutes INTEGER NOT NULL,
        calories_burned INTEGER NOT NULL
      )
    ''');

    // Sleep entries
    await db.execute('''
      CREATE TABLE sleep_entries (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL,
        sleep_time TEXT NOT NULL,
        wake_up_time TEXT NOT NULL,
        quality INTEGER NOT NULL
      )
    ''');

    // Medicine entries
    await db.execute('''
      CREATE TABLE medicine_entries (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL,
        name TEXT NOT NULL,
        dosage TEXT NOT NULL,
        time TEXT NOT NULL,
        frequency_hours INTEGER NOT NULL,
        is_taken INTEGER NOT NULL
      )
    ''');

    // Expense entries (new detailed model)
    await db.execute('''
      CREATE TABLE expense_entries (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL,
        title TEXT NOT NULL,
        amount REAL NOT NULL,
        category TEXT NOT NULL,
        notes TEXT
      )
    ''');

    // Loan entries (new detailed model)
    await db.execute('''
      CREATE TABLE loan_entries (
        id TEXT PRIMARY KEY,
        person_name TEXT NOT NULL,
        type TEXT NOT NULL,
        total_amount REAL NOT NULL,
        paid_amount REAL NOT NULL,
        remaining_amount REAL NOT NULL,
        due_date TEXT NOT NULL,
        notes TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    // Settings backup
    await db.execute('''
      CREATE TABLE settings_backup (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Create indexes
    await db.execute('CREATE INDEX idx_daily_routines_date ON daily_routines(date)');
    await db.execute('CREATE INDEX idx_prayer_times_date ON prayer_times_cache(date)');
    await db.execute('CREATE INDEX idx_fasting_records_date ON fasting_records(date)');
    await db.execute('CREATE INDEX idx_expenses_date ON expenses(date)');
    await db.execute('CREATE INDEX idx_personal_events_date ON personal_events(date)');
    await db.execute('CREATE INDEX idx_todos_date ON todos(date)');
    await db.execute('CREATE INDEX idx_water_entries_date ON water_entries(date)');
    await db.execute('CREATE INDEX idx_exercise_entries_date ON exercise_entries(date)');
    await db.execute('CREATE INDEX idx_sleep_entries_date ON sleep_entries(date)');
    await db.execute('CREATE INDEX idx_medicine_entries_date ON medicine_entries(date)');
    await db.execute('CREATE INDEX idx_expense_entries_date ON expense_entries(date)');
  }

  // Settings
  Future<AppSettings> getSettings() async {
    final settings = AppSettings();
    await settings.load();
    return settings;
  }

  Future<void> saveSettings(AppSettings settings) async {
    // Settings are auto-saved via SharedPreferences in the model
  }

  // Daily Routines
  Future<void> saveDailyRoutine(DailyRoutine routine) async {
    final db = _database!;
    await db.insert(
      'daily_routines',
      routine.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<DailyRoutine?> getDailyRoutine(DateTime date) async {
    final db = _database!;
    final dateStr = _formatDate(date);
    final results = await db.query(
      'daily_routines',
      where: 'date = ?',
      whereArgs: [dateStr],
      limit: 1,
    );
    if (results.isEmpty) return null;
    return DailyRoutine.fromJson(results.first);
  }

  Future<List<DailyRoutine>> getDailyRoutinesForRange(DateTime start, DateTime end) async {
    final db = _database!;
    final results = await db.query(
      'daily_routines',
      where: 'date >= ? AND date <= ?',
      whereArgs: [_formatDate(start), _formatDate(end)],
      orderBy: 'date ASC',
    );
    return results.map((r) => DailyRoutine.fromJson(r)).toList();
  }

  Future<void> deleteDailyRoutine(String id) async {
    final db = _database!;
    await db.delete('daily_routines', where: 'id = ?', whereArgs: [id]);
  }

  // Weekly Templates
  Future<void> saveWeeklyTemplate(WeeklyTemplate template) async {
    final db = _database!;
    await db.insert(
      'weekly_templates',
      template.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<WeeklyTemplate>> getAllWeeklyTemplates() async {
    final db = _database!;
    final results = await db.query('weekly_templates', orderBy: 'name ASC');
    return results.map((r) => WeeklyTemplate.fromJson(r)).toList();
  }

  Future<WeeklyTemplate?> getWeeklyTemplate(String id) async {
    final db = _database!;
    final results = await db.query(
      'weekly_templates',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (results.isEmpty) return null;
    return WeeklyTemplate.fromJson(results.first);
  }

  Future<void> deleteWeeklyTemplate(String id) async {
    final db = _database!;
    await db.delete('weekly_templates', where: 'id = ?', whereArgs: [id]);
  }

  // Prayer Times Cache
  Future<void> cachePrayerTimes(
    DateTime date,
    double latitude,
    double longitude,
    String calculationMethod,
    String asrMethod,
    Map<String, DateTime> prayerTimes,
  ) async {
    final db = _database!;
    final id = '${_formatDate(date)}_${latitude}_$longitude';
    await db.insert(
      'prayer_times_cache',
      {
        'id': id,
        'date': _formatDate(date),
        'latitude': latitude,
        'longitude': longitude,
        'calculation_method': calculationMethod,
        'asr_method': asrMethod,
        'prayer_times': jsonEncode(
          prayerTimes.map((k, v) => MapEntry(k, v.toIso8601String())),
        ),
        'created_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, DateTime>?> getCachedPrayerTimes(
    DateTime date,
    double latitude,
    double longitude,
    String calculationMethod,
    String asrMethod,
  ) async {
    final db = _database!;
    final id = '${_formatDate(date)}_${latitude}_$longitude';
    final results = await db.query(
      'prayer_times_cache',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (results.isEmpty) return null;
    final json = jsonDecode(results.first['prayer_times'] as String) as Map<String, dynamic>;
    return json.map((k, v) => MapEntry(k, DateTime.parse(v as String)));
  }

  // Quran Bookmarks
  Future<void> saveQuranBookmark(QuranBookmark bookmark) async {
    final db = _database!;
    await db.insert(
      'quran_bookmarks',
      bookmark.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<QuranBookmark>> getAllQuranBookmarks() async {
    final db = _database!;
    final results = await db.query('quran_bookmarks', orderBy: 'surah_number, ayah_number');
    return results.map((r) => QuranBookmark.fromJson(r)).toList();
  }

  Future<void> deleteQuranBookmark(String id) async {
    final db = _database!;
    await db.delete('quran_bookmarks', where: 'id = ?', whereArgs: [id]);
  }

  // Fasting Records
  Future<void> saveFastingRecord(FastingRecord record) async {
    final db = _database!;
    await db.insert(
      'fasting_records',
      record.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<FastingRecord>> getFastingRecordsForMonth(DateTime month) async {
    final db = _database!;
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 0);
    final results = await db.query(
      'fasting_records',
      where: 'date >= ? AND date <= ?',
      whereArgs: [_formatDate(start), _formatDate(end)],
      orderBy: 'date ASC',
    );
    return results.map((r) => FastingRecord.fromJson(r)).toList();
  }

  // Expenses
  Future<void> saveExpense(Expense expense) async {
    final db = _database!;
    await db.insert(
      'expenses',
      expense.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Expense>> getExpensesForMonth(DateTime month) async {
    final db = _database!;
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 0);
    final results = await db.query(
      'expenses',
      where: 'date >= ? AND date <= ?',
      whereArgs: [_formatDate(start), _formatDate(end)],
      orderBy: 'date DESC',
    );
    return results.map((r) => Expense.fromJson(r)).toList();
  }

  // Loans
  Future<void> saveLoan(Loan loan) async {
    final db = _database!;
    await db.insert(
      'loans',
      loan.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Loan>> getAllLoans() async {
    final db = _database!;
    final results = await db.query('loans', orderBy: 'date DESC');
    return results.map((r) => Loan.fromJson(r)).toList();
  }

  // Ibadat Counters
  Future<void> saveIbadatCounter(IbadatCounter counter) async {
    final db = _database!;
    await db.insert(
      'ibadat_counters',
      counter.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<IbadatCounter>> getIbadatCountersForDate(DateTime date) async {
    final db = _database!;
    final results = await db.query(
      'ibadat_counters',
      where: 'date = ?',
      whereArgs: [_formatDate(date)],
    );
    return results.map((r) => IbadatCounter.fromJson(r)).toList();
  }

  // Personal Events
  Future<void> savePersonalEvent(PersonalEvent event) async {
    final db = _database!;
    await db.insert(
      'personal_events',
      event.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<PersonalEvent>> getPersonalEventsForMonth(DateTime month) async {
    final db = _database!;
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 0);
    final results = await db.query(
      'personal_events',
      where: 'date >= ? AND date <= ?',
      whereArgs: [_formatDate(start), _formatDate(end)],
      orderBy: 'date ASC',
    );
    return results.map((r) => PersonalEvent.fromJson(r)).toList();
  }

  Future<List<PersonalEvent>> getAllPersonalEvents() async {
    final db = _database!;
    final results = await db.query('personal_events', orderBy: 'date ASC');
    return results.map((r) => PersonalEvent.fromJson(r)).toList();
  }

  // ============ WORLDLY TRACKER METHODS ============

  // Todos
  Future<void> saveTodo(String dateKey, TodoItem todo) async {
    final db = _database!;
    await db.insert(
      'todos',
      {
        'id': todo.id,
        'date': dateKey,
        'title': todo.title,
        'description': todo.description,
        'is_done': todo.isDone ? 1 : 0,
        'due_date': todo.dueDate?.toIso8601String(),
        'priority': todo.priority,
        'created_at': todo.createdAt.toIso8601String(),
        'updated_at': todo.updatedAt.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<TodoItem>> getTodos(String dateKey) async {
    final db = _database!;
    final results = await db.query(
      'todos',
      where: 'date = ?',
      whereArgs: [dateKey],
      orderBy: 'priority DESC, created_at ASC',
    );
    return results.map((r) => TodoItem(
      id: r['id'] as String,
      title: r['title'] as String,
      description: r['description'] as String? ?? '',
      isDone: (r['is_done'] as int) == 1,
      dueDate: r['due_date'] != null ? DateTime.parse(r['due_date'] as String) : null,
      priority: r['priority'] as int? ?? 1,
      createdAt: DateTime.parse(r['created_at'] as String),
      updatedAt: DateTime.parse(r['updated_at'] as String),
    )).toList();
  }

  Future<void> deleteTodo(String dateKey, String id) async {
    final db = _database!;
    await db.delete('todos', where: 'id = ? AND date = ?', whereArgs: [id, dateKey]);
  }

  // Water Entries
  Future<void> saveWaterEntry(String dateKey, WaterEntry entry) async {
    final db = _database!;
    await db.insert(
      'water_entries',
      {
        'id': entry.id,
        'date': dateKey,
        'amount_ml': entry.amountMl,
        'time': entry.time.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<WaterEntry>> getWaterEntries(String dateKey) async {
    final db = _database!;
    final results = await db.query(
      'water_entries',
      where: 'date = ?',
      whereArgs: [dateKey],
      orderBy: 'time ASC',
    );
    return results.map((r) => WaterEntry(
      id: r['id'] as String,
      amountMl: r['amount_ml'] as int,
      time: DateTime.parse(r['time'] as String),
    )).toList();
  }

  Future<void> deleteWaterEntry(String dateKey, String id) async {
    final db = _database!;
    await db.delete('water_entries', where: 'id = ? AND date = ?', whereArgs: [id, dateKey]);
  }

  // Exercise Entries
  Future<void> saveExerciseEntry(String dateKey, ExerciseEntry entry) async {
    final db = _database!;
    await db.insert(
      'exercise_entries',
      {
        'id': entry.id,
        'date': dateKey,
        'name': entry.name,
        'type': entry.type.name,
        'duration_minutes': entry.durationMinutes,
        'calories_burned': entry.caloriesBurned,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ExerciseEntry>> getExerciseEntries(String dateKey) async {
    final db = _database!;
    final results = await db.query(
      'exercise_entries',
      where: 'date = ?',
      whereArgs: [dateKey],
      orderBy: 'date ASC',
    );
    return results.map((r) => ExerciseEntry(
      id: r['id'] as String,
      name: r['name'] as String,
      type: ExerciseType.values.firstWhere(
        (e) => e.name == r['type'],
        orElse: () => ExerciseType.other,
      ),
      durationMinutes: r['duration_minutes'] as int,
      caloriesBurned: r['calories_burned'] as int,
      date: DateTime.parse(r['date'] as String),
    )).toList();
  }

  Future<void> deleteExerciseEntry(String dateKey, String id) async {
    final db = _database!;
    await db.delete('exercise_entries', where: 'id = ? AND date = ?', whereArgs: [id, dateKey]);
  }

  // Sleep Entries
  Future<void> saveSleepEntry(String dateKey, SleepEntry entry) async {
    final db = _database!;
    await db.insert(
      'sleep_entries',
      {
        'id': entry.id,
        'date': dateKey,
        'sleep_time': entry.sleepTime.toIso8601String(),
        'wake_up_time': entry.wakeUpTime.toIso8601String(),
        'quality': entry.quality,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<SleepEntry>> getSleepEntries(String dateKey) async {
    final db = _database!;
    final results = await db.query(
      'sleep_entries',
      where: 'date = ?',
      whereArgs: [dateKey],
      orderBy: 'sleep_time ASC',
    );
    return results.map((r) => SleepEntry(
      id: r['id'] as String,
      date: DateTime.parse(r['date'] as String),
      sleepTime: DateTime.parse(r['sleep_time'] as String),
      wakeUpTime: DateTime.parse(r['wake_up_time'] as String),
      quality: r['quality'] as int? ?? 3,
    )).toList();
  }

  Future<void> deleteSleepEntry(String dateKey, String id) async {
    final db = _database!;
    await db.delete('sleep_entries', where: 'id = ? AND date = ?', whereArgs: [id, dateKey]);
  }

  // Medicine Entries
  Future<void> saveMedicineEntry(String dateKey, MedicineEntry entry) async {
    final db = _database!;
    await db.insert(
      'medicine_entries',
      {
        'id': entry.id,
        'date': dateKey,
        'name': entry.name,
        'dosage': entry.dosage,
        'time': entry.time.toIso8601String(),
        'frequency_hours': entry.frequencyHours,
        'is_taken': entry.isTaken ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<MedicineEntry>> getMedicineEntries(String dateKey) async {
    final db = _database!;
    final results = await db.query(
      'medicine_entries',
      where: 'date = ?',
      whereArgs: [dateKey],
      orderBy: 'time ASC',
    );
    return results.map((r) => MedicineEntry(
      id: r['id'] as String,
      name: r['name'] as String,
      dosage: r['dosage'] as String,
      time: DateTime.parse(r['time'] as String),
      frequencyHours: r['frequency_hours'] as int? ?? 8,
      isTaken: (r['is_taken'] as int) == 1,
    )).toList();
  }

  Future<void> deleteMedicineEntry(String dateKey, String id) async {
    final db = _database!;
    await db.delete('medicine_entries', where: 'id = ? AND date = ?', whereArgs: [id, dateKey]);
  }

  // Expense Entries (new detailed model)
  Future<void> saveExpenseEntry(ExpenseEntry entry) async {
    final db = _database!;
    await db.insert(
      'expense_entries',
      {
        'id': entry.id,
        'date': _formatDate(entry.date),
        'title': entry.title,
        'amount': entry.amount,
        'category': entry.category.name,
        'notes': entry.notes,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ExpenseEntry>> getExpenseEntriesForMonth(DateTime month) async {
    final db = _database!;
    final start = DateTime(month.year, month.month, 1);
    final end = DateTime(month.year, month.month + 1, 0);
    final results = await db.query(
      'expense_entries',
      where: 'date >= ? AND date <= ?',
      whereArgs: [_formatDate(start), _formatDate(end)],
      orderBy: 'date DESC',
    );
    return results.map((r) => ExpenseEntry(
      id: r['id'] as String,
      title: r['title'] as String,
      amount: (r['amount'] as num).toDouble(),
      category: ExpenseCategory.values.firstWhere(
        (e) => e.name == r['category'],
        orElse: () => ExpenseCategory.other,
      ),
      date: DateTime.parse(r['date'] as String),
      notes: r['notes'] as String? ?? '',
    )).toList();
  }

  Future<void> deleteExpenseEntry(String id) async {
    final db = _database!;
    await db.delete('expense_entries', where: 'id = ?', whereArgs: [id]);
  }

  // Loan Entries (new detailed model)
  Future<void> saveLoanEntry(LoanEntry entry) async {
    final db = _database!;
    await db.insert(
      'loan_entries',
      {
        'id': entry.id,
        'person_name': entry.personName,
        'type': entry.type.name,
        'total_amount': entry.totalAmount,
        'paid_amount': entry.paidAmount,
        'remaining_amount': entry.remainingAmount,
        'due_date': entry.dueDate.toIso8601String(),
        'notes': entry.notes,
        'created_at': entry.createdAt.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<LoanEntry>> getAllLoanEntries() async {
    final db = _database!;
    final results = await db.query('loan_entries', orderBy: 'created_at DESC');
    return results.map((r) => LoanEntry(
      id: r['id'] as String,
      personName: r['person_name'] as String,
      type: LoanType.values.firstWhere(
        (e) => e.name == r['type'],
        orElse: () => LoanType.given,
      ),
      totalAmount: (r['total_amount'] as num).toDouble(),
      paidAmount: (r['paid_amount'] as num).toDouble(),
      remainingAmount: (r['remaining_amount'] as num).toDouble(),
      dueDate: DateTime.parse(r['due_date'] as String),
      notes: r['notes'] as String? ?? '',
      createdAt: DateTime.parse(r['created_at'] as String),
    )).toList();
  }

  // Get expense entries for a specific date
  Future<List<ExpenseEntry>> getExpenseEntriesForDate(String dateKey) async {
    final db = _database!;
    final results = await db.query(
      'expense_entries',
      where: 'date = ?',
      whereArgs: [dateKey],
      orderBy: 'date DESC',
    );
    return results.map((r) => ExpenseEntry(
      id: r['id'] as String,
      title: r['title'] as String,
      amount: (r['amount'] as num).toDouble(),
      category: ExpenseCategory.values.firstWhere(
        (e) => e.name == r['category'],
        orElse: () => ExpenseCategory.other,
      ),
      date: DateTime.parse(r['date'] as String),
      notes: r['notes'] as String? ?? '',
    )).toList();
  }

  // Get loan entries for a specific date
  Future<List<LoanEntry>> getLoanEntriesForDate(String dateKey) async {
    final db = _database!;
    final results = await db.query(
      'loan_entries',
      where: 'date = ?',
      whereArgs: [dateKey],
      orderBy: 'created_at DESC',
    );
    return results.map((r) => LoanEntry(
      id: r['id'] as String,
      personName: r['person_name'] as String,
      type: LoanType.values.firstWhere(
        (e) => e.name == r['type'],
        orElse: () => LoanType.given,
      ),
      totalAmount: (r['total_amount'] as num).toDouble(),
      paidAmount: (r['paid_amount'] as num).toDouble(),
      remainingAmount: (r['remaining_amount'] as num).toDouble(),
      dueDate: DateTime.parse(r['due_date'] as String),
      notes: r['notes'] as String? ?? '',
      createdAt: DateTime.parse(r['created_at'] as String),
    )).toList();
  }

  Future<void> deleteLoanEntry(String id) async {
    final db = _database!;
    await db.delete('loan_entries', where: 'id = ?', whereArgs: [id]);
  }

  // Update backup to include new tables
  Future<File> exportBackup() async {
    final directory = await getApplicationDocumentsDirectory();
    final backupDir = Directory('${directory.path}/backups');
    if (!await backupDir.exists()) {
      await backupDir.create(recursive: true);
    }

    final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-').replaceAll('.', '-');
    final file = File('${backupDir.path}/backup_$timestamp.json');

    final db = _database!;
    final data = <String, dynamic>{};

    // Export all tables
    final tables = [
      'daily_routines',
      'weekly_templates',
      'quran_bookmarks',
      'fasting_records',
      'expenses',
      'loans',
      'ibadat_counters',
      'personal_events',
      'todos',
      'water_entries',
      'exercise_entries',
      'sleep_entries',
      'medicine_entries',
      'expense_entries',
      'loan_entries',
    ];

    for (final table in tables) {
      final results = await db.query(table);
      data[table] = results;
    }

    // Export settings
    final prefs = _prefs!;
    final settingsKeys = prefs.getKeys();
    final settingsData = <String, dynamic>{};
    for (final key in settingsKeys) {
      settingsData[key] = prefs.get(key);
    }
    data['settings'] = settingsData;

    final jsonString = const JsonEncoder.withIndent('  ').convert(data);
    await file.writeAsString(jsonString);

    return file;
  }

  Future<void> importBackup(File file) async {
    final db = _database!;
    final jsonString = await file.readAsString();
    final data = jsonDecode(jsonString) as Map<String, dynamic>;

    await db.transaction((txn) async {
      // Clear existing data (except settings)
      final tables = [
        'daily_routines',
        'weekly_templates',
        'quran_bookmarks',
        'fasting_records',
        'expenses',
        'loans',
        'ibadat_counters',
        'personal_events',
        'todos',
        'water_entries',
        'exercise_entries',
        'sleep_entries',
        'medicine_entries',
        'expense_entries',
        'loan_entries',
      ];

      for (final table in tables) {
        await txn.delete(table);
      }

      // Import data
      for (final table in tables) {
        if (data[table] != null) {
          for (final row in data[table] as List) {
            await txn.insert(table, Map<String, dynamic>.from(row));
          }
        }
      }

      // Import settings
      if (data['settings'] != null) {
        final prefs = _prefs!;
        final settings = data['settings'] as Map<String, dynamic>;
        for (final entry in settings.entries) {
          final value = entry.value;
          if (value is String) {
            await prefs.setString(entry.key, value);
          } else if (value is int) {
            await prefs.setInt(entry.key, value);
          } else if (value is double) {
            await prefs.setDouble(entry.key, value);
          } else if (value is bool) {
            await prefs.setBool(entry.key, value);
          } else if (value is List<String>) {
            await prefs.setStringList(entry.key, value);
          }
        }
      }
    });
  }

  List<File> getBackupFiles() {
    final directory = Directory('${_getAppDocPath()}/backups');
    if (!directory.existsSync()) return [];
    return directory
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.json'))
        .toList()
      ..sort((a, b) => b.path.compareTo(a.path));
  }

  String _getAppDocPath() {
    // This will be called after init, so we can use a synchronous approach
    return '/data/user/0/com.deenoduniya.planner/app_flutter';
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> close() async {
    await _database?.close();
  }
}

// Additional models needed for storage
class QuranBookmark {
  final String id;
  final int surahNumber;
  final int ayahNumber;
  final String surahName;
  final String? note;
  final DateTime createdAt;

  QuranBookmark({
    String? id,
    required this.surahNumber,
    required this.ayahNumber,
    required this.surahName,
    this.note,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'surah_number': surahNumber,
        'ayah_number': ayahNumber,
        'surah_name': surahName,
        'note': note,
        'created_at': createdAt.toIso8601String(),
      };

  factory QuranBookmark.fromJson(Map<String, dynamic> json) => QuranBookmark(
        id: json['id'],
        surahNumber: json['surah_number'],
        ayahNumber: json['ayah_number'],
        surahName: json['surah_name'],
        note: json['note'],
        createdAt: DateTime.parse(json['created_at']),
      );
}

class FastingRecord {
  final String id;
  final DateTime date;
  final String fastType;
  final bool isCompleted;
  final TimeOfDay? sehriTime;
  final TimeOfDay? iftarTime;
  final String? notes;
  final DateTime createdAt;

  FastingRecord({
    String? id,
    required this.date,
    required this.fastType,
    this.isCompleted = false,
    this.sehriTime,
    this.iftarTime,
    this.notes,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'fast_type': fastType,
        'is_completed': isCompleted ? 1 : 0,
        'sehri_time': sehriTime != null ? '${sehriTime!.hour}:${sehriTime!.minute}' : null,
        'iftar_time': iftarTime != null ? '${iftarTime!.hour}:${iftarTime!.minute}' : null,
        'notes': notes,
        'created_at': createdAt.toIso8601String(),
      };

  factory FastingRecord.fromJson(Map<String, dynamic> json) => FastingRecord(
        id: json['id'],
        date: DateTime.parse(json['date']),
        fastType: json['fast_type'],
        isCompleted: json['is_completed'] == 1,
        sehriTime: json['sehri_time'] != null
            ? _parseTimeOfDay(json['sehri_time'])
            : null,
        iftarTime: json['iftar_time'] != null
            ? _parseTimeOfDay(json['iftar_time'])
            : null,
        notes: json['notes'],
        createdAt: DateTime.parse(json['created_at']),
      );

  static TimeOfDay _parseTimeOfDay(String time) {
    final parts = time.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }
}

class Expense {
  final String id;
  final DateTime date;
  final double amount;
  final String category;
  final String? description;
  final bool isIncome;
  final DateTime createdAt;

  Expense({
    String? id,
    required this.date,
    required this.amount,
    required this.category,
    this.description,
    this.isIncome = false,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'amount': amount,
        'category': category,
        'description': description,
        'is_income': isIncome ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
      };

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
        id: json['id'],
        date: DateTime.parse(json['date']),
        amount: json['amount'].toDouble(),
        category: json['category'],
        description: json['description'],
        isIncome: json['is_income'] == 1,
        createdAt: DateTime.parse(json['created_at']),
      );
}

class Loan {
  final String id;
  final String personName;
  final double amount;
  final bool isGiven; // true = given to someone, false = taken from someone
  final DateTime date;
  final DateTime? dueDate;
  final String? description;
  final bool isSettled;
  final DateTime createdAt;

  Loan({
    String? id,
    required this.personName,
    required this.amount,
    required this.isGiven,
    required this.date,
    this.dueDate,
    this.description,
    this.isSettled = false,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'person_name': personName,
        'amount': amount,
        'is_given': isGiven ? 1 : 0,
        'date': date.toIso8601String(),
        'due_date': dueDate?.toIso8601String(),
        'description': description,
        'is_settled': isSettled ? 1 : 0,
        'created_at': createdAt.toIso8601String(),
      };

  factory Loan.fromJson(Map<String, dynamic> json) => Loan(
        id: json['id'],
        personName: json['person_name'],
        amount: json['amount'].toDouble(),
        isGiven: json['is_given'] == 1,
        date: DateTime.parse(json['date']),
        dueDate: json['due_date'] != null ? DateTime.parse(json['due_date']) : null,
        description: json['description'],
        isSettled: json['is_settled'] == 1,
        createdAt: DateTime.parse(json['created_at']),
      );
}

class IbadatCounter {
  final String id;
  final String counterType;
  final int count;
  final DateTime date;
  final int? target;
  final DateTime createdAt;
  final DateTime updatedAt;

  IbadatCounter({
    String? id,
    required this.counterType,
    required this.count,
    required this.date,
    this.target,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'counter_type': counterType,
        'count': count,
        'date': date.toIso8601String(),
        'target': target,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  factory IbadatCounter.fromJson(Map<String, dynamic> json) => IbadatCounter(
        id: json['id'],
        counterType: json['counter_type'],
        count: json['count'],
        date: DateTime.parse(json['date']),
        target: json['target'],
        createdAt: DateTime.parse(json['created_at']),
        updatedAt: DateTime.parse(json['updated_at']),
      );
}

class PersonalEvent {
  final String id;
  final String title;
  final String? titleUrdu;
  final String? titleRoman;
  final DateTime date;
  final bool isRecurring;
  final String? recurrenceType; // yearly, monthly, weekly
  final bool reminderEnabled;
  final TimeOfDay? reminderTime;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  PersonalEvent({
    String? id,
    required this.title,
    this.titleUrdu,
    this.titleRoman,
    required this.date,
    this.isRecurring = false,
    this.recurrenceType,
    this.reminderEnabled = false,
    this.reminderTime,
    this.notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'title_urdu': titleUrdu,
        'title_roman': titleRoman,
        'date': date.toIso8601String(),
        'is_recurring': isRecurring ? 1 : 0,
        'recurrence_type': recurrenceType,
        'reminder_enabled': reminderEnabled ? 1 : 0,
        'reminder_time': reminderTime != null ? '${reminderTime!.hour}:${reminderTime!.minute}' : null,
        'notes': notes,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };

  factory PersonalEvent.fromJson(Map<String, dynamic> json) => PersonalEvent(
        id: json['id'],
        title: json['title'],
        titleUrdu: json['title_urdu'],
        titleRoman: json['title_roman'],
        date: DateTime.parse(json['date']),
        isRecurring: json['is_recurring'] == 1,
        recurrenceType: json['recurrence_type'],
        reminderEnabled: json['reminder_enabled'] == 1,
        reminderTime: json['reminder_time'] != null
            ? _parseTimeOfDay(json['reminder_time'])
            : null,
        notes: json['notes'],
        createdAt: DateTime.parse(json['created_at']),
        updatedAt: DateTime.parse(json['updated_at']),
      );

  static TimeOfDay _parseTimeOfDay(String time) {
    final parts = time.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }
}
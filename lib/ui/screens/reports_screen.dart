import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/storage_service.dart';
import '../../services/font_service.dart';
import '../../services/tasbih_service.dart';
import '../../models/app_settings.dart';
import '../../models/routine.dart';
import '../../models/worldly_models.dart';
import '../../utils/constants.dart';
import '../../l10n/app_localizations.dart';

/// Reports screen with Muhasaba, Streaks, Weekly/Monthly reports
class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final StorageService _storage = StorageService.instance;

  // Report data
  Map<String, dynamic> _muhasabaData = {};
  Map<String, dynamic> _streakData = {};
  Map<String, dynamic> _weeklyData = {};
  Map<String, dynamic> _monthlyData = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadAllReports();
  }

  Future<void> _loadAllReports() async {
    await Future.wait([
      _loadMuhasaba(),
      _loadStreaks(),
      _loadWeeklyReport(),
      _loadMonthlyReport(),
    ]);
  }

  Future<void> _loadMuhasaba() async {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final startOfMonth = DateTime(now.year, now.month, 1);

    // Prayer streaks
    final prayerRoutines = await _storage.getDailyRoutinesForRange(startOfWeek, now);
    int totalPrayers = 0;
    int completedPrayers = 0;

    for (final routine in prayerRoutines) {
      for (final task in routine.tasks) {
        if (task.isPrayer) {
          totalPrayers++;
          if (task.status == TaskStatus.done) completedPrayers++;
        }
      }
    }

    // Fasting
    final fastingRecords = await _storage.getFastingRecordsForMonth(now);
    int totalFasts = fastingRecords.length;
    int completedFasts = fastingRecords.where((f) => f.isCompleted).length;

    // Quran reading
    final quranBookmarks = await _storage.getAllQuranBookmarks();

    // Dhikr/Tasbih
    final totalDhikr = await TasbihService.getTotalDhikrCount();
    final tasbihStreak = await TasbihService.getStreak();

    setState(() {
      _muhasabaData = {
        'prayerCompletionRate': totalPrayers > 0 ? (completedPrayers / totalPrayers * 100).toInt() : 0,
        'totalPrayers': totalPrayers,
        'completedPrayers': completedPrayers,
        'fastingCompletionRate': totalFasts > 0 ? (completedFasts / totalFasts * 100).toInt() : 0,
        'totalFasts': totalFasts,
        'completedFasts': completedFasts,
        'quranBookmarks': quranBookmarks.length,
        'totalDhikr': totalDhikr,
        'tasbihStreak': tasbihStreak,
      };
    });
  }

  Future<void> _loadStreaks() async {
    final tasbihStreak = await TasbihService.getStreak();

    // Prayer streak
    final now = DateTime.now();
    int prayerStreak = 0;
    DateTime checkDate = now;

    for (int i = 0; i < 365; i++) {
      final routine = await _storage.getDailyRoutine(checkDate);
      bool allPrayersDone = true;

      if (routine != null) {
        for (final task in routine.tasks) {
          if (task.isPrayer && task.status != TaskStatus.done) {
            allPrayersDone = false;
            break;
          }
        }
      } else {
        allPrayersDone = false;
      }

      if (allPrayersDone) {
        prayerStreak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }

    // Fasting streak
    int fastingStreak = 0;
    checkDate = now;
    for (int i = 0; i < 365; i++) {
      final records = await _storage.getFastingRecordsForMonth(DateTime(checkDate.year, checkDate.month));
      final todayRecord = records.where((r) =>
          r.date.year == checkDate.year &&
          r.date.month == checkDate.month &&
          r.date.day == checkDate.day).firstOrNull;

      if (todayRecord != null && todayRecord.isCompleted) {
        fastingStreak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }

    // Worldly streaks
    int waterStreak = await _calculateWaterStreak();
    int exerciseStreak = await _calculateExerciseStreak();

    setState(() {
      _streakData = {
        'prayerStreak': prayerStreak,
        'fastingStreak': fastingStreak,
        'tasbihStreak': tasbihStreak,
        'waterStreak': waterStreak,
        'exerciseStreak': exerciseStreak,
      };
    });
  }

  Future<int> _calculateWaterStreak() async {
    int streak = 0;
    DateTime checkDate = DateTime.now();

    for (int i = 0; i < 365; i++) {
      final entries = await _storage.getWaterEntries(_formatDate(checkDate));
      final totalMl = entries.fold(0, (sum, e) => sum + e.amountMl);

      if (totalMl >= 2000) { // 2L target
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  Future<int> _calculateExerciseStreak() async {
    int streak = 0;
    DateTime checkDate = DateTime.now();

    for (int i = 0; i < 365; i++) {
      final entries = await _storage.getExerciseEntries(_formatDate(checkDate));
      if (entries.isNotEmpty) {
        streak++;
        checkDate = checkDate.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  Future<void> _loadWeeklyReport() async {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));

    final routines = await _storage.getDailyRoutinesForRange(startOfWeek, endOfWeek);

    // Daily completion rates
    List<Map<String, dynamic>> dailyData = [];
    for (int i = 0; i < 7; i++) {
      final date = startOfWeek.add(Duration(days: i));
      final routine = routines.where((r) => _isSameDay(r.date, date)).firstOrNull;

      int total = 0, completed = 0;
      if (routine != null) {
        for (final task in routine.tasks) {
          if (!task.isPrayer) { // Only worldly tasks
            total++;
            if (task.status == TaskStatus.done) completed++;
          }
        }
      }

      dailyData.add({
        'day': i,
        'date': date,
        'total': total,
        'completed': completed,
        'rate': total > 0 ? (completed / total * 100).toInt() : 0,
      });
    }

    // Water intake for week
    List<Map<String, dynamic>> waterData = [];
    for (int i = 0; i < 7; i++) {
      final date = startOfWeek.add(Duration(days: i));
      final entries = await _storage.getWaterEntries(_formatDate(date));
      final totalMl = entries.fold(0, (sum, e) => sum + e.amountMl);
      waterData.add({'day': i, 'ml': totalMl});
    }

    // Exercise for week
    List<Map<String, dynamic>> exerciseData = [];
    for (int i = 0; i < 7; i++) {
      final date = startOfWeek.add(Duration(days: i));
      final entries = await _storage.getExerciseEntries(_formatDate(date));
      final totalMin = entries.fold(0, (sum, e) => sum + e.durationMinutes);
      exerciseData.add({'day': i, 'minutes': totalMin});
    }

    setState(() {
      _weeklyData = {
        'dailyCompletion': dailyData,
        'water': waterData,
        'exercise': exerciseData,
      };
    });
  }

  Future<void> _loadMonthlyReport() async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0);

    final routines = await _storage.getDailyRoutinesForRange(startOfMonth, endOfMonth);

    // Weekly aggregates
    List<Map<String, dynamic>> weeklyData = [];
    for (int week = 0; week < 5; week++) {
      final weekStart = startOfMonth.add(Duration(days: week * 7));
      final weekEnd = weekStart.add(const Duration(days: 6));
      if (weekStart.isAfter(endOfMonth)) break;

      int totalTasks = 0, completedTasks = 0;
      int totalPrayers = 0, completedPrayers = 0;
      int totalWater = 0;
      int totalExercise = 0;

      for (int i = 0; i < 7; i++) {
        final date = weekStart.add(Duration(days: i));
        if (date.isAfter(endOfMonth)) break;

        final routine = routines.where((r) => _isSameDay(r.date, date)).firstOrNull;
        if (routine != null) {
          for (final task in routine.tasks) {
            if (task.isPrayer) {
              totalPrayers++;
              if (task.status == TaskStatus.done) completedPrayers++;
            } else {
              totalTasks++;
              if (task.status == TaskStatus.done) completedTasks++;
            }
          }
        }

        final waterEntries = await _storage.getWaterEntries(_formatDate(date));
        totalWater += waterEntries.fold(0, (sum, e) => sum + e.amountMl);

        final exerciseEntries = await _storage.getExerciseEntries(_formatDate(date));
        totalExercise += exerciseEntries.fold(0, (sum, e) => sum + e.durationMinutes);
      }

      weeklyData.add({
        'week': week + 1,
        'taskRate': totalTasks > 0 ? (completedTasks / totalTasks * 100).toInt() : 0,
        'prayerRate': totalPrayers > 0 ? (completedPrayers / totalPrayers * 100).toInt() : 0,
        'totalWater': totalWater,
        'totalExercise': totalExercise,
      });
    }

    // Monthly expenses
    final expenses = await _storage.getExpenseEntriesForMonth(now);
    double totalExpenses = expenses.fold(0, (sum, e) => sum + e.amount);

    Map<ExpenseCategory, double> expensesByCategory = {};
    for (final e in expenses) {
      expensesByCategory[e.category] = (expensesByCategory[e.category] ?? 0) + e.amount;
    }

    setState(() {
      _monthlyData = {
        'weekly': weeklyData,
        'totalExpenses': totalExpenses,
        'expensesByCategory': expensesByCategory,
      };
    });
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final l10n = AppLocalizations.of(context)!;
    final isRTL = settings.languageCode == 'ur' || settings.languageCode == 'ar';

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.reports),
          bottom: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabs: [
              Tab(text: l10n.muhasaba),
              Tab(text: l10n.streaks),
              Tab(text: l10n.weeklyReport),
              Tab(text: l10n.monthlyReport),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildMuhasabaTab(settings, l10n),
            _buildStreaksTab(settings, l10n),
            _buildWeeklyTab(settings, l10n),
            _buildMonthlyTab(settings, l10n),
          ],
        ),
      ),
    );
  }

  Widget _buildMuhasabaTab(AppSettings settings, AppLocalizations l10n) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Prayer Card
          _buildMetricCard(
            title: l10n.prayerCompletion,
            value: '${_muhasabaData['prayerCompletionRate'] ?? 0}%',
            subtitle: '${_muhasabaData['completedPrayers'] ?? 0}/${_muhasabaData['totalPrayers'] ?? 0} ${l10n.prayers}',
            icon: Icons.mosque,
            color: Colors.green,
            settings: settings,
          ).animate().fadeIn().slideY(begin: 0.2),

          const SizedBox(height: 16),

          // Fasting Card
          _buildMetricCard(
            title: l10n.fastingCompletion,
            value: '${_muhasabaData['fastingCompletionRate'] ?? 0}%',
            subtitle: '${_muhasabaData['completedFasts'] ?? 0}/${_muhasabaData['totalFasts'] ?? 0} ${l10n.fasts}',
            icon: Icons.fastfood,
            color: Colors.orange,
            settings: settings,
          ).animate().fadeIn().slideY(begin: 0.2, delay: 100.ms),

          const SizedBox(height: 16),

          // Quran Card
          _buildMetricCard(
            title: l10n.quranProgress,
            value: '${_muhasabaData['quranBookmarks'] ?? 0}',
            subtitle: l10n.bookmarksSaved,
            icon: Icons.menu_book,
            color: Colors.blue,
            settings: settings,
          ).animate().fadeIn().slideY(begin: 0.2, delay: 200.ms),

          const SizedBox(height: 16),

          // Dhikr Card
          _buildMetricCard(
            title: l10n.totalDhikr,
            value: (_muhasabaData['totalDhikr'] ?? 0).toString(),
            subtitle: '${l10n.streak}: ${_muhasabaData['tasbihStreak'] ?? 0} ${l10n.days}',
            icon: Icons.spa,
            color: Colors.purple,
            settings: settings,
          ).animate().fadeIn().slideY(begin: 0.2, delay: 300.ms),

          const SizedBox(height: 24),

          // Chart: Prayer completion over last 7 days
          Text(l10n.weeklyTrend, style: FontService.latinTextStyle(settings: settings, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildWeeklyPrayerChart(settings, l10n),
        ],
      ),
    );
  }

  Widget _buildStreaksTab(AppSettings settings, AppLocalizations l10n) {
    final streaks = [
      {'label': l10n.prayerStreak, 'value': _streakData['prayerStreak'] ?? 0, 'icon': Icons.mosque, 'color': Colors.green},
      {'label': l10n.fastingStreak, 'value': _streakData['fastingStreak'] ?? 0, 'icon': Icons.fastfood, 'color': Colors.orange},
      {'label': l10n.tasbihStreak, 'value': _streakData['tasbihStreak'] ?? 0, 'icon': Icons.mosque, 'color': Colors.purple},
      {'label': l10n.waterStreak, 'value': _streakData['waterStreak'] ?? 0, 'icon': Icons.water_drop, 'color': Colors.blue},
      {'label': l10n.exerciseStreak, 'value': _streakData['exerciseStreak'] ?? 0, 'icon': Icons.fitness_center, 'color': Colors.red},
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: streaks.map((streak) {
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: [
                  (streak['color'] as Color).withOpacity(0.1),
                  (streak['color'] as Color).withOpacity(0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: streak['color'] as Color,
                  child: Icon(streak['icon'] as IconData, color: Colors.white, size: 36),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        streak['label'] as String,
                        style: FontService.latinTextStyle(settings: settings, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${streak['value']} ${l10n.days}',
                        style: FontService.latinTextStyle(
                          settings: settings,
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: streak['color'] as Color,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  streak['value'] > 0 ? Icons.local_fire_department : Icons.local_fire_department_outlined,
                  color: streak['value'] > 0 ? Colors.orange : Colors.grey,
                  size: 32,
                ),
              ],
            ),
          ),
        ).animate().fadeIn().slideX(begin: 0.2);
      }).toList(),
    );
  }

  Widget _buildWeeklyTab(AppSettings settings, AppLocalizations l10n) {
    final dailyData = _weeklyData['dailyCompletion'] as List<Map<String, dynamic>>? ?? [];
    final waterData = _weeklyData['water'] as List<Map<String, dynamic>>? ?? [];
    final exerciseData = _weeklyData['exercise'] as List<Map<String, dynamic>>? ?? [];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Task Completion Chart
          Text(l10n.taskCompletion, style: FontService.latinTextStyle(settings: settings, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildBarChart(
            data: dailyData,
            getValue: (d) => (d['rate'] as int).toDouble(),
            getLabel: (d) => _getDayLabel(d['day'] as int, settings),
            color: Theme.of(context).colorScheme.primary,
            settings: settings,
            l10n: l10n,
          ),

          const SizedBox(height: 24),

          // Water Intake Chart
          Text(l10n.waterIntake, style: FontService.latinTextStyle(settings: settings, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildBarChart(
            data: waterData,
            getValue: (d) => ((d['ml'] as int) / 1000).toDouble(),
            getLabel: (d) => _getDayLabel(d['day'] as int, settings),
            color: Colors.blue,
            settings: settings,
            l10n: l10n,
            unit: 'L',
          ),

          const SizedBox(height: 24),

          // Exercise Chart
          Text(l10n.exercise, style: FontService.latinTextStyle(settings: settings, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildBarChart(
            data: exerciseData,
            getValue: (d) => (d['minutes'] as int).toDouble(),
            getLabel: (d) => _getDayLabel(d['day'] as int, settings),
            color: Colors.red,
            settings: settings,
            l10n: l10n,
            unit: 'min',
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyTab(AppSettings settings, AppLocalizations l10n) {
    final weeklyData = _monthlyData['weekly'] as List? ?? [];
    final expensesByCategory = _monthlyData['expensesByCategory'] as Map<ExpenseCategory, double>? ?? {};
    final totalExpenses = _monthlyData['totalExpenses'] as double? ?? 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Weekly Progress
          Text(l10n.weeklyProgress, style: FontService.latinTextStyle(settings: settings, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ...weeklyData.map((week) => Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${l10n.week} ${week['week']}', style: FontService.latinTextStyle(settings: settings, fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _buildMiniProgress(l10n.tasks, week['taskRate'] as int, Colors.blue, settings)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildMiniProgress(l10n.prayers, week['prayerRate'] as int, Colors.green, settings)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _buildMiniProgress(l10n.water, ((week['totalWater'] as int) ~/ 1000).toString(), Colors.blue, settings, isValue: true)),
                      const SizedBox(width: 12),
                      Expanded(child: _buildMiniProgress(l10n.exercise, '${week['totalExercise']} ${l10n.min}', Colors.red, settings, isValue: true)),
                    ],
                  ),
                ],
              ),
            ),
          )).toList(),

          const SizedBox(height: 24),

          // Expenses
          Text(l10n.expenses, style: FontService.latinTextStyle(settings: settings, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(l10n.totalExpenses, style: FontService.latinTextStyle(settings: settings, fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('Rs. ${totalExpenses.toStringAsFixed(0)}', style: FontService.latinTextStyle(settings: settings, fontSize: 24, fontWeight: FontWeight.bold, color: Colors.red)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  expensesByCategory.isNotEmpty
                      ? _buildPieChart(expensesByCategory, settings)
                      : Text(l10n.noExpenseData, style: FontService.latinTextStyle(settings: settings, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    required AppSettings settings,
  }) {
    return Card(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: color.withOpacity(0.2),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: FontService.latinTextStyle(settings: settings, fontSize: 14, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                  const SizedBox(height: 4),
                  Text(value, style: FontService.latinTextStyle(settings: settings, fontSize: 28, fontWeight: FontWeight.bold, color: color)),
                  Text(subtitle, style: FontService.latinTextStyle(settings: settings, fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMiniProgress(String label, dynamic value, Color color, AppSettings settings, {bool isValue = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: FontService.latinTextStyle(settings: settings, fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
        const SizedBox(height: 4),
        Text(
          isValue ? '$value' : '$value%',
          style: FontService.latinTextStyle(settings: settings, fontSize: 18, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }

  Widget _buildWeeklyPrayerChart(AppSettings settings, AppLocalizations l10n) {
    // Placeholder for line chart
    return SizedBox(
      height: 200,
      child: Card(
        child: Center(
          child: Text(l10n.chartComingSoon, style: FontService.latinTextStyle(settings: settings)),
        ),
      ),
    );
  }

  Widget _buildBarChart({
    required List<Map<String, dynamic>> data,
    required double Function(Map<String, dynamic>) getValue,
    required String Function(Map<String, dynamic>) getLabel,
    required Color color,
    required AppSettings settings,
    required AppLocalizations l10n,
    String unit = '%',
  }) {
    if (data.isEmpty) {
      return SizedBox(
        height: 200,
        child: Card(
          child: Center(child: Text(l10n.noDataAvailable, style: FontService.latinTextStyle(settings: settings))),
        ),
      );
    }

    return SizedBox(
      height: 200,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: (data.map(getValue).cast<double>().reduce((a, b) => a > b ? a : b)) * 1.2,
              barTouchData: BarTouchData(enabled: true),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();
                      if (index >= 0 && index < data.length) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(getLabel(data[index]), style: FontService.latinTextStyle(settings: settings, fontSize: 10)),
                        );
                      }
                      return const SizedBox();
                    },
                  ),
                ),
                leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              borderData: FlBorderData(show: false),
              barGroups: data.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;
                return BarChartGroupData(
                  x: index,
                  barRods: [
                    BarChartRodData(
                      toY: getValue(item),
                      color: color,
                      width: 20,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPieChart(Map<ExpenseCategory, double> data, AppSettings settings) {
    return SizedBox(
      height: 200,
      child: PieChart(
        PieChartData(
          sections: data.entries.map((entry) {
            final total = data.values.fold(0.0, (a, b) => a + b);
            final percentage = (entry.value / total * 100);
            return PieChartSectionData(
              value: entry.value,
              title: '${percentage.toStringAsFixed(0)}%',
              color: _getExpenseColor(entry.key),
              radius: 60,
              titleStyle: FontService.latinTextStyle(settings: settings, fontSize: 12, color: Colors.white, fontWeight: FontWeight.bold),
            );
          }).toList(),
          sectionsSpace: 2,
          centerSpaceRadius: 40,
        ),
      ),
    );
  }

  Color _getExpenseColor(ExpenseCategory cat) {
    switch (cat) {
      case ExpenseCategory.food: return Colors.orange;
      case ExpenseCategory.transport: return Colors.blue;
      case ExpenseCategory.shopping: return Colors.purple;
      case ExpenseCategory.bills: return Colors.red;
      case ExpenseCategory.health: return Colors.green;
      case ExpenseCategory.education: return Colors.indigo;
      case ExpenseCategory.entertainment: return Colors.pink;
      case ExpenseCategory.other: return Colors.grey;
    }
  }

  String _getDayLabel(int day, AppSettings settings) {
    const labels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const labelsUrdu = ['پیر', 'منگل', 'بدھ', 'جمعرات', 'جمعہ', 'ہفتہ', 'اتوار'];

    if (settings.languageCode == 'ur') return labelsUrdu[day];
    if (settings.languageCode == 'roman') return labels[day];
    return labels[day];
  }
}
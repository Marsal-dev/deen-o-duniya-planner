import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../services/storage_service.dart';
import '../../services/font_service.dart';
import '../../models/app_settings.dart';
import '../../models/routine.dart';
import '../../models/worldly_models.dart';
import '../../l10n/app_localizations.dart';

/// Worldly screen with all life trackers
class WorldlyScreen extends StatefulWidget {
  const WorldlyScreen({super.key});

  @override
  State<WorldlyScreen> createState() => _WorldlyScreenState();
}

class _WorldlyScreenState extends State<WorldlyScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final StorageService _storage = StorageService.instance;

  // Tracker data
  List<TodoItem> _todos = [];
  List<WaterEntry> _waterEntries = [];
  List<ExerciseEntry> _exerciseEntries = [];
  List<SleepEntry> _sleepEntries = [];
  List<MedicineEntry> _medicineEntries = [];
  List<ExpenseEntry> _expenseEntries = [];
  List<LoanEntry> _loanEntries = [];

  // Timer state
  TimerState _timerState = TimerState.stopped;
  Duration _timerDuration = Duration.zero;
  Duration _timerInitial = const Duration(minutes: 25); // Pomodoro default
  late Ticker _timerTicker;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 8, vsync: this);
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    await _storage.init();
    final today = DateTime.now();
    final dateKey = _dateKey(today);

    // Load all data in parallel
    final results = await Future.wait([
      _storage.getTodos(dateKey),
      _storage.getWaterEntries(dateKey),
      _storage.getExerciseEntries(dateKey),
      _storage.getSleepEntries(dateKey),
      _storage.getMedicineEntries(dateKey),
      _storage.getExpenseEntriesForDate(dateKey),
      _storage.getLoanEntriesForDate(dateKey),
    ]);

    setState(() {
      _todos = results[0] as List<TodoItem>;
      _waterEntries = results[1] as List<WaterEntry>;
      _exerciseEntries = results[2] as List<ExerciseEntry>;
      _sleepEntries = results[3] as List<SleepEntry>;
      _medicineEntries = results[4] as List<MedicineEntry>;
      _expenseEntries = results[5] as List<ExpenseEntry>;
      _loanEntries = results[6] as List<LoanEntry>;
    });
  }

  String _dateKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  void _startTimerTicker() {
    _timerTicker = createTicker((elapsed) {
      if (_timerState == TimerState.running) {
        setState(() {
          _timerDuration -= const Duration(seconds: 1);
          if (_timerDuration <= Duration.zero) {
            _timerDuration = Duration.zero;
            _timerState = TimerState.finished;
            _timerTicker.stop();
            _playTimerComplete();
          }
        });
      }
    });
    _timerTicker.start();
  }

  void _playTimerComplete() {
    // Play sound/vibration
  }

  void _toggleTimer() {
    setState(() {
      if (_timerState == TimerState.running) {
        _timerState = TimerState.paused;
        _timerTicker.stop();
      } else if (_timerState == TimerState.paused) {
        _timerState = TimerState.running;
        _timerTicker.start();
      } else {
        _timerState = TimerState.running;
        _timerDuration = _timerInitial;
        _startTimerTicker();
      }
    });
  }

  void _resetTimer() {
    setState(() {
      _timerState = TimerState.stopped;
      _timerDuration = _timerInitial;
      _timerTicker.stop();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _timerTicker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final l10n = AppLocalizations.of(context)!;
    final isRTL = settings.languageCode == 'ur' || settings.languageCode == 'ar';

    final tabs = [
      (Icons.checklist, l10n.todo),
      (Icons.timer, l10n.timer),
      (Icons.water_drop, l10n.water),
      (Icons.fitness_center, l10n.exercise),
      (Icons.bedtime, l10n.sleep),
      (Icons.medication, l10n.medicine),
      (Icons.attach_money, l10n.expenses),
      (Icons.account_balance, l10n.loans),
    ];

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.worldly),
          bottom: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabs: tabs.map((t) => Tab(icon: Icon(t.$1), text: t.$2)).toList(),
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildTodoTab(settings, l10n),
            _buildTimerTab(settings, l10n),
            _buildWaterTab(settings, l10n),
            _buildExerciseTab(settings, l10n),
            _buildSleepTab(settings, l10n),
            _buildMedicineTab(settings, l10n),
            _buildExpenseTab(settings, l10n),
            _buildLoanTab(settings, l10n),
          ],
        ),
        floatingActionButton: _buildTabFAB(),
      ),
    );
  }

  Widget _buildTabFAB() {
    final index = _tabController.index;
    switch (index) {
      case 0: return FloatingActionButton(onPressed: () => _showTodoDialog(), child: const Icon(Icons.add));
      case 1: return FloatingActionButton(onPressed: _toggleTimer, child: Icon(_timerState == TimerState.running ? Icons.pause : Icons.play_arrow));
      case 2: return FloatingActionButton(onPressed: () => _addWaterEntry(250), child: const Icon(Icons.add));
      case 3: return FloatingActionButton(onPressed: () => _showExerciseDialog(), child: const Icon(Icons.add));
      case 4: return FloatingActionButton(onPressed: () => _showSleepDialog(), child: const Icon(Icons.add));
      case 5: return FloatingActionButton(onPressed: () => _showMedicineDialog(), child: const Icon(Icons.add));
      case 6: return FloatingActionButton(onPressed: () => _showExpenseDialog(), child: const Icon(Icons.add));
      case 7: return FloatingActionButton(onPressed: () => _showLoanDialog(), child: const Icon(Icons.add));
      default: return const SizedBox();
    }
  }

  // ============ TODO TAB ============
  Widget _buildTodoTab(AppSettings settings, AppLocalizations l10n) {
    final pending = _todos.where((t) => !t.isDone).toList();
    final done = _todos.where((t) => t.isDone).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Stats
        Row(
          children: [
            Expanded(child: _buildStatCard(l10n.pending, pending.length.toString(), Icons.pending, Colors.orange, settings)),
            const SizedBox(width: 12),
            Expanded(child: _buildStatCard(l10n.completed, done.length.toString(), Icons.check_circle, Colors.green, settings)),
          ],
        ).animate().fadeIn().slideY(begin: -0.2),

        const SizedBox(height: 16),

        // Pending todos
        if (pending.isNotEmpty) ...[
          Text(l10n.pendingTasks, style: FontService.latinTextStyle(settings: settings, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...pending.map((todo) => _buildTodoItem(todo, settings, l10n)).toList(),
        ],

        // Completed todos
        if (done.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(l10n.completedTasks, style: FontService.latinTextStyle(settings: settings, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...done.map((todo) => _buildTodoItem(todo, settings, l10n)).toList(),
        ],

        if (_todos.isEmpty)
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.checklist, size: 64, color: Theme.of(context).colorScheme.onSurfaceVariant),
                const SizedBox(height: 16),
                Text(l10n.noTodosYet, style: FontService.latinTextStyle(settings: settings, fontSize: 18)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color, AppSettings settings) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(value, style: FontService.latinTextStyle(settings: settings, fontSize: 28, fontWeight: FontWeight.bold, color: color)),
            Text(label, style: FontService.latinTextStyle(settings: settings, fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }

  Widget _buildTodoItem(TodoItem todo, AppSettings settings, AppLocalizations l10n) {
    return Card(
      child: ListTile(
        leading: Checkbox(
          value: todo.isDone,
          onChanged: (v) => _toggleTodo(todo),
        ),
        title: Text(todo.title, style: FontService.latinTextStyle(settings: settings, decoration: todo.isDone ? TextDecoration.lineThrough : null)),
        subtitle: todo.description.isNotEmpty ? Text(todo.description, style: FontService.latinTextStyle(settings: settings, fontSize: 12)) : null,
        trailing: IconButton(icon: const Icon(Icons.delete), onPressed: () => _deleteTodo(todo)),
        onTap: () => _editTodo(todo),
      ),
    );
  }

  void _toggleTodo(TodoItem todo) {
    final updated = todo.copyWith(isDone: !todo.isDone);
    _storage.saveTodo(_dateKey(DateTime.now()), updated);
    setState(() {
      final index = _todos.indexWhere((t) => t.id == todo.id);
      if (index != -1) _todos[index] = updated;
    });
  }

  void _deleteTodo(TodoItem todo) {
    _storage.deleteTodo(_dateKey(DateTime.now()), todo.id);
    setState(() => _todos.removeWhere((t) => t.id == todo.id));
  }

  void _editTodo(TodoItem todo) => _showTodoDialog(todo: todo);

  void _showTodoDialog({TodoItem? todo}) {
    final titleController = TextEditingController(text: todo?.title ?? '');
    final descController = TextEditingController(text: todo?.description ?? '');
    DateTime? dueDate = todo?.dueDate;
    int priority = todo?.priority ?? 1;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(todo == null ? AppLocalizations.of(context)!.addTodo : AppLocalizations.of(context)!.editTodo),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleController, decoration: InputDecoration(labelText: AppLocalizations.of(context)!.title)),
                TextField(controller: descController, decoration: InputDecoration(labelText: AppLocalizations.of(context)!.description), maxLines: 3),
                const SizedBox(height: 16),
                ListTile(
                  title: Text(AppLocalizations.of(context)!.dueDate),
                  subtitle: Text(dueDate != null ? dueDate.toString().split(' ')[0] : AppLocalizations.of(context)!.none),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(context: context, initialDate: dueDate ?? DateTime.now(), firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365)));
                    if (date != null) setState(() => dueDate = date);
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  value: priority,
                  decoration: InputDecoration(labelText: AppLocalizations.of(context)!.priority),
                  items: [
                    DropdownMenuItem(value: 1, child: Text(AppLocalizations.of(context)!.low)),
                    DropdownMenuItem(value: 2, child: Text(AppLocalizations.of(context)!.medium)),
                    DropdownMenuItem(value: 3, child: Text(AppLocalizations.of(context)!.high)),
                  ],
                  onChanged: (v) => setState(() => priority = v ?? 1),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(AppLocalizations.of(context)!.cancel)),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.isEmpty) return;
                final newTodo = TodoItem(
                  id: todo?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                  title: titleController.text,
                  description: descController.text,
                  isDone: todo?.isDone ?? false,
                  dueDate: dueDate,
                  priority: priority,
                  createdAt: todo?.createdAt ?? DateTime.now(),
                );
                _storage.saveTodo(_dateKey(DateTime.now()), newTodo);
                setState(() {
                  if (todo != null) {
                    _todos[_todos.indexWhere((t) => t.id == todo.id)] = newTodo;
                  } else {
                    _todos.add(newTodo);
                  }
                });
                Navigator.pop(context);
              },
              child: Text(AppLocalizations.of(context)!.save),
            ),
          ],
        ),
      ),
    );
  }

  // ============ TIMER TAB ============
  Widget _buildTimerTab(AppSettings settings, AppLocalizations l10n) {
    final minutes = _timerDuration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = _timerDuration.inSeconds.remainder(60).toString().padLeft(2, '0');

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Preset buttons
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildTimerPreset(l10n.pomodoro, const Duration(minutes: 25), settings),
              _buildTimerPreset(l10n.shortBreak, const Duration(minutes: 5), settings),
              _buildTimerPreset(l10n.longBreak, const Duration(minutes: 15), settings),
              _buildTimerPreset(l10n.custom, null, settings, isCustom: true),
            ],
          ).animate().fadeIn().slideY(begin: 0.2),

          const SizedBox(height: 48),

          // Main timer display
          GestureDetector(
            onTap: _toggleTimer,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: _timerState == TimerState.running
                      ? [Colors.red.shade400, Colors.red.shade700]
                      : _timerState == TimerState.finished
                          ? [Colors.green.shade400, Colors.green.shade700]
                          : [Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.primaryContainer],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (_timerState == TimerState.running ? Colors.red : Theme.of(context).colorScheme.primary).withOpacity(0.4),
                    blurRadius: 30,
                    spreadRadius: 10,
                  ),
                ],
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$minutes:$seconds',
                      style: FontService.latinTextStyle(settings: settings, fontSize: 72, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    Text(
                      _timerState == TimerState.running ? l10n.running : _timerState == TimerState.finished ? l10n.finished : l10n.tapToStart,
                      style: FontService.latinTextStyle(settings: settings, fontSize: 16, color: Colors.white.withOpacity(0.8)),
                    ),
                  ],
                ),
              ),
            ),
          ).animate().scale(duration: 300.ms),

          const SizedBox(height: 32),

          // Control buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.filled(
                icon: const Icon(Icons.refresh),
                iconSize: 28,
                onPressed: _resetTimer,
                tooltip: l10n.reset,
              ),
              const SizedBox(width: 24),
              IconButton.filled(
                icon: Icon(_timerState == TimerState.running ? Icons.pause_circle : Icons.play_circle),
                iconSize: 48,
                onPressed: _toggleTimer,
                tooltip: _timerState == TimerState.running ? l10n.pause : l10n.start,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimerPreset(String label, Duration? duration, AppSettings settings, {bool isCustom = false}) {
    return InkWell(
      onTap: () {
        if (isCustom) {
          _showCustomTimerDialog(settings);
        } else if (duration != null) {
          setState(() {
            _timerInitial = duration;
            _timerDuration = duration;
            _timerState = TimerState.stopped;
          });
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        ),
        child: Text(
          isCustom ? '⚙️ $label' : label,
          style: FontService.latinTextStyle(settings: settings, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  void _showCustomTimerDialog(AppSettings settings) {
    final minutesController = TextEditingController(text: '25');
    final secondsController = TextEditingController(text: '0');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.customTimer),
        content: Row(
          children: [
            Expanded(child: TextField(controller: minutesController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: AppLocalizations.of(context)!.minutes))),
            const SizedBox(width: 16),
            Expanded(child: TextField(controller: secondsController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: AppLocalizations.of(context)!.seconds))),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(AppLocalizations.of(context)!.cancel)),
          ElevatedButton(
            onPressed: () {
              final min = int.tryParse(minutesController.text) ?? 0;
              final sec = int.tryParse(secondsController.text) ?? 0;
              final duration = Duration(minutes: min, seconds: sec);
              if (duration > Duration.zero) {
                setState(() {
                  _timerInitial = duration;
                  _timerDuration = duration;
                  _timerState = TimerState.stopped;
                });
              }
              Navigator.pop(context);
            },
            child: Text(AppLocalizations.of(context)!.set),
          ),
        ],
      ),
    );
  }

  // ============ WATER TAB ============
  Widget _buildWaterTab(AppSettings settings, AppLocalizations l10n) {
    final totalMl = _waterEntries.fold(0, (sum, e) => sum + e.amountMl);
    final targetMl = 2000; // 2L default
    final progress = (totalMl / targetMl).clamp(0.0, 1.0);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Progress card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(l10n.waterIntake, style: FontService.latinTextStyle(settings: settings, fontSize: 20, fontWeight: FontWeight.bold)),
                    Text('$totalMl / ${targetMl}ml', style: FontService.latinTextStyle(settings: settings, fontSize: 18, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)),
                  ],
                ),
                const SizedBox(height: 16),
                LinearProgressIndicator(value: progress, minHeight: 20, borderRadius: BorderRadius.circular(10)),
                const SizedBox(height: 8),
                Text('${(progress * 100).toInt()}%', style: FontService.latinTextStyle(settings: settings, fontSize: 14, color: Theme.of(context).colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
        ).animate().fadeIn().slideY(begin: -0.2),

        const SizedBox(height: 16),

        // Quick add buttons
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _buildQuickAddButton('250ml', Icons.local_drink, () => _addWaterEntry(250), settings),
            _buildQuickAddButton('500ml', Icons.local_drink_outlined, () => _addWaterEntry(500), settings),
            _buildQuickAddButton('750ml', Icons.water_drop, () => _addWaterEntry(750), settings),
            _buildQuickAddButton('1L', Icons.water, () => _addWaterEntry(1000), settings),
          ],
        ).animate().fadeIn().slideY(begin: 0.2),

        const SizedBox(height: 16),

        // History
        Text(l10n.todayEntries, style: FontService.latinTextStyle(settings: settings, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ..._waterEntries.reversed.map((e) => Card(
          child: ListTile(
            leading: const Icon(Icons.water_drop, color: Colors.blue),
            title: Text('${e.amountMl}ml', style: FontService.latinTextStyle(settings: settings, fontWeight: FontWeight.bold)),
            subtitle: Text(e.time.toString().substring(11, 16), style: FontService.latinTextStyle(settings: settings, fontSize: 12)),
            trailing: IconButton(icon: const Icon(Icons.delete), onPressed: () => _deleteWaterEntry(e)),
          ),
        )),
      ],
    );
  }

  Widget _buildQuickAddButton(String label, IconData icon, VoidCallback onTap, AppSettings settings) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20),
            const SizedBox(width: 8),
            Text(label, style: FontService.latinTextStyle(settings: settings, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)),
          ],
        ),
      ),
    );
  }

  void _addWaterEntry(int amount) {
    final entry = WaterEntry(id: DateTime.now().millisecondsSinceEpoch.toString(), amountMl: amount, time: DateTime.now());
    _storage.saveWaterEntry(_dateKey(DateTime.now()), entry);
    setState(() => _waterEntries.add(entry));
  }

  void _deleteWaterEntry(WaterEntry entry) {
    _storage.deleteWaterEntry(_dateKey(DateTime.now()), entry.id);
    setState(() => _waterEntries.removeWhere((e) => e.id == entry.id));
  }

  // ============ EXERCISE TAB ============
  Widget _buildExerciseTab(AppSettings settings, AppLocalizations l10n) {
    final totalMinutes = _exerciseEntries.fold(0, (sum, e) => sum + e.durationMinutes);
    final totalCalories = _exerciseEntries.fold(0, (sum, e) => sum + e.caloriesBurned);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(child: _buildStatCard(l10n.totalMinutes, totalMinutes.toString(), Icons.timer, Colors.blue, settings)),
            const SizedBox(width: 12),
            Expanded(child: _buildStatCard(l10n.caloriesBurned, totalCalories.toString(), Icons.local_fire_department, Colors.orange, settings)),
          ],
        ),
        const SizedBox(height: 16),
        Text(l10n.todayWorkouts, style: FontService.latinTextStyle(settings: settings, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ..._exerciseEntries.reversed.map((e) => Card(
          child: ListTile(
            leading: CircleAvatar(backgroundColor: Colors.green, child: Icon(_getExerciseIcon(e.type), color: Colors.white)),
            title: Text(e.name, style: FontService.latinTextStyle(settings: settings, fontWeight: FontWeight.bold)),
            subtitle: Text('${e.durationMinutes} min • ${e.caloriesBurned} cal', style: FontService.latinTextStyle(settings: settings, fontSize: 12)),
            trailing: IconButton(icon: const Icon(Icons.delete), onPressed: () => _deleteExerciseEntry(e)),
          ),
        )),
      ],
    );
  }

  IconData _getExerciseIcon(ExerciseType type) {
    switch (type) {
      case ExerciseType.walking: return Icons.directions_walk;
      case ExerciseType.running: return Icons.directions_run;
      case ExerciseType.cycling: return Icons.directions_bike;
      case ExerciseType.swimming: return Icons.pool;
      case ExerciseType.yoga: return Icons.self_improvement;
      case ExerciseType.weightlifting: return Icons.fitness_center;
      case ExerciseType.other: return Icons.sports;
    }
  }

  void _showExerciseDialog({ExerciseEntry? entry}) {
    final nameController = TextEditingController(text: entry?.name ?? '');
    final durationController = TextEditingController(text: entry?.durationMinutes.toString() ?? '30');
    final caloriesController = TextEditingController(text: entry?.caloriesBurned.toString() ?? '100');
    ExerciseType type = entry?.type ?? ExerciseType.walking;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(entry == null ? AppLocalizations.of(context)!.addExercise : AppLocalizations.of(context)!.editExercise),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameController, decoration: InputDecoration(labelText: AppLocalizations.of(context)!.name)),
                const SizedBox(height: 16),
                DropdownButtonFormField<ExerciseType>(
                  value: type,
                  decoration: InputDecoration(labelText: AppLocalizations.of(context)!.type),
                  items: ExerciseType.values.map((t) => DropdownMenuItem(value: t, child: Text(_exerciseTypeLabel(t)))).toList(),
                  onChanged: (v) => setState(() => type = v ?? ExerciseType.walking),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: TextField(controller: durationController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: AppLocalizations.of(context)!.minutes))),
                    const SizedBox(width: 16),
                    Expanded(child: TextField(controller: caloriesController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: AppLocalizations.of(context)!.calories))),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(AppLocalizations.of(context)!.cancel)),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isEmpty) return;
                final newEntry = ExerciseEntry(
                  id: entry?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameController.text,
                  type: type,
                  durationMinutes: int.tryParse(durationController.text) ?? 0,
                  caloriesBurned: int.tryParse(caloriesController.text) ?? 0,
                  date: DateTime.now(),
                );
                _storage.saveExerciseEntry(_dateKey(DateTime.now()), newEntry);
                setState(() {
                  if (entry != null) {
                    _exerciseEntries[_exerciseEntries.indexWhere((e) => e.id == entry.id)] = newEntry;
                  } else {
                    _exerciseEntries.add(newEntry);
                  }
                });
                Navigator.pop(context);
              },
              child: Text(AppLocalizations.of(context)!.save),
            ),
          ],
        ),
      ),
    );
  }

  String _exerciseTypeLabel(ExerciseType type) {
    switch (type) {
      case ExerciseType.walking: return 'Walking';
      case ExerciseType.running: return 'Running';
      case ExerciseType.cycling: return 'Cycling';
      case ExerciseType.swimming: return 'Swimming';
      case ExerciseType.yoga: return 'Yoga';
      case ExerciseType.weightlifting: return 'Weightlifting';
      case ExerciseType.other: return 'Other';
    }
  }

  void _deleteExerciseEntry(ExerciseEntry entry) {
    _storage.deleteExerciseEntry(_dateKey(DateTime.now()), entry.id);
    setState(() => _exerciseEntries.removeWhere((e) => e.id == entry.id));
  }

  // ============ SLEEP TAB ============
  Widget _buildSleepTab(AppSettings settings, AppLocalizations l10n) {
    final today = _sleepEntries.where((e) => e.date.day == DateTime.now().day).toList();
    Duration totalSleep = Duration.zero;
    for (final e in today) {
      totalSleep += e.wakeUpTime.difference(e.sleepTime);
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Sleep summary
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(l10n.totalSleep, style: FontService.latinTextStyle(settings: settings, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(
                  '${totalSleep.inHours}h ${totalSleep.inMinutes.remainder(60)}m',
                  style: FontService.latinTextStyle(settings: settings, fontSize: 48, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary),
                ),
                const SizedBox(height: 8),
                Text('${l10n.target}: 8h', style: FontService.latinTextStyle(settings: settings, fontSize: 14, color: Theme.of(context).colorScheme.onSurfaceVariant)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(l10n.sleepRecords, style: FontService.latinTextStyle(settings: settings, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ..._sleepEntries.reversed.map((e) => Card(
          child: ListTile(
            leading: const Icon(Icons.bedtime, color: Colors.purple),
            title: Text('${e.sleepTime.toString().substring(11, 16)} - ${e.wakeUpTime.toString().substring(11, 16)}', style: FontService.latinTextStyle(settings: settings, fontWeight: FontWeight.bold)),
            subtitle: Text('${e.wakeUpTime.difference(e.sleepTime).inHours}h ${e.wakeUpTime.difference(e.sleepTime).inMinutes.remainder(60)}m', style: FontService.latinTextStyle(settings: settings, fontSize: 12)),
            trailing: IconButton(icon: const Icon(Icons.delete), onPressed: () => _deleteSleepEntry(e)),
          ),
        )),
      ],
    );
  }

  void _showSleepDialog({SleepEntry? entry}) {
    TimeOfDay sleepTime = TimeOfDay.fromDateTime(entry?.sleepTime ?? DateTime.now().subtract(const Duration(hours: 8)));
    TimeOfDay wakeTime = TimeOfDay.fromDateTime(entry?.wakeUpTime ?? DateTime.now());

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(entry == null ? AppLocalizations.of(context)!.addSleep : AppLocalizations.of(context)!.editSleep),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(AppLocalizations.of(context)!.sleepTime),
                subtitle: Text(sleepTime.format(context)),
                trailing: const Icon(Icons.access_time),
                onTap: () async {
                  final t = await showTimePicker(context: context, initialTime: sleepTime);
                  if (t != null) setState(() => sleepTime = t);
                },
              ),
              ListTile(
                title: Text(AppLocalizations.of(context)!.wakeTime),
                subtitle: Text(wakeTime.format(context)),
                trailing: const Icon(Icons.access_time),
                onTap: () async {
                  final t = await showTimePicker(context: context, initialTime: wakeTime);
                  if (t != null) setState(() => wakeTime = t);
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(AppLocalizations.of(context)!.cancel)),
            ElevatedButton(
              onPressed: () {
                final now = DateTime.now();
                final sleep = DateTime(now.year, now.month, now.day, sleepTime.hour, sleepTime.minute);
                final wake = DateTime(now.year, now.month, now.day, wakeTime.hour, wakeTime.minute);
                if (wake.isBefore(sleep)) {
                  wake.add(const Duration(days: 1));
                }
                final newEntry = SleepEntry(
                  id: entry?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                  date: now,
                  sleepTime: sleep,
                  wakeUpTime: wake,
                  quality: entry?.quality ?? 3,
                );
                _storage.saveSleepEntry(_dateKey(now), newEntry);
                setState(() {
                  if (entry != null) {
                    _sleepEntries[_sleepEntries.indexWhere((e) => e.id == entry.id)] = newEntry;
                  } else {
                    _sleepEntries.add(newEntry);
                  }
                });
                Navigator.pop(context);
              },
              child: Text(AppLocalizations.of(context)!.save),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteSleepEntry(SleepEntry entry) {
    _storage.deleteSleepEntry(_dateKey(entry.date), entry.id);
    setState(() => _sleepEntries.removeWhere((e) => e.id == entry.id));
  }

  // ============ MEDICINE TAB ============
  Widget _buildMedicineTab(AppSettings settings, AppLocalizations l10n) {
    final today = _medicineEntries.where((e) => e.time.day == DateTime.now().day).toList();
    final taken = today.where((e) => e.isTaken).length;
    final total = today.length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(child: _buildStatCard(l10n.taken, taken.toString(), Icons.check_circle, Colors.green, settings)),
            const SizedBox(width: 12),
            Expanded(child: _buildStatCard(l10n.pending, (total - taken).toString(), Icons.pending, Colors.orange, settings)),
          ],
        ),
        const SizedBox(height: 16),
        Text(l10n.todayMedicines, style: FontService.latinTextStyle(settings: settings, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...today.map((e) => Card(
          child: ListTile(
            leading: Checkbox(value: e.isTaken, onChanged: (v) => _toggleMedicine(e)),
            title: Text(e.name, style: FontService.latinTextStyle(settings: settings, decoration: e.isTaken ? TextDecoration.lineThrough : null)),
            subtitle: Text('${e.dosage} • ${e.time.toString().substring(11, 16)}', style: FontService.latinTextStyle(settings: settings, fontSize: 12)),
            trailing: IconButton(icon: const Icon(Icons.delete), onPressed: () => _deleteMedicineEntry(e)),
          ),
        )),
      ],
    );
  }

  void _toggleMedicine(MedicineEntry entry) {
    final updated = entry.copyWith(isTaken: !entry.isTaken);
    _storage.saveMedicineEntry(_dateKey(entry.time), updated);
    setState(() {
      final index = _medicineEntries.indexWhere((e) => e.id == entry.id);
      if (index != -1) _medicineEntries[index] = updated;
    });
  }

  void _showMedicineDialog({MedicineEntry? entry}) {
    final nameController = TextEditingController(text: entry?.name ?? '');
    final dosageController = TextEditingController(text: entry?.dosage ?? '');
    TimeOfDay time = TimeOfDay.fromDateTime(entry?.time ?? DateTime.now());
    int frequency = entry?.frequencyHours ?? 8;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(entry == null ? AppLocalizations.of(context)!.addMedicine : AppLocalizations.of(context)!.editMedicine),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: InputDecoration(labelText: AppLocalizations.of(context)!.name)),
              TextField(controller: dosageController, decoration: InputDecoration(labelText: AppLocalizations.of(context)!.dosage)),
              const SizedBox(height: 16),
              ListTile(
                title: Text(AppLocalizations.of(context)!.time),
                subtitle: Text(time.format(context)),
                trailing: const Icon(Icons.access_time),
                onTap: () async {
                  final t = await showTimePicker(context: context, initialTime: time);
                  if (t != null) setState(() => time = t);
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: frequency,
                decoration: InputDecoration(labelText: AppLocalizations.of(context)!.frequencyHours),
                items: [4, 6, 8, 12, 24].map((h) => DropdownMenuItem(value: h, child: Text('$h ${AppLocalizations.of(context)!.hours}'))).toList(),
                onChanged: (v) => setState(() => frequency = v ?? 8),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(AppLocalizations.of(context)!.cancel)),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isEmpty) return;
                final now = DateTime.now();
                final medTime = DateTime(now.year, now.month, now.day, time.hour, time.minute);
                final newEntry = MedicineEntry(
                  id: entry?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameController.text,
                  dosage: dosageController.text,
                  time: medTime,
                  frequencyHours: frequency,
                  isTaken: entry?.isTaken ?? false,
                );
                _storage.saveMedicineEntry(_dateKey(now), newEntry);
                setState(() {
                  if (entry != null) {
                    _medicineEntries[_medicineEntries.indexWhere((e) => e.id == entry.id)] = newEntry;
                  } else {
                    _medicineEntries.add(newEntry);
                  }
                });
                Navigator.pop(context);
              },
              child: Text(AppLocalizations.of(context)!.save),
            ),
          ],
        ),
      ),
    );
  }

  void _deleteMedicineEntry(MedicineEntry entry) {
    _storage.deleteMedicineEntry(_dateKey(entry.time), entry.id);
    setState(() => _medicineEntries.removeWhere((e) => e.id == entry.id));
  }

  // ============ EXPENSE TAB ============
  Widget _buildExpenseTab(AppSettings settings, AppLocalizations l10n) {
    final today = _expenseEntries.where((e) => e.date.day == DateTime.now().day).toList();
    final total = today.fold(0.0, (sum, e) => sum + e.amount);
    final byCategory = <ExpenseCategory, double>{};
    for (final e in today) {
      byCategory[e.category] = (byCategory[e.category] ?? 0) + e.amount;
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(l10n.todayExpenses, style: FontService.latinTextStyle(settings: settings, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Rs. ${total.toStringAsFixed(0)}', style: FontService.latinTextStyle(settings: settings, fontSize: 48, fontWeight: FontWeight.bold, color: Colors.red)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (byCategory.isNotEmpty) ...[
          Text(l10n.byCategory, style: FontService.latinTextStyle(settings: settings, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...byCategory.entries.map((e) => Card(
            child: ListTile(
              leading: Icon(_getExpenseIcon(e.key), color: _getExpenseColor(e.key)),
              title: Text(_expenseCategoryLabel(e.key), style: FontService.latinTextStyle(settings: settings)),
              trailing: Text('Rs. ${e.value.toStringAsFixed(0)}', style: FontService.latinTextStyle(settings: settings, fontWeight: FontWeight.bold, color: Colors.red)),
            ),
          )),
        ],
        const SizedBox(height: 16),
        Text(l10n.allExpenses, style: FontService.latinTextStyle(settings: settings, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ..._expenseEntries.reversed.map((e) => Card(
          child: ListTile(
            leading: Icon(_getExpenseIcon(e.category), color: _getExpenseColor(e.category)),
            title: Text(e.title, style: FontService.latinTextStyle(settings: settings, fontWeight: FontWeight.bold)),
            subtitle: Text('${_expenseCategoryLabel(e.category)} • ${e.date.toString().split(' ')[0]}', style: FontService.latinTextStyle(settings: settings, fontSize: 12)),
            trailing: Text('Rs. ${e.amount.toStringAsFixed(0)}', style: FontService.latinTextStyle(settings: settings, fontWeight: FontWeight.bold, color: Colors.red)),
            onTap: () => _editExpense(e),
          ),
        )),
      ],
    );
  }

  IconData _getExpenseIcon(ExpenseCategory cat) {
    switch (cat) {
      case ExpenseCategory.food: return Icons.restaurant;
      case ExpenseCategory.transport: return Icons.directions_bus;
      case ExpenseCategory.shopping: return Icons.shopping_bag;
      case ExpenseCategory.bills: return Icons.receipt;
      case ExpenseCategory.health: return Icons.medical_services;
      case ExpenseCategory.education: return Icons.school;
      case ExpenseCategory.entertainment: return Icons.movie;
      case ExpenseCategory.other: return Icons.more_horiz;
    }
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

  String _expenseCategoryLabel(ExpenseCategory cat) {
    switch (cat) {
      case ExpenseCategory.food: return 'Food';
      case ExpenseCategory.transport: return 'Transport';
      case ExpenseCategory.shopping: return 'Shopping';
      case ExpenseCategory.bills: return 'Bills';
      case ExpenseCategory.health: return 'Health';
      case ExpenseCategory.education: return 'Education';
      case ExpenseCategory.entertainment: return 'Entertainment';
      case ExpenseCategory.other: return 'Other';
    }
  }

  void _showExpenseDialog({ExpenseEntry? entry}) {
    final titleController = TextEditingController(text: entry?.title ?? '');
    final amountController = TextEditingController(text: entry?.amount.toString() ?? '');
    ExpenseCategory category = entry?.category ?? ExpenseCategory.food;
    String notes = entry?.notes ?? '';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(entry == null ? AppLocalizations.of(context)!.addExpense : AppLocalizations.of(context)!.editExpense),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleController, decoration: InputDecoration(labelText: AppLocalizations.of(context)!.title)),
                TextField(controller: amountController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: AppLocalizations.of(context)!.amount, prefixText: 'Rs. ')),
                const SizedBox(height: 16),
                DropdownButtonFormField<ExpenseCategory>(
                  value: category,
                  decoration: InputDecoration(labelText: AppLocalizations.of(context)!.category),
                  items: ExpenseCategory.values.map((c) => DropdownMenuItem(value: c, child: Text(_expenseCategoryLabel(c)))).toList(),
                  onChanged: (v) => setState(() => category = v ?? ExpenseCategory.food),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: TextEditingController(text: notes),
                  decoration: InputDecoration(labelText: AppLocalizations.of(context)!.notes),
                  maxLines: 3,
                  onChanged: (v) => notes = v,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(AppLocalizations.of(context)!.cancel)),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.isEmpty || amountController.text.isEmpty) return;
                final newEntry = ExpenseEntry(
                  id: entry?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                  title: titleController.text,
                  amount: double.tryParse(amountController.text) ?? 0,
                  category: category,
                  date: entry?.date ?? DateTime.now(),
                  notes: notes,
                );
                _storage.saveExpenseEntry(newEntry);
                setState(() {
                  if (entry != null) {
                    _expenseEntries[_expenseEntries.indexWhere((e) => e.id == entry.id)] = newEntry;
                  } else {
                    _expenseEntries.add(newEntry);
                  }
                });
                Navigator.pop(context);
              },
              child: Text(AppLocalizations.of(context)!.save),
            ),
          ],
        ),
      ),
    );
  }

  void _editExpense(ExpenseEntry entry) => _showExpenseDialog(entry: entry);

  // ============ LOAN TAB ============
  Widget _buildLoanTab(AppSettings settings, AppLocalizations l10n) {
    final given = _loanEntries.where((e) => e.type == LoanType.given).toList();
    final taken = _loanEntries.where((e) => e.type == LoanType.taken).toList();
    final totalGiven = given.fold(0.0, (sum, e) => sum + e.remainingAmount);
    final totalTaken = taken.fold(0.0, (sum, e) => sum + e.remainingAmount);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(child: _buildStatCard(l10n.moneyGiven, 'Rs. ${totalGiven.toStringAsFixed(0)}', Icons.arrow_upward, Colors.green, settings)),
            const SizedBox(width: 12),
            Expanded(child: _buildStatCard(l10n.moneyTaken, 'Rs. ${totalTaken.toStringAsFixed(0)}', Icons.arrow_downward, Colors.red, settings)),
          ],
        ),
        const SizedBox(height: 16),
        if (given.isNotEmpty) ...[
          Text(l10n.moneyGivenList, style: FontService.latinTextStyle(settings: settings, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...given.map((e) => _buildLoanItem(e, settings, l10n)).toList(),
        ],
        if (taken.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(l10n.moneyTakenList, style: FontService.latinTextStyle(settings: settings, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ...taken.map((e) => _buildLoanItem(e, settings, l10n)).toList(),
        ],
      ],
    );
  }

  Widget _buildLoanItem(LoanEntry entry, AppSettings settings, AppLocalizations l10n) {
    final isOverdue = entry.dueDate.isBefore(DateTime.now()) && entry.remainingAmount > 0;
    return Card(
      color: isOverdue ? Colors.red.withOpacity(0.1) : null,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: entry.type == LoanType.given ? Colors.green : Colors.red,
          child: Icon(entry.type == LoanType.given ? Icons.arrow_upward : Icons.arrow_downward, color: Colors.white),
        ),
        title: Text(entry.personName, style: FontService.latinTextStyle(settings: settings, fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Rs. ${entry.totalAmount.toStringAsFixed(0)} • Paid: Rs. ${entry.paidAmount.toStringAsFixed(0)}', style: FontService.latinTextStyle(settings: settings, fontSize: 12)),
            Text('${l10n.remaining}: Rs. ${entry.remainingAmount.toStringAsFixed(0)} • Due: ${entry.dueDate.toString().split(' ')[0]}', style: FontService.latinTextStyle(settings: settings, fontSize: 12, color: isOverdue ? Colors.red : null)),
          ],
        ),
        trailing: IconButton(icon: const Icon(Icons.delete), onPressed: () => _deleteLoan(entry)),
        onTap: () => _editLoan(entry),
      ),
    );
  }

  void _showLoanDialog({LoanEntry? entry}) {
    final nameController = TextEditingController(text: entry?.personName ?? '');
    final totalController = TextEditingController(text: entry?.totalAmount.toString() ?? '');
    final paidController = TextEditingController(text: entry?.paidAmount.toString() ?? '');
    LoanType type = entry?.type ?? LoanType.given;
    DateTime dueDate = entry?.dueDate ?? DateTime.now().add(const Duration(days: 30));
    String notes = entry?.notes ?? '';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(entry == null ? AppLocalizations.of(context)!.addLoan : AppLocalizations.of(context)!.editLoan),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: nameController, decoration: InputDecoration(labelText: AppLocalizations.of(context)!.personName)),
                TextField(controller: totalController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: AppLocalizations.of(context)!.totalAmount, prefixText: 'Rs. ')),
                TextField(controller: paidController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: AppLocalizations.of(context)!.paidAmount, prefixText: 'Rs. ')),
                const SizedBox(height: 16),
                DropdownButtonFormField<LoanType>(
                  value: type,
                  decoration: InputDecoration(labelText: AppLocalizations.of(context)!.type),
                  items: [
                    DropdownMenuItem(value: LoanType.given, child: Text(AppLocalizations.of(context)!.moneyGiven)),
                    DropdownMenuItem(value: LoanType.taken, child: Text(AppLocalizations.of(context)!.moneyTaken)),
                  ],
                  onChanged: (v) => setState(() => type = v ?? LoanType.given),
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: Text(AppLocalizations.of(context)!.dueDate),
                  subtitle: Text(dueDate.toString().split(' ')[0]),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(context: context, initialDate: dueDate, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365*5)));
                    if (date != null) setState(() => dueDate = date);
                  },
                ),
                const SizedBox(height: 16),
                TextField(decoration: InputDecoration(labelText: AppLocalizations.of(context)!.notes), maxLines: 3, onChanged: (v) => notes = v),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: Text(AppLocalizations.of(context)!.cancel)),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isEmpty || totalController.text.isEmpty) return;
                final total = double.tryParse(totalController.text) ?? 0;
                final paid = double.tryParse(paidController.text) ?? 0;
                final newEntry = LoanEntry(
                  id: entry?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                  personName: nameController.text,
                  type: type,
                  totalAmount: total,
                  paidAmount: paid,
                  remainingAmount: total - paid,
                  dueDate: dueDate,
                  notes: notes,
                  createdAt: entry?.createdAt ?? DateTime.now(),
                );
                _storage.saveLoanEntry(newEntry);
                setState(() {
                  if (entry != null) {
                    _loanEntries[_loanEntries.indexWhere((e) => e.id == entry.id)] = newEntry;
                  } else {
                    _loanEntries.add(newEntry);
                  }
                });
                Navigator.pop(context);
              },
              child: Text(AppLocalizations.of(context)!.save),
            ),
          ],
        ),
      ),
    );
  }

  void _editLoan(LoanEntry entry) => _showLoanDialog(entry: entry);

  void _deleteLoan(LoanEntry entry) {
    _storage.deleteLoanEntry(entry.id);
    setState(() => _loanEntries.removeWhere((e) => e.id == entry.id));
  }
}

// Timer state enum
enum TimerState { stopped, running, paused, finished }
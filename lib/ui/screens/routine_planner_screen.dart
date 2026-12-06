import 'package:flutter/material.dart';
import 'package:deen_o_duniya_planner/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../../models/routine.dart';
import '../../models/app_settings.dart';
import '../../services/storage_service.dart';
import '../../services/notification_service.dart';
import '../../services/alarm_service.dart';
import '../../utils/constants.dart';
import '../widgets/task_editor_dialog.dart';

class RoutinePlannerScreen extends StatefulWidget {
  const RoutinePlannerScreen({super.key});

  @override
  State<RoutinePlannerScreen> createState() => _RoutinePlannerScreenState();
}

class _RoutinePlannerScreenState extends State<RoutinePlannerScreen> {
  final storage = StorageService.instance;
  final _formKey = GlobalKey<FormState>();
  List<RoutineTask> _tasks = [];
  RoutineType _routineType = RoutineType.newRoutine;
  String? _templateId;
  DateTime _selectedDate = DateTime.now();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadExistingRoutine();
  }

  Future<void> _loadExistingRoutine() async {
    setState(() => _loading = true);
    final routine = await storage.getDailyRoutine(_selectedDate);
    if (routine != null) {
      setState(() {
        _tasks = routine.tasks;
        _routineType = routine.routineType;
        _templateId = routine.templateId;
      });
    }
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = context.watch<AppSettings>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.routinePlanner),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _loading ? null : _saveRoutine,
            tooltip: l10n.save,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: Column(
                children: [
                  // Date selector
                  _DateSelector(
                    selectedDate: _selectedDate,
                    onDateChanged: (date) {
                      setState(() => _selectedDate = date);
                      _loadExistingRoutine();
                    },
                  ),
                  // Routine type selector
                  _RoutineTypeSelector(
                    routineType: _routineType,
                    onChanged: (type) {
                      setState(() => _routineType = type);
                      if (type == RoutineType.weekdayTemplate) {
                        _selectTemplate();
                      }
                    },
                  ),
                  // Tasks list
                  Expanded(
                    child: _tasks.isEmpty
                        ? _EmptyTasksView(onAddTask: _addTask)
                        : _TasksList(
                            tasks: _tasks,
                            onAddTask: _addTask,
                            onEditTask: _editTask,
                            onDeleteTask: _deleteTask,
                            onReorder: _reorderTasks,
                          ),
                  ),
                  // Add task button
                  if (_tasks.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _addTask,
                          icon: const Icon(Icons.add),
                          label: Text(l10n.addTask),
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  void _addTask() {
    showDialog(
      context: context,
      builder: (context) => TaskEditorDialog(
        onSave: (task) {
          setState(() {
            _tasks.add(task.copyWith(order: _tasks.length));
          });
        },
      ),
    );
  }

  void _editTask(int index) {
    showDialog(
      context: context,
      builder: (context) => TaskEditorDialog(
        initialTask: _tasks[index],
        onSave: (task) {
          setState(() {
            _tasks[index] = task.copyWith(order: index);
          });
        },
      ),
    );
  }

  void _deleteTask(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.deleteTask),
        content: Text(AppLocalizations.of(context)!.deleteTaskConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          FilledButton(
            onPressed: () {
              setState(() => _tasks.removeAt(index));
              Navigator.pop(context);
            },
            child: Text(AppLocalizations.of(context)!.delete),
          ),
        ],
      ),
    );
  }

  void _reorderTasks(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex--;
      final task = _tasks.removeAt(oldIndex);
      _tasks.insert(newIndex, task);
      // Update order
      for (int i = 0; i < _tasks.length; i++) {
        _tasks[i] = _tasks[i].copyWith(order: i);
      }
    });
  }

  Future<void> _saveRoutine() async {
    if (_tasks.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.addAtLeastOneTask)),
      );
      return;
    }

    setState(() => _loading = true);

    final routine = DailyRoutine(
      date: _selectedDate,
      tasks: _tasks,
      routineType: _routineType,
      templateId: _templateId,
    );

    await storage.saveDailyRoutine(routine);

    // Schedule notifications
    final settings = context.read<AppSettings>();
    final prayerTimes = _getMockPrayerTimes(_selectedDate, settings);
    await NotificationService.instance.rescheduleAll(
      routines: [routine],
      prayerTimes: prayerTimes,
      settings: settings,
    );

    setState(() => _loading = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.routineSaved)),
      );
      Navigator.pop(context);
    }
  }

  void _selectTemplate() async {
    final templates = await storage.getAllWeeklyTemplates();
    if (templates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.noTemplatesAvailable)),
      );
      return;
    }

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.selectTemplate),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: templates.length,
            itemBuilder: (context, index) {
              final template = templates[index];
              return ListTile(
                title: Text(template.getName(context.read<AppSettings>().languageCode)),
                onTap: () {
                  Navigator.pop(context);
                  _applyTemplate(template);
                },
              );
            },
          ),
        ),
      ),
    );
  }

  void _applyTemplate(WeeklyTemplate template) {
    final weekday = _selectedDate.weekday;
    final tasks = template.weekdayTasks[weekday] ?? [];
    setState(() {
      _tasks = tasks.map((t) => t.copyWith(
        status: TaskStatus.pending,
        updatedAt: DateTime.now(),
      )).toList();
      _templateId = template.id;
    });
  }

  Map<String, DateTime> _getMockPrayerTimes(DateTime date, AppSettings settings) {
    final base = DateTime(date.year, date.month, date.day);
    return {
      'Fajr': base.add(const Duration(hours: 5, minutes: 30)),
      'Sunrise': base.add(const Duration(hours: 6, minutes: 45)),
      'Dhuhr': base.add(const Duration(hours: 12, minutes: 30)),
      'Asr': base.add(const Duration(hours: 15, minutes: 45)),
      'Maghrib': base.add(const Duration(hours: 18, minutes: 30)),
      'Isha': base.add(const Duration(hours: 20, minutes: 0)),
    };
  }
}

class _DateSelector extends StatelessWidget {
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateChanged;

  const _DateSelector({
    required this.selectedDate,
    required this.onDateChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.calendar_today, color: theme.primaryColor),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.date, style: theme.textTheme.labelSmall),
                  Text(
                    _formatDate(selectedDate),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            TextButton.icon(
              onPressed: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: DateTime.now().subtract(const Duration(days: 365)),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                );
                if (date != null) onDateChanged(date);
              },
              icon: const Icon(Icons.edit),
              label: Text(l10n.change),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _RoutineTypeSelector extends StatelessWidget {
  final RoutineType routineType;
  final ValueChanged<RoutineType> onChanged;

  const _RoutineTypeSelector({
    required this.routineType,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.routineType, style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            )),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: RoutineType.values.map((type) {
                return ChoiceChip(
                  label: Text(type.label),
                  selected: routineType == type,
                  onSelected: (_) => onChanged(type),
                  selectedColor: theme.primaryColor.withValues(alpha: 0.2),
                  labelStyle: TextStyle(
                    color: routineType == type ? theme.primaryColor : theme.colorScheme.onSurface,
                    fontWeight: routineType == type ? FontWeight.w600 : FontWeight.normal,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyTasksView extends StatelessWidget {
  final VoidCallback onAddTask;

  const _EmptyTasksView({required this.onAddTask});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_task_outlined, size: 64, color: theme.hintColor),
          const SizedBox(height: 16),
          Text(l10n.noTasksYet, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(l10n.addTasksToRoutine, style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.hintColor,
          )),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: onAddTask,
            icon: const Icon(Icons.add),
            label: Text(l10n.addFirstTask),
          ),
        ],
      ),
    );
  }
}

class _TasksList extends StatelessWidget {
  final List<RoutineTask> tasks;
  final VoidCallback onAddTask;
  final Function(int) onEditTask;
  final Function(int) onDeleteTask;
  final Function(int, int) onReorder;

  const _TasksList({
    required this.tasks,
    required this.onAddTask,
    required this.onEditTask,
    required this.onDeleteTask,
    required this.onReorder,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ReorderableListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tasks.length,
      onReorder: onReorder,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return _TaskListItem(
          key: ValueKey(task.id),
          task: task,
          index: index,
          onEdit: () => onEditTask(index),
          onDelete: () => onDeleteTask(index),
        );
      },
    );
  }
}

class _TaskListItem extends StatelessWidget {
  final RoutineTask task;
  final int index;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _TaskListItem({
    super.key,
    required this.task,
    required this.index,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = context.watch<AppSettings>();

    return Card(
      child: ListTile(
        leading: ReorderableDragStartListener(
          index: index,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: theme.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.primaryColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
        title: Text(
          task.getTitle(settings.languageCode),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (task.getDescription(settings.languageCode).isNotEmpty)
              Text(
                task.getDescription(settings.languageCode),
                style: theme.textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            const SizedBox(height: 4),
            _TaskTimeInfo(task: task),
          ],
        ),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  const Icon(Icons.edit, size: 18),
                  const SizedBox(width: 8),
                  Text(AppLocalizations.of(context)!.edit),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  const Icon(Icons.delete, size: 18, color: Colors.red),
                  const SizedBox(width: 8),
                  Text(AppLocalizations.of(context)!.delete, style: const TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
          onSelected: (value) {
            if (value == 'edit') onEdit();
            if (value == 'delete') onDelete();
          },
        ),
      ),
    );
  }
}

class _TaskTimeInfo extends StatelessWidget {
  final RoutineTask task;

  const _TaskTimeInfo({required this.task});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = context.watch<AppSettings>();

    if (task.timeType == TaskTimeType.fixed && task.fixedTime != null) {
      return Row(
        children: [
          Icon(Icons.access_time, size: 14, color: theme.hintColor),
          const SizedBox(width: 4),
          Text(
            _formatTime(task.fixedTime!),
            style: theme.textTheme.labelSmall?.copyWith(color: theme.hintColor),
          ),
        ],
      );
    } else if (task.timeType == TaskTimeType.relativeToPrayer && task.relativeToPrayer != null) {
      return Row(
        children: [
          Icon(Icons.mosque, size: 14, color: theme.primaryColor),
          const SizedBox(width: 4),
          Text(
            '${task.relativeMinutes} min ${task.isRelativeAfter ? AppLocalizations.of(context)!.after : AppLocalizations.of(context)!.before} ${_getPrayerName(task.relativeToPrayer!, settings)}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.primaryColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      );
    }
    return const SizedBox.shrink();
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    return '$displayHour:$minute $period';
  }

  String _getPrayerName(String prayerKey, AppSettings settings) {
    final index = AppConstants.prayerNamesEn.indexOf(prayerKey);
    if (index >= 0) {
      switch (settings.languageCode) {
        case 'ur': return AppConstants.prayerNamesUrdu[index];
        case 'roman': return AppConstants.prayerNamesRoman[index];
        default: return prayerKey;
      }
    }
    return prayerKey;
  }
}
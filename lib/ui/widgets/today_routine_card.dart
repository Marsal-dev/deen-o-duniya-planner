import 'package:flutter/material.dart';
import 'package:deen_o_duniya_planner/l10n/app_localizations.dart';
import '../../models/routine.dart';
import '../../models/app_settings.dart';
import '../../services/storage_service.dart';
import '../../services/notification_service.dart';
import '../../services/alarm_service.dart';
import '../../utils/constants.dart';

class TodayRoutineCard extends StatelessWidget {
  final DailyRoutine? routine;
  final Map<String, DateTime> prayerTimes;
  final AppSettings settings;

  const TodayRoutineCard({
    super.key,
    required this.routine,
    required this.prayerTimes,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    if (routine == null || routine!.tasks.isEmpty) {
      return Card(
        margin: const EdgeInsets.all(16),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(Icons.schedule_outlined, size: 48, color: theme.hintColor),
              const SizedBox(height: 12),
              Text(
                l10n.noRoutineToday,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.noRoutineTodayDesc,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton.icon(
                    onPressed: () => _showRoutineOptions(context),
                    icon: const Icon(Icons.add),
                    label: Text(l10n.newRoutine),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.routinePlanner),
                    icon: const Icon(Icons.edit_calendar),
                    label: Text(l10n.planTomorrow),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    final pendingTasks = routine!.tasks.where((t) => t.status == TaskStatus.pending).toList()
      ..sort((a, b) {
        final timeA = _getTaskTime(a);
        final timeB = _getTaskTime(b);
        if (timeA == null && timeB == null) return 0;
        if (timeA == null) return 1;
        if (timeB == null) return -1;
        return timeA.compareTo(timeB);
      });

    return Card(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.checklist_rtl, color: theme.primaryColor, size: 24),
                const SizedBox(width: 8),
                Text(
                  l10n.todaysRoutine,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                _RoutineProgressIndicator(routine: routine!),
              ],
            ),
          ),
          if (pendingTasks.isNotEmpty) ...[
            const Divider(height: 1),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: pendingTasks.length,
              separatorBuilder: (_, __) => const Divider(height: 1, indent: 56, endIndent: 16),
              itemBuilder: (context, index) {
                final task = pendingTasks[index];
                return _TaskListItem(
                  task: task,
                  prayerTimes: prayerTimes,
                  settings: settings,
                  onStatusChanged: (status) => _updateTaskStatus(context, routine!, task, status),
                );
              },
            ),
          ] else ...[
            Padding(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.check_circle_outline, size: 48, color: Colors.green),
                    const SizedBox(height: 8),
                    Text(
                      l10n.allTasksCompleted,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.greatJob,
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  DateTime? _getTaskTime(RoutineTask task) {
    return task.calculateTimeForDate(DateTime.now(), prayerTimes);
  }

  void _showRoutineOptions(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _RoutineOptionsSheet(
        onNewRoutine: () {
          Navigator.pop(context);
          Navigator.pushNamed(context, AppRoutes.routinePlanner);
        },
        onContinueYesterday: () {
          Navigator.pop(context);
          _createRoutineFromYesterday(context);
        },
        onWeekdayTemplate: () {
          Navigator.pop(context);
          _selectWeekdayTemplate(context);
        },
      ),
    );
  }

  void _createRoutineFromYesterday(BuildContext context) async {
    final storage = StorageService.instance;
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final yesterdayRoutine = await storage.getDailyRoutine(yesterday);

    if (yesterdayRoutine != null && yesterdayRoutine.tasks.isNotEmpty) {
      final newRoutine = DailyRoutine(
        date: DateTime.now(),
        tasks: yesterdayRoutine.tasks.map((t) => t.copyWith(
          status: TaskStatus.pending,
          updatedAt: DateTime.now(),
        )).toList(),
        routineType: RoutineType.continueYesterday,
      );
      await storage.saveDailyRoutine(newRoutine);
      // Reschedule notifications
      await NotificationService.instance.rescheduleAll(
        routines: [newRoutine],
        prayerTimes: prayerTimes,
        settings: settings,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.routineCreatedFromYesterday)),
        );
      }
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.noYesterdayRoutine)),
        );
      }
    }
  }

  void _selectWeekdayTemplate(BuildContext context) async {
    final storage = StorageService.instance;
    final templates = await storage.getAllWeeklyTemplates();

    if (templates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.noTemplatesYet)),
      );
      return;
    }

    final weekday = DateTime.now().weekday; // 1=Monday, 7=Sunday
    final matchingTemplates = templates.where((t) => t.weekdayTasks.containsKey(weekday)).toList();

    if (matchingTemplates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.noTemplateForToday)),
      );
      return;
    }

    if (context.mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(AppLocalizations.of(context)!.selectTemplate),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: matchingTemplates.length,
              itemBuilder: (context, index) {
                final template = matchingTemplates[index];
                return ListTile(
                  title: Text(template.getName(settings.languageCode)),
                  onTap: () {
                    Navigator.pop(context);
                    _createRoutineFromTemplate(context, template, weekday);
                  },
                );
              },
            ),
          ),
        ),
      );
    }
  }

  void _createRoutineFromTemplate(
    BuildContext context,
    WeeklyTemplate template,
    int weekday,
  ) async {
    final storage = StorageService.instance;
    final tasks = template.weekdayTasks[weekday] ?? [];

    final newRoutine = DailyRoutine(
      date: DateTime.now(),
      tasks: tasks.map((t) => t.copyWith(
        status: TaskStatus.pending,
        updatedAt: DateTime.now(),
      )).toList(),
      routineType: RoutineType.weekdayTemplate,
      templateId: template.id,
    );
    await storage.saveDailyRoutine(newRoutine);
    await NotificationService.instance.rescheduleAll(
      routines: [newRoutine],
      prayerTimes: prayerTimes,
      settings: settings,
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.routineCreatedFromTemplate)),
      );
    }
  }

  void _updateTaskStatus(
    BuildContext context,
    DailyRoutine routine,
    RoutineTask task,
    TaskStatus status,
  ) async {
    final storage = StorageService.instance;
    final updatedTasks = routine.tasks.map((t) {
      if (t.id == task.id) {
        return t.copyWith(status: status, updatedAt: DateTime.now());
      }
      return t;
    }).toList();

    final completed = updatedTasks.where((t) => t.status == TaskStatus.done).length;
    final skipped = updatedTasks.where((t) => t.status == TaskStatus.skipped).length;
    final isCompleted = completed + skipped == updatedTasks.length && updatedTasks.isNotEmpty;

    final updatedRoutine = routine.copyWith(
      tasks: updatedTasks,
      completedCount: completed,
      skippedCount: skipped,
      isCompleted: isCompleted,
      updatedAt: DateTime.now(),
    );

    await storage.saveDailyRoutine(updatedRoutine);

    // Cancel notification for this task
    await NotificationService.instance.cancelNotification('task_${task.id}');
    await AlarmService.instance.cancelAlarm(task.id);

    // If snoozed, reschedule
    if (status == TaskStatus.later) {
      final taskTime = task.calculateTimeForDate(routine.date, prayerTimes);
      if (taskTime != null) {
        final snoozeTime = taskTime.add(Duration(minutes: task.notification.snoozeMinutes));
        if (snoozeTime.isAfter(DateTime.now())) {
          await NotificationService.instance.scheduleTaskNotification(
            id: 'task_${task.id}_snooze',
            scheduledTime: snoozeTime,
            task: task.copyWith(status: TaskStatus.pending),
            settings: settings,
          );
        }
      }
    }
  }
}

class _RoutineProgressIndicator extends StatelessWidget {
  final DailyRoutine routine;

  const _RoutineProgressIndicator({required this.routine});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = routine.tasks.length;
    final completed = routine.tasks.where((t) => t.status == TaskStatus.done).length;
    final progress = total > 0 ? completed / total : 0.0;

    return Row(
      children: [
        SizedBox(
          width: 40,
          height: 40,
          child: Stack(
            children: [
              CircularProgressIndicator(
                value: progress,
                strokeWidth: 4,
                backgroundColor: theme.colorScheme.surfaceVariant,
                valueColor: AlwaysStoppedAnimation<Color>(theme.primaryColor),
              ),
              Center(
                child: Text(
                  '${(progress * 100).round()}%',
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '$completed/$total',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.primaryColor,
          ),
        ),
      ],
    );
  }
}

class _TaskListItem extends StatelessWidget {
  final RoutineTask task;
  final Map<String, DateTime> prayerTimes;
  final AppSettings settings;
  final Function(TaskStatus) onStatusChanged;

  const _TaskListItem({
    required this.task,
    required this.prayerTimes,
    required this.settings,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final taskTime = task.calculateTimeForDate(DateTime.now(), prayerTimes);
    final isOverdue = taskTime != null && taskTime.isBefore(DateTime.now()) && task.status == TaskStatus.pending;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // Status indicator
          GestureDetector(
            onTap: () => _showStatusMenu(context),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: _getStatusColor(context).withValues(alpha: 0.5),
                  width: 2,
                ),
                color: task.status == TaskStatus.done
                    ? Colors.green
                    : Colors.transparent,
              ),
              child: task.status == TaskStatus.done
                  ? const Icon(Icons.check, color: Colors.white, size: 20)
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          // Task info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.getTitle(settings.languageCode),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                    decoration: task.status == TaskStatus.done
                        ? TextDecoration.lineThrough
                        : null,
                    color: task.status == TaskStatus.done
                        ? theme.hintColor
                        : theme.colorScheme.onSurface,
                  ),
                ),
                if (task.getDescription(settings.languageCode).isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    task.getDescription(settings.languageCode),
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (taskTime != null) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        task.isPrayer ? Icons.mosque : Icons.access_time,
                        size: 14,
                        color: isOverdue ? Colors.red : theme.hintColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatTime(taskTime),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: isOverdue ? Colors.red : theme.hintColor,
                          fontWeight: isOverdue ? FontWeight.w600 : FontWeight.normal,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      if (task.timeType == TaskTimeType.relativeToPrayer) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: theme.primaryColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${task.relativeMinutes} min ${task.isRelativeAfter ? l10n.after : l10n.before} ${_getPrayerName(task.relativeToPrayer!)}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.primaryColor,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
          // Notification indicator
          if (task.notification.type != NotificationType.silent) ...[
            Icon(
              _getNotificationIcon(task.notification.type),
              color: theme.hintColor,
              size: 20,
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }

  void _showStatusMenu(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: Icon(Icons.check_circle, color: Colors.green),
            title: Text(l10n.markDone),
            onTap: () {
              Navigator.pop(context);
              onStatusChanged(TaskStatus.done);
            },
          ),
          ListTile(
            leading: Icon(Icons.skip_next, color: Colors.red),
            title: Text(l10n.skip),
            onTap: () {
              Navigator.pop(context);
              onStatusChanged(TaskStatus.skipped);
            },
          ),
          ListTile(
            leading: Icon(Icons.schedule, color: Colors.orange),
            title: Text(l10n.doLater),
            onTap: () {
              Navigator.pop(context);
              onStatusChanged(TaskStatus.later);
            },
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(BuildContext context) {
    switch (task.status) {
      case TaskStatus.done:
        return Colors.green;
      case TaskStatus.skipped:
        return Colors.red;
      case TaskStatus.later:
        return Colors.orange;
      default:
        return Theme.of(context).primaryColor;
    }
  }

  IconData _getNotificationIcon(NotificationType type) {
    switch (type) {
      case NotificationType.fullScreen:
        return Icons.alarm;
      case NotificationType.normal:
        return Icons.notifications;
      case NotificationType.vibrationOnly:
        return Icons.vibration;
      case NotificationType.silent:
        return Icons.notifications_off;
    }
  }

  String _formatTime(DateTime time) {
    final hour = time.hour;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);

    if (settings.languageCode == 'ur') {
      return '${displayHour}:$minute ${period == 'AM' ? 'ص' : 'م'}';
    }
    return '$displayHour:$minute $period';
  }

  String _getPrayerName(String prayerKey) {
    final index = AppConstants.prayerNamesEn.indexOf(prayerKey);
    if (index >= 0) {
      switch (settings.languageCode) {
        case 'ur':
          return AppConstants.prayerNamesUrdu[index];
        case 'roman':
          return AppConstants.prayerNamesRoman[index];
        default:
          return prayerKey;
      }
    }
    return prayerKey;
  }
}

class _RoutineOptionsSheet extends StatelessWidget {
  final VoidCallback onNewRoutine;
  final VoidCallback onContinueYesterday;
  final VoidCallback onWeekdayTemplate;

  const _RoutineOptionsSheet({
    required this.onNewRoutine,
    required this.onContinueYesterday,
    required this.onWeekdayTemplate,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.howToStartRoutine,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).primaryColor.withValues(alpha: 0.1),
              child: Icon(Icons.add_circle, color: Theme.of(context).primaryColor),
            ),
            title: Text(l10n.newRoutine),
            subtitle: Text(l10n.newRoutineDesc),
            onTap: onNewRoutine,
          ),
          ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.blue.withValues(alpha: 0.1),
              child: const Icon(Icons.replay, color: Colors.blue),
            ),
            title: Text(l10n.continueYesterday),
            subtitle: Text(l10n.continueYesterdayDesc),
            onTap: onContinueYesterday,
          ),
          ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.purple.withValues(alpha: 0.1),
              child: const Icon(Icons.calendar_view_week, color: Colors.purple),
            ),
            title: Text(l10n.weekdayTemplate),
            subtitle: Text(l10n.weekdayTemplateDesc),
            onTap: onWeekdayTemplate,
          ),
        ],
      ),
    );
  }
}
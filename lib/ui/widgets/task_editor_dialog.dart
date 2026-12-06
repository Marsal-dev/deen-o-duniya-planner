import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:deen_o_duniya_planner/l10n/app_localizations.dart';
import '../../models/routine.dart';
import '../../models/app_settings.dart';
import '../../utils/constants.dart';

class TaskEditorDialog extends StatefulWidget {
  final RoutineTask? initialTask;
  final Function(RoutineTask) onSave;

  const TaskEditorDialog({
    super.key,
    this.initialTask,
    required this.onSave,
  });

  @override
  State<TaskEditorDialog> createState() => _TaskEditorDialogState();
}

class _TaskEditorDialogState extends State<TaskEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _titleUrduController;
  late TextEditingController _titleRomanController;
  late TextEditingController _descriptionController;
  late TextEditingController _descriptionUrduController;
  late TextEditingController _descriptionRomanController;

  TaskTimeType _timeType = TaskTimeType.fixed;
  TimeOfDay? _fixedTime;
  String? _relativeToPrayer;
  int _relativeMinutes = 0;
  bool _isRelativeAfter = true;

  NotificationSettings _notification = NotificationSettings();

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTask?.title ?? '');
    _titleUrduController = TextEditingController(text: widget.initialTask?.titleUrdu ?? '');
    _titleRomanController = TextEditingController(text: widget.initialTask?.titleRoman ?? '');
    _descriptionController = TextEditingController(text: widget.initialTask?.description ?? '');
    _descriptionUrduController = TextEditingController(text: widget.initialTask?.descriptionUrdu ?? '');
    _descriptionRomanController = TextEditingController(text: widget.initialTask?.descriptionRoman ?? '');

    if (widget.initialTask != null) {
      _timeType = widget.initialTask!.timeType;
      _fixedTime = widget.initialTask!.fixedTime;
      _relativeToPrayer = widget.initialTask!.relativeToPrayer;
      _relativeMinutes = widget.initialTask!.relativeMinutes;
      _isRelativeAfter = widget.initialTask!.isRelativeAfter;
      _notification = widget.initialTask!.notification;
    } else {
      _fixedTime = TimeOfDay.now();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _titleUrduController.dispose();
    _titleRomanController.dispose();
    _descriptionController.dispose();
    _descriptionUrduController.dispose();
    _descriptionRomanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final settings = context.watch<AppSettings>();
    final isEditing = widget.initialTask != null;

    return AlertDialog(
      title: Text(isEditing ? l10n.editTask : l10n.addTask),
      content: SizedBox(
        width: double.maxFinite,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title fields
                _buildTitleFields(l10n, settings),
                const SizedBox(height: 16),
                // Description fields
                _buildDescriptionFields(l10n, settings),
                const SizedBox(height: 16),
                // Time type selector
                _buildTimeTypeSelector(l10n, theme),
                const SizedBox(height: 16),
                // Time configuration
                _buildTimeConfig(l10n, theme, settings),
                const SizedBox(height: 16),
                // Notification settings
                _buildNotificationSettings(l10n, theme),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(isEditing ? l10n.save : l10n.add),
        ),
      ],
    );
  }

  Widget _buildTitleFields(AppLocalizations l10n, AppSettings settings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.taskTitle, style: Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        )),
        const SizedBox(height: 8),
        TextFormField(
          controller: _titleController,
          decoration: InputDecoration(
            labelText: l10n.english,
            hintText: l10n.enterTaskTitle,
          ),
          validator: (value) => value?.isEmpty ?? true ? l10n.required : null,
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _titleUrduController,
          decoration: InputDecoration(
            labelText: l10n.urdu,
            hintText: l10n.enterTaskTitleUrdu,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _titleRomanController,
          decoration: InputDecoration(
            labelText: l10n.romanUrdu,
            hintText: l10n.enterTaskTitleRoman,
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionFields(AppLocalizations l10n, AppSettings settings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.description, style: Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        )),
        const SizedBox(height: 8),
        TextFormField(
          controller: _descriptionController,
          decoration: InputDecoration(
            labelText: l10n.english,
            hintText: l10n.enterDescription,
          ),
          maxLines: 2,
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _descriptionUrduController,
          decoration: InputDecoration(
            labelText: l10n.urdu,
            hintText: l10n.enterDescriptionUrdu,
          ),
          maxLines: 2,
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _descriptionRomanController,
          decoration: InputDecoration(
            labelText: l10n.romanUrdu,
            hintText: l10n.enterDescriptionRoman,
          ),
          maxLines: 2,
        ),
      ],
    );
  }

  Widget _buildTimeTypeSelector(AppLocalizations l10n, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.timeType, style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        )),
        const SizedBox(height: 8),
        SegmentedButton<TaskTimeType>(
          segments: [
            ButtonSegment(
              value: TaskTimeType.fixed,
              label: Text(l10n.fixedTime),
              icon: const Icon(Icons.access_time),
            ),
            ButtonSegment(
              value: TaskTimeType.relativeToPrayer,
              label: Text(l10n.relativeToPrayer),
              icon: const Icon(Icons.mosque),
            ),
          ],
          selected: {_timeType},
          onSelectionChanged: (set) {
            setState(() => _timeType = set.first);
          },
        ),
      ],
    );
  }

  Widget _buildTimeConfig(AppLocalizations l10n, ThemeData theme, AppSettings settings) {
    if (_timeType == TaskTimeType.fixed) {
      return ListTile(
        leading: Icon(Icons.access_time, color: theme.primaryColor),
        title: Text(l10n.fixedTime),
        subtitle: Text(_fixedTime != null ? _formatTime(_fixedTime!) : l10n.selectTime),
        onTap: _pickFixedTime,
        trailing: _fixedTime != null
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () => setState(() => _fixedTime = null),
              )
            : null,
      );
    } else {
      return Column(
        children: [
          ListTile(
            leading: Icon(Icons.mosque, color: theme.primaryColor),
            title: Text(l10n.relativeToPrayer),
            subtitle: Text(_relativeToPrayer != null
                ? _getPrayerName(_relativeToPrayer!, settings)
                : l10n.selectPrayer),
            onTap: _selectPrayer,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<bool>(
                  value: _isRelativeAfter,
                  decoration: InputDecoration(labelText: l10n.relativePosition),
                  items: [
                    DropdownMenuItem(value: true, child: Text(l10n.after)),
                    DropdownMenuItem(value: false, child: Text(l10n.before)),
                  ],
                  onChanged: (value) => setState(() => _isRelativeAfter = value!),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: TextFormField(
                  initialValue: _relativeMinutes.toString(),
                  decoration: InputDecoration(
                    labelText: l10n.minutes,
                    suffixText: l10n.min,
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (value) => _relativeMinutes = int.tryParse(value) ?? 0,
                ),
              ),
            ],
          ),
        ],
      );
    }
  }

  Widget _buildNotificationSettings(AppLocalizations l10n, ThemeData theme) {
    return ExpansionTile(
      title: Text(l10n.notificationSettings, style: theme.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w600,
      )),
      initiallyExpanded: false,
      children: [
        // Notification type
        DropdownButtonFormField<NotificationType>(
          value: _notification.type,
          decoration: InputDecoration(labelText: l10n.notificationType),
          items: AppConstants.notificationTypes.map((type) {
            return DropdownMenuItem(value: type, child: Text(type.label));
          }).toList(),
          onChanged: (value) => setState(() => _notification = _notification.copyWith(type: value!)),
        ),
        const SizedBox(height: 12),
        // Use Azan
        SwitchListTile(
          title: Text(l10n.useAzan),
          subtitle: Text(l10n.useAzanDesc),
          value: _notification.useAzan,
          onChanged: (value) => setState(() => _notification = _notification.copyWith(useAzan: value)),
        ),
        // Ringtone (if not using azan)
        if (!_notification.useAzan && _notification.type != NotificationType.silent) ...[
          ListTile(
            leading: Icon(Icons.music_note, color: theme.primaryColor),
            title: Text(l10n.customRingtone),
            subtitle: Text(_notification.ringtonePath ?? l10n.selectRingtone),
            onTap: _pickRingtone,
          ),
        ],
        const SizedBox(height: 12),
        // Ring duration
        TextFormField(
          initialValue: _notification.ringDurationSeconds.toString(),
          decoration: InputDecoration(
            labelText: l10n.ringDuration,
            suffixText: l10n.seconds,
          ),
          keyboardType: TextInputType.number,
          onChanged: (value) {
            final val = int.tryParse(value);
            if (val != null) {
              setState(() => _notification = _notification.copyWith(ringDurationSeconds: val));
            }
          },
        ),
        const SizedBox(height: 12),
        // Snooze
        SwitchListTile(
          title: Text(l10n.enableSnooze),
          value: _notification.hasSnooze,
          onChanged: (value) => setState(() => _notification = _notification.copyWith(hasSnooze: value)),
        ),
        if (_notification.hasSnooze) ...[
          TextFormField(
            initialValue: _notification.snoozeMinutes.toString(),
            decoration: InputDecoration(
              labelText: l10n.snoozeDuration,
              suffixText: l10n.minutes,
            ),
            keyboardType: TextInputType.number,
            onChanged: (value) {
              final val = int.tryParse(value);
              if (val != null) {
                setState(() => _notification = _notification.copyWith(snoozeMinutes: val));
              }
            },
          ),
        ],
        const SizedBox(height: 12),
        // Pre-reminder
        SwitchListTile(
          title: Text(l10n.preReminder),
          subtitle: Text(l10n.preReminderDesc),
          value: _notification.hasPreReminder,
          onChanged: (value) => setState(() => _notification = _notification.copyWith(hasPreReminder: value)),
        ),
        if (_notification.hasPreReminder) ...[
          TextFormField(
            initialValue: _notification.preReminderMinutes.toString(),
            decoration: InputDecoration(
              labelText: l10n.preReminderMinutes,
              suffixText: l10n.minutes,
            ),
            keyboardType: TextInputType.number,
            onChanged: (value) {
              final val = int.tryParse(value);
              if (val != null) {
                setState(() => _notification = _notification.copyWith(preReminderMinutes: val));
              }
            },
          ),
        ],
        const SizedBox(height: 12),
        // Dismiss challenge
        _buildDismissChallenge(l10n, theme),
      ],
    );
  }

  Widget _buildDismissChallenge(AppLocalizations l10n, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.dismissChallenge, style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
        )),
        const SizedBox(height: 8),
        DropdownButtonFormField<ChallengeType>(
          value: _notification.dismissChallenge?.type ?? ChallengeType.none,
          decoration: InputDecoration(labelText: l10n.challengeType),
          items: ChallengeType.values.map((type) {
            return DropdownMenuItem(value: type, child: Text(type.label));
          }).toList(),
          onChanged: (value) {
            if (value == ChallengeType.none) {
              setState(() => _notification = _notification.copyWith(dismissChallenge: null));
            } else {
              setState(() => _notification = _notification.copyWith(
                dismissChallenge: DismissChallenge(type: value!),
              ));
            }
          },
        ),
        if (_notification.dismissChallenge?.type == ChallengeType.question) ...[
          const SizedBox(height: 8),
          TextFormField(
            initialValue: _notification.dismissChallenge?.question,
            decoration: InputDecoration(labelText: l10n.question),
            onChanged: (value) {
              if (_notification.dismissChallenge != null) {
                setState(() => _notification = _notification.copyWith(
                  dismissChallenge: _notification.dismissChallenge!.copyWith(question: value),
                ));
              }
            },
          ),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: _notification.dismissChallenge?.answer,
            decoration: InputDecoration(labelText: l10n.answer),
            onChanged: (value) {
              if (_notification.dismissChallenge != null) {
                setState(() => _notification = _notification.copyWith(
                  dismissChallenge: _notification.dismissChallenge!.copyWith(answer: value),
                ));
              }
            },
          ),
        ],
        if (_notification.dismissChallenge?.type == ChallengeType.longPress) ...[
          const SizedBox(height: 8),
          TextFormField(
            initialValue: (_notification.dismissChallenge?.longPressDurationMs ?? 3000).toString(),
            decoration: InputDecoration(
              labelText: l10n.longPressDuration,
              suffixText: l10n.milliseconds,
            ),
            keyboardType: TextInputType.number,
            onChanged: (value) {
              final val = int.tryParse(value);
              if (val != null && _notification.dismissChallenge != null) {
                setState(() => _notification = _notification.copyWith(
                  dismissChallenge: _notification.dismissChallenge!.copyWith(longPressDurationMs: val),
                ));
              }
            },
          ),
        ],
      ],
    );
  }

  void _pickFixedTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _fixedTime ?? TimeOfDay.now(),
    );
    if (time != null) {
      setState(() => _fixedTime = time);
    }
  }

  void _selectPrayer() {
    final l10n = AppLocalizations.of(context)!;
    final settings = context.read<AppSettings>();

    showModalBottomSheet(
      context: context,
      builder: (context) => ListView(
        shrinkWrap: true,
        children: [
          ListTile(
            title: Text(l10n.selectPrayer, style: Theme.of(context).textTheme.titleMedium),
          ),
          ...AppConstants.prayerNamesEn.asMap().entries.map((entry) {
            final index = entry.key;
            final prayerKey = entry.value;
            final prayerName = _getPrayerName(prayerKey, settings);
            return ListTile(
              title: Text(prayerName),
              onTap: () {
                setState(() => _relativeToPrayer = prayerKey);
                Navigator.pop(context);
              },
            );
          }),
        ],
      ),
    );
  }

  void _pickRingtone() {
    // TODO: Implement ringtone picker
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context)!.ringtonePickerComingSoon)),
    );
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

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    if (_timeType == TaskTimeType.fixed && _fixedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.selectFixedTime)),
      );
      return;
    }

    if (_timeType == TaskTimeType.relativeToPrayer && _relativeToPrayer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.selectPrayer)),
      );
      return;
    }

    final task = RoutineTask(
      id: widget.initialTask?.id,
      title: _titleController.text,
      titleUrdu: _titleUrduController.text,
      titleRoman: _titleRomanController.text,
      description: _descriptionController.text,
      descriptionUrdu: _descriptionUrduController.text,
      descriptionRoman: _descriptionRomanController.text,
      timeType: _timeType,
      fixedTime: _fixedTime,
      relativeToPrayer: _relativeToPrayer,
      relativeMinutes: _relativeMinutes,
      isRelativeAfter: _isRelativeAfter,
      notification: _notification,
      order: widget.initialTask?.order ?? 0,
    );

    widget.onSave(task);
    Navigator.pop(context);
  }
}
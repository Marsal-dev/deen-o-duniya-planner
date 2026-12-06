import 'package:flutter/material.dart';
import 'package:deen_o_duniya_planner/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../models/app_settings.dart';
import '../../services/storage_service.dart';
import '../../services/notification_service.dart';
import '../../services/alarm_service.dart';
import '../../utils/constants.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _checkingPermissions = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = context.watch<AppSettings>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Appearance Section
          _SectionHeader(title: l10n.appearance),
          _SettingsCard(children: [
            _SettingTile(
              title: l10n.theme,
              subtitle: l10n.themeDesc,
              leading: Icon(Icons.palette_outlined, color: theme.primaryColor),
              trailing: DropdownButton<ThemeMode>(
                value: settings.themeMode,
                underline: const SizedBox(),
                items: ThemeMode.values.map((mode) {
                  String label;
                  switch (mode) {
                    case ThemeMode.light:
                      label = l10n.light;
                      break;
                    case ThemeMode.dark:
                      label = l10n.dark;
                      break;
                    case ThemeMode.system:
                      label = l10n.system;
                      break;
                  }
                  return DropdownMenuItem(value: mode, child: Text(label));
                }).toList(),
                onChanged: (value) => settings.setThemeMode(value!),
              ),
            ),
            _SettingTile(
              title: l10n.language,
              subtitle: l10n.languageDesc,
              leading: Icon(Icons.language_outlined, color: theme.primaryColor),
              trailing: DropdownButton<String>(
                value: settings.languageCode,
                underline: const SizedBox(),
                items: [
                  DropdownMenuItem(value: 'en', child: Text(l10n.english)),
                  DropdownMenuItem(value: 'ur', child: Text(l10n.urdu)),
                  DropdownMenuItem(value: 'roman', child: Text(l10n.romanUrdu)),
                ],
                onChanged: (value) {
                  if (value != null) {
                    Locale locale;
                    switch (value) {
                      case 'ur': locale = const Locale('ur', 'PK'); break;
                      case 'roman': locale = const Locale('ur', 'IN'); break;
                      default: locale = const Locale('en', 'US');
                    }
                    settings.setLocale(locale);
                  }
                },
              ),
            ),
            _SettingTile(
              title: l10n.fontSize,
              subtitle: l10n.fontSizeDesc,
              leading: Icon(Icons.text_fields_outlined, color: theme.primaryColor),
              trailing: DropdownButton<double>(
                value: settings.fontScale,
                underline: const SizedBox(),
                items: AppConstants.fontScales.map((scale) {
                  return DropdownMenuItem(
                    value: scale,
                    child: Text('${(scale * 100).round()}%'),
                  );
                }).toList(),
                onChanged: (value) => settings.setFontScale(value!),
              ),
            ),
          ]),

          const SizedBox(height: 24),

          // Prayer Settings Section
          _SectionHeader(title: l10n.prayerSettings),
          _SettingsCard(children: [
            _SettingTile(
              title: l10n.calculationMethod,
              subtitle: l10n.calculationMethodDesc,
              leading: Icon(Icons.calculate_outlined, color: theme.primaryColor),
              trailing: DropdownButton<String>(
                value: settings.calculationMethod,
                underline: const SizedBox(),
                items: AppConstants.calculationMethods.entries.map((entry) {
                  return DropdownMenuItem(value: entry.key, child: Text(entry.value));
                }).toList(),
                onChanged: (value) => settings.setCalculationMethod(value!),
              ),
            ),
            _SettingTile(
              title: l10n.asrMethod,
              subtitle: l10n.asrMethodDesc,
              leading: Icon(Icons.straighten_outlined, color: theme.primaryColor),
              trailing: DropdownButton<String>(
                value: settings.asrMethod,
                underline: const SizedBox(),
                items: AppConstants.asrMethods.entries.map((entry) {
                  return DropdownMenuItem(value: entry.key, child: Text(entry.value));
                }).toList(),
                onChanged: (value) => settings.setAsrMethod(value!),
              ),
            ),
            _SettingTile(
              title: l10n.prayerAdjustments,
              subtitle: l10n.prayerAdjustmentsDesc,
              leading: Icon(Icons.tune_outlined, color: theme.primaryColor),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showPrayerAdjustmentsDialog(),
            ),
            _SettingTile(
              title: l10n.location,
              subtitle: '${settings.latitude.toStringAsFixed(4)}, ${settings.longitude.toStringAsFixed(4)}',
              leading: Icon(Icons.location_on_outlined, color: theme.primaryColor),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showLocationDialog(),
            ),
            _SettingTile(
              title: l10n.hijriAdjustment,
              subtitle: '${settings.hijriAdjustment > 0 ? '+' : ''}${settings.hijriAdjustment} ${l10n.days}',
              leading: Icon(Icons.calendar_month_outlined, color: theme.primaryColor),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showHijriAdjustmentDialog(),
            ),
          ]),

          const SizedBox(height: 24),

          // Notifications Section
          _SectionHeader(title: l10n.notifications),
          _SettingsCard(children: [
            _SettingTile(
              title: l10n.enableNotifications,
              subtitle: l10n.enableNotificationsDesc,
              leading: Icon(Icons.notifications_outlined, color: theme.primaryColor),
              trailing: Switch(
                value: settings.notificationsEnabled,
                onChanged: (value) => settings.setNotificationsEnabled(value),
              ),
            ),
            _SettingTile(
              title: l10n.morningPlanningTime,
              subtitle: _formatTimeOfDay(settings.morningPlanningTime),
              leading: Icon(Icons.wb_sunny_outlined, color: theme.primaryColor),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _pickMorningPlanningTime(),
            ),
            _SettingTile(
              title: l10n.permissions,
              subtitle: l10n.permissionsDesc,
              leading: Icon(Icons.security_outlined, color: theme.primaryColor),
              trailing: _checkingPermissions
                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.chevron_right),
              onTap: _checkPermissions,
            ),
          ]),

          const SizedBox(height: 24),

          // Women's Features Section
          _SectionHeader(title: l10n.womensFeatures),
          _SettingsCard(children: [
            _SettingTile(
              title: l10n.womensPauseMode,
              subtitle: settings.womensPauseMode
                  ? (settings.isInPausePeriod()
                      ? l10n.pauseActive
                      : '${l10n.pauseScheduled} ${settings.pauseDurationDays} ${l10n.days}')
                  : l10n.pauseInactive,
              leading: Icon(Icons.woman_outlined, color: theme.primaryColor),
              trailing: Switch(
                value: settings.womensPauseMode,
                onChanged: (value) => _showWomensPauseDialog(value),
              ),
            ),
            _SettingTile(
              title: l10n.silentPhoneDuringPrayer,
              subtitle: l10n.silentPhoneDuringPrayerDesc,
              leading: Icon(Icons.volume_off_outlined, color: theme.primaryColor),
              trailing: Switch(
                value: settings.silentPhoneDuringPrayer,
                onChanged: (value) => settings.setSilentPhoneDuringPrayer(value),
              ),
            ),
          ]),

          const SizedBox(height: 24),

          // Data Section
          _SectionHeader(title: l10n.dataManagement),
          _SettingsCard(children: [
            _SettingTile(
              title: l10n.backupData,
              subtitle: l10n.backupDataDesc,
              leading: Icon(Icons.backup_outlined, color: theme.primaryColor),
              trailing: const Icon(Icons.chevron_right),
              onTap: _backupData,
            ),
            _SettingTile(
              title: l10n.restoreData,
              subtitle: l10n.restoreDataDesc,
              leading: Icon(Icons.restore_outlined, color: theme.primaryColor),
              trailing: const Icon(Icons.chevron_right),
              onTap: _restoreData,
            ),
            _SettingTile(
              title: l10n.clearAllData,
              subtitle: l10n.clearAllDataDesc,
              leading: Icon(Icons.delete_forever_outlined, color: Colors.red),
              trailing: const Icon(Icons.chevron_right),
              onTap: _clearAllData,
            ),
          ]),

          const SizedBox(height: 24),

          // About Section
          _SectionHeader(title: l10n.about),
          _SettingsCard(children: [
            _SettingTile(
              title: l10n.version,
              subtitle: '1.0.0',
              leading: Icon(Icons.info_outline, color: theme.primaryColor),
            ),
            _SettingTile(
              title: l10n.religiousFramework,
              subtitle: l10n.religiousFrameworkDesc,
              leading: Icon(Icons.mosque_outlined, color: theme.primaryColor),
            ),
            _SettingTile(
              title: l10n.references,
              subtitle: l10n.referencesDesc,
              leading: Icon(Icons.menu_book_outlined, color: theme.primaryColor),
            ),
            _SettingTile(
              title: l10n.disclaimer,
              subtitle: l10n.disclaimerDesc,
              leading: Icon(Icons.warning_amber_outlined, color: Colors.orange),
            ),
          ]),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _showPrayerAdjustmentsDialog() {
    final l10n = AppLocalizations.of(context)!;
    final settings = context.read<AppSettings>();
    final adjustments = Map<String, int>.from(settings.prayerAdjustments);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.prayerAdjustments),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: AppConstants.prayerNamesEn.map((prayer) {
                final index = AppConstants.prayerNamesEn.indexOf(prayer);
                String displayName;
                switch (settings.languageCode) {
                  case 'ur': displayName = AppConstants.prayerNamesUrdu[index]; break;
                  case 'roman': displayName = AppConstants.prayerNamesRoman[index]; break;
                  default: displayName = prayer;
                }
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Expanded(child: Text(displayName)),
                      IconButton(
                        onPressed: () {
                          setState(() => adjustments[prayer] = (adjustments[prayer] ?? 0) - 1);
                        },
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text('${adjustments[prayer] ?? 0} ${l10n.min}',
                        style: Theme.of(context).textTheme.titleMedium),
                      IconButton(
                        onPressed: () {
                          setState(() => adjustments[prayer] = (adjustments[prayer] ?? 0) + 1);
                        },
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              for (final entry in adjustments.entries) {
                settings.setPrayerAdjustment(entry.key, entry.value);
              }
              Navigator.pop(context);
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  void _showLocationDialog() {
    final l10n = AppLocalizations.of(context)!;
    final settings = context.read<AppSettings>();
    double lat = settings.latitude;
    double lon = settings.longitude;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.setLocation),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              initialValue: lat.toString(),
              decoration: InputDecoration(labelText: l10n.latitude),
              keyboardType: TextInputType.number,
              onChanged: (value) => lat = double.tryParse(value) ?? lat,
            ),
            TextFormField(
              initialValue: lon.toString(),
              decoration: InputDecoration(labelText: l10n.longitude),
              keyboardType: TextInputType.number,
              onChanged: (value) => lon = double.tryParse(value) ?? lon,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              settings.setLocation(lat, lon);
              Navigator.pop(context);
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  void _showHijriAdjustmentDialog() {
    final l10n = AppLocalizations.of(context)!;
    final settings = context.read<AppSettings>();
    int adjustment = settings.hijriAdjustment;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.hijriAdjustment),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.hijriAdjustmentDesc),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: () => setState(() => adjustment--),
                  icon: const Icon(Icons.remove_circle_outline, size: 32),
                ),
                Text('$adjustment ${l10n.days}', style: Theme.of(context).textTheme.headlineMedium),
                IconButton(
                  onPressed: () => setState(() => adjustment++),
                  icon: const Icon(Icons.add_circle_outline, size: 32),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              settings.setHijriAdjustment(adjustment);
              Navigator.pop(context);
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  void _pickMorningPlanningTime() async {
    final l10n = AppLocalizations.of(context)!;
    final settings = context.read<AppSettings>();

    final time = await showTimePicker(
      context: context,
      initialTime: settings.morningPlanningTime,
    );
    if (time != null) {
      settings.setMorningPlanningTime(time);
    }
  }

  Future<void> _checkPermissions() async {
    setState(() => _checkingPermissions = true);

    final permissions = [
      Permission.notification,
      Permission.scheduleExactAlarm,
      Permission.accessNotificationPolicy,
      Permission.ignoreBatteryOptimizations,
    ];

    for (final permission in permissions) {
      if (await permission.isDenied) {
        await permission.request();
      }
    }

    setState(() => _checkingPermissions = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.permissionsChecked)),
      );
    }
  }

  void _showWomensPauseDialog(bool enable) {
    final l10n = AppLocalizations.of(context)!;
    final settings = context.read<AppSettings>();
    DateTime? startDate = settings.pauseStartDate ?? DateTime.now();
    int duration = settings.pauseDurationDays;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(enable ? l10n.enablePauseMode : l10n.disablePauseMode),
        content: enable
            ? Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    title: Text(l10n.startDate),
                    subtitle: Text(_formatDate(startDate ?? DateTime.now())),
                    onTap: () async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: startDate ?? DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (date != null) {
                        setState(() => startDate = date);
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  ListTile(
                    title: Text(l10n.durationDays),
                    subtitle: Text('$duration ${l10n.days}'),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: Text(l10n.durationDays),
                          content: TextField(
                            controller: TextEditingController(text: duration.toString()),
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(labelText: l10n.days),
                            onChanged: (value) => duration = int.tryParse(value) ?? duration,
                          ),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
                            FilledButton(onPressed: () => Navigator.pop(context), child: Text(l10n.ok)),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              )
            : Text(l10n.disablePauseConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () {
              if (enable) {
                settings.setWomensPauseMode(true, startDate: startDate, durationDays: duration);
              } else {
                settings.setWomensPauseMode(false);
              }
              Navigator.pop(context);
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }

  Future<void> _backupData() async {
    final l10n = AppLocalizations.of(context)!;
    final storage = StorageService.instance;

    try {
      final file = await storage.exportBackup();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.backupSaved} ${file.path}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.backupFailed} $e')),
        );
      }
    }
  }

  Future<void> _restoreData() async {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.restoreData),
        content: Text(l10n.restoreConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () async {
              Navigator.pop(context);
              // TODO: Implement file picker for restore
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.filePickerComingSoon)),
              );
            },
            child: Text(l10n.restore),
          ),
        ],
      ),
    );
  }

  Future<void> _clearAllData() async {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.clearAllData, style: const TextStyle(color: Colors.red)),
        content: Text(l10n.clearAllDataConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context);
              // TODO: Implement clear all data
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.clearAllDataComingSoon)),
              );
            },
            child: Text(l10n.clear),
          ),
        ],
      ),
    );
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hour;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    return '$displayHour:$minute $period';
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: theme.primaryColor,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;

  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Column(
        children: children.map((child) {
          final index = children.indexOf(child);
          return Column(
            children: [
              child,
              if (index < children.length - 1)
                Divider(height: 1, indent: 16, endIndent: 16, color: theme.dividerColor),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingTile({
    required this.title,
    this.subtitle,
    required this.leading,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: leading,
      title: Text(title, style: theme.textTheme.titleMedium),
      subtitle: subtitle != null ? Text(subtitle!, style: theme.textTheme.bodySmall) : null,
      trailing: trailing,
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }
}
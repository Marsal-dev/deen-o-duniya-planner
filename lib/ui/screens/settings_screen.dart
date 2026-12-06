import 'package:flutter/material.dart';
import 'package:deen_o_duniya_planner/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:file_picker/file_picker.dart';
import '../../models/app_settings.dart';
import '../../services/storage_service.dart';
import '../../services/notification_service.dart';
import '../../services/alarm_service.dart';
import '../../services/font_service.dart';
import '../../services/audio_service.dart';
import '../../services/auth_service.dart';
import '../../services/backup_service.dart';
import '../../services/tasbih_service.dart';
import '../../utils/constants.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _checkingPermissions = false;
  final AudioService _audioService = AudioService();
  bool _biometricAvailable = false;

  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    await _audioService.initialize();
    await AuthService.initialize();
    await BackupService.initialize();
    _checkBiometricAvailability();
  }

  Future<void> _checkBiometricAvailability() async {
    final available = await AuthService.isBiometricAvailable();
    if (mounted) {
      setState(() {
        _biometricAvailable = available;
      });
    }
  }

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
                items: FontService.fontScales.map((scale) {
                  return DropdownMenuItem(
                    value: scale,
                    child: Text('${(scale * 100).round()}%'),
                  );
                }).toList(),
                onChanged: (value) => settings.setFontScale(value!),
              ),
            ),
            _SettingTile(
              title: l10n.arabicFont,
              subtitle: settings.arabicFontFamily,
              leading: Icon(Icons.font_download_outlined, color: theme.primaryColor),
              trailing: DropdownButton<String>(
                value: settings.arabicFontFamily,
                underline: const SizedBox(),
                items: FontService.arabicFontFamilies.map((font) {
                  return DropdownMenuItem(value: font, child: Text(font));
                }).toList(),
                onChanged: (value) => settings.setArabicFontFamily(value!),
              ),
            ),
            _SettingTile(
              title: l10n.quranFont,
              subtitle: settings.quranFontFamily,
              leading: Icon(Icons.menu_book_outlined, color: theme.primaryColor),
              trailing: DropdownButton<String>(
                value: settings.quranFontFamily,
                underline: const SizedBox(),
                items: FontService.quranFontFamilies.map((font) {
                  return DropdownMenuItem(value: font, child: Text(font));
                }).toList(),
                onChanged: (value) => settings.setQuranFontFamily(value!),
              ),
            ),
          ]),

          const SizedBox(height: 24),

          // Audio Settings Section
          _SectionHeader(title: l10n.audioSettings),
          _SettingsCard(children: [
            _SettingTile(
              title: l10n.masterVolume,
              subtitle: '${(_audioService.masterVolume * 100).round()}%',
              leading: Icon(Icons.volume_up_outlined, color: theme.primaryColor),
              trailing: SizedBox(
                width: 120,
                child: Slider(
                  value: _audioService.masterVolume,
                  onChanged: (v) => _audioService.saveSettings(masterVolume: v),
                ),
              ),
            ),
            _SettingTile(
              title: l10n.adhanVolume,
              subtitle: '${(_audioService.adhanVolume * 100).round()}%',
              leading: Icon(Icons.mosque_outlined, color: theme.primaryColor),
              trailing: SizedBox(
                width: 120,
                child: Slider(
                  value: _audioService.adhanVolume,
                  onChanged: (v) => _audioService.saveSettings(adhanVolume: v),
                ),
              ),
            ),
            _SettingTile(
              title: l10n.azkarVolume,
              subtitle: '${(_audioService.azkarVolume * 100).round()}%',
              leading: Icon(Icons.music_note_outlined, color: theme.primaryColor),
              trailing: SizedBox(
                width: 120,
                child: Slider(
                  value: _audioService.azkarVolume,
                  onChanged: (v) => _audioService.saveSettings(azkarVolume: v),
                ),
              ),
            ),
            _SettingTile(
              title: l10n.tasbihVolume,
              subtitle: '${(_audioService.tasbihVolume * 100).round()}%',
              leading: Icon(Icons.mosque_outlined, color: theme.primaryColor),
              trailing: SizedBox(
                width: 120,
                child: Slider(
                  value: _audioService.tasbihVolume,
                  onChanged: (v) => _audioService.saveSettings(tasbihVolume: v),
                ),
              ),
            ),
            _SettingTile(
              title: l10n.adhanEnabled,
              subtitle: l10n.adhanEnabledDesc,
              leading: Icon(Icons.notifications_active_outlined, color: theme.primaryColor),
              trailing: Switch(
                value: _audioService.adhanEnabled,
                onChanged: (v) => _audioService.saveSettings(adhanEnabled: v),
              ),
            ),
            _SettingTile(
              title: l10n.azkarEnabled,
              subtitle: l10n.azkarEnabledDesc,
              leading: Icon(Icons.music_note_outlined, color: theme.primaryColor),
              trailing: Switch(
                value: _audioService.azkarEnabled,
                onChanged: (v) => _audioService.saveSettings(azkarEnabled: v),
              ),
            ),
            _SettingTile(
              title: l10n.tasbihEnabled,
              subtitle: l10n.tasbihEnabledDesc,
              leading: Icon(Icons.mosque_outlined, color: theme.primaryColor),
              trailing: Switch(
                value: _audioService.tasbihEnabled,
                onChanged: (v) => _audioService.saveSettings(tasbihEnabled: v),
              ),
            ),
            _SettingTile(
              title: l10n.adhanSound,
              subtitle: _audioService.selectedAdhan.split('/').last,
              leading: Icon(Icons.library_music_outlined, color: theme.primaryColor),
              trailing: const Icon(Icons.chevron_right),
              onTap: _showAdhanSelectionDialog,
            ),
            _SettingTile(
              title: l10n.playInBackground,
              subtitle: l10n.playInBackgroundDesc,
              leading: Icon(Icons.settings_remote_outlined, color: theme.primaryColor),
              trailing: Switch(
                value: _audioService.playInBackground,
                onChanged: (v) => _audioService.saveSettings(playInBackground: v),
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

          // Privacy & Security Section
          _SectionHeader(title: l10n.privacySecurity),
          _SettingsCard(children: [
            _SettingTile(
              title: l10n.appLock,
              subtitle: AuthService.isLockEnabled ? l10n.enabled : l10n.disabled,
              leading: Icon(Icons.lock_outline, color: theme.primaryColor),
              trailing: Switch(
                value: AuthService.pinEnabled,
                onChanged: (v) => _togglePinLock(v),
              ),
            ),
            if (AuthService.pinEnabled)
              _SettingTile(
                title: l10n.changePin,
                subtitle: l10n.changePinDesc,
                leading: Icon(Icons.pin_outlined, color: theme.primaryColor),
                trailing: const Icon(Icons.chevron_right),
                onTap: _changePin,
              ),
            if (_biometricAvailable)
              _SettingTile(
                title: l10n.biometricLock,
                subtitle: AuthService.biometricEnabled ? l10n.enabled : l10n.disabled,
                leading: Icon(Icons.fingerprint_outlined, color: theme.primaryColor),
                trailing: Switch(
                  value: AuthService.biometricEnabled,
                  onChanged: (v) async {
                    await AuthService.setBiometricEnabled(v);
                    if (mounted) setState(() {});
                  },
                ),
              ),
            _SettingTile(
              title: l10n.autoLockTimeout,
              subtitle: '${AuthService.lockTimeoutMinutes} ${l10n.minutes}',
              leading: Icon(Icons.timer_outlined, color: theme.primaryColor),
              trailing: DropdownButton<int>(
                value: AuthService.lockTimeoutMinutes,
                underline: const SizedBox(),
                items: [1, 2, 5, 10, 15, 30, 60].map((m) {
                  return DropdownMenuItem(value: m, child: Text('$m ${l10n.min}'));
                }).toList(),
                onChanged: (v) async {
                  if (v != null) {
                    await AuthService.setLockTimeout(v);
                    if (mounted) setState(() {});
                  }
                },
              ),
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

          // Data Management Section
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
              title: l10n.shareBackup,
              subtitle: l10n.shareBackupDesc,
              leading: Icon(Icons.share_outlined, color: theme.primaryColor),
              trailing: const Icon(Icons.chevron_right),
              onTap: _shareBackup,
            ),
            _SettingTile(
              title: l10n.restoreData,
              subtitle: l10n.restoreDataDesc,
              leading: Icon(Icons.restore_outlined, color: theme.primaryColor),
              trailing: const Icon(Icons.chevron_right),
              onTap: _restoreData,
            ),
            _SettingTile(
              title: l10n.manageBackups,
              subtitle: l10n.manageBackupsDesc,
              leading: Icon(Icons.folder_outlined, color: theme.primaryColor),
              trailing: const Icon(Icons.chevron_right),
              onTap: _manageBackups,
            ),
            _SettingTile(
              title: l10n.autoBackup,
              subtitle: BackupService.autoBackupEnabled ? l10n.enabled : l10n.disabled,
              leading: Icon(Icons.autorenew_outlined, color: theme.primaryColor),
              trailing: Switch(
                value: BackupService.autoBackupEnabled,
                onChanged: (v) => BackupService.setAutoBackupEnabled(v),
              ),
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

          // Tasbih Settings Section
          _SectionHeader(title: l10n.tasbihSettings),
          _SettingsCard(children: [
            _SettingTile(
              title: l10n.hapticFeedback,
              subtitle: l10n.hapticFeedbackDesc,
              leading: Icon(Icons.vibration_outlined, color: theme.primaryColor),
              trailing: Switch(
                value: TasbihService.hapticEnabled,
                onChanged: (v) => TasbihService.saveSettings(hapticEnabled: v),
              ),
            ),
            _SettingTile(
              title: l10n.sound,
              subtitle: l10n.soundDesc,
              leading: Icon(Icons.volume_up_outlined, color: theme.primaryColor),
              trailing: Switch(
                value: TasbihService.soundEnabled,
                onChanged: (v) => TasbihService.saveSettings(soundEnabled: v),
              ),
            ),
            _SettingTile(
              title: l10n.keepScreenOn,
              subtitle: l10n.keepScreenOnDesc,
              leading: Icon(Icons.screen_lock_portrait_outlined, color: theme.primaryColor),
              trailing: Switch(
                value: TasbihService.keepScreenOn,
                onChanged: (v) => TasbihService.saveSettings(keepScreenOn: v),
              ),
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

  // ============ DIALOGS AND HELPERS ============

  void _showAdhanSelectionDialog() {
    final adhans = AudioService.getAvailableAdhans();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.adhanSound),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: adhans.length,
            itemBuilder: (context, index) {
              final adhan = adhans[index];
              final isSelected = _audioService.selectedAdhan == adhan.assetPath;
              return ListTile(
                leading: Radio<String>(
                  value: adhan.assetPath,
                  groupValue: _audioService.selectedAdhan,
                  onChanged: (value) async {
                    if (value != null) {
                      await _audioService.setSelectedAdhan(adhan.id);
                      Navigator.pop(context);
                      setState(() {});
                    }
                  },
                ),
                title: Text(adhan.name),
                subtitle: Text(adhan.nameUr),
                trailing: IconButton(
                  icon: const Icon(Icons.play_arrow),
                  onPressed: () => _audioService.testPlayAdhan(adhan.id),
                ),
                onTap: () async {
                  await _audioService.setSelectedAdhan(adhan.id);
                  Navigator.pop(context);
                  setState(() {});
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(AppLocalizations.of(context)!.close)),
        ],
      ),
    );
  }

  void _togglePinLock(bool enable) async {
    if (enable) {
      _showSetPinDialog();
    } else {
      _showRemovePinDialog();
    }
  }

  void _showSetPinDialog() {
    final pinController = TextEditingController();
    final confirmController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.setPin),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: pinController,
              decoration: InputDecoration(labelText: AppLocalizations.of(context)!.enterPin),
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 6,
            ),
            TextField(
              controller: confirmController,
              decoration: InputDecoration(labelText: AppLocalizations.of(context)!.confirmPin),
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 6,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(AppLocalizations.of(context)!.cancel)),
          FilledButton(
            onPressed: () async {
              if (pinController.text == confirmController.text && pinController.text.length >= 4) {
                await AuthService.setPin(pinController.text);
                Navigator.pop(context);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppLocalizations.of(context)!.pinSetSuccess)),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppLocalizations.of(context)!.pinsDoNotMatch)),
                );
              }
            },
            child: Text(AppLocalizations.of(context)!.save),
          ),
        ],
      ),
    );
  }

  void _showRemovePinDialog() {
    final pinController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.removePin),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(AppLocalizations.of(context)!.enterCurrentPin),
            TextField(
              controller: pinController,
              decoration: InputDecoration(labelText: AppLocalizations.of(context)!.pin),
              keyboardType: TextInputType.number,
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(AppLocalizations.of(context)!.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              if (AuthService.verifyPin(pinController.text)) {
                await AuthService.removePin();
                Navigator.pop(context);
                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppLocalizations.of(context)!.pinRemoved)),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppLocalizations.of(context)!.incorrectPin)),
                );
              }
            },
            child: Text(AppLocalizations.of(context)!.remove),
          ),
        ],
      ),
    );
  }

  void _changePin() {
    final currentController = TextEditingController();
    final newController = TextEditingController();
    final confirmController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.changePin),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: currentController,
              decoration: InputDecoration(labelText: AppLocalizations.of(context)!.currentPin),
              keyboardType: TextInputType.number,
              obscureText: true,
            ),
            TextField(
              controller: newController,
              decoration: InputDecoration(labelText: AppLocalizations.of(context)!.newPin),
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 6,
            ),
            TextField(
              controller: confirmController,
              decoration: InputDecoration(labelText: AppLocalizations.of(context)!.confirmPin),
              keyboardType: TextInputType.number,
              obscureText: true,
              maxLength: 6,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(AppLocalizations.of(context)!.cancel)),
          FilledButton(
            onPressed: () async {
              if (AuthService.verifyPin(currentController.text) &&
                  newController.text == confirmController.text &&
                  newController.text.length >= 4) {
                await AuthService.setPin(newController.text);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppLocalizations.of(context)!.pinChanged)),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(AppLocalizations.of(context)!.invalidPinChange)),
                );
              }
            },
            child: Text(AppLocalizations.of(context)!.save),
          ),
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
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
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
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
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

  Future<void> _shareBackup() async {
    await BackupService.createAndShareBackup(context);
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
              await BackupService.pickAndRestoreBackup(context);
            },
            child: Text(l10n.restore),
          ),
        ],
      ),
    );
  }

  Future<void> _manageBackups() async {
    final l10n = AppLocalizations.of(context)!;
    final backups = await BackupService.getLocalBackups();

    // Pre-compute file sizes
    final Map<String, String> fileSizes = {};
    for (final file in backups) {
      try {
        final size = await file.length();
        fileSizes[file.path] = BackupService.formatFileSize(size);
      } catch (e) {
        fileSizes[file.path] = 'Unknown';
      }
    }

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.manageBackups),
        content: SizedBox(
          width: double.maxFinite,
          child: backups.isEmpty
              ? Center(child: Text(l10n.noBackupsFound))
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: backups.length,
                  itemBuilder: (context, index) {
                    final file = backups[index];
                    return ListTile(
                      leading: const Icon(Icons.file_present),
                      title: Text(file.path.split('/').last),
                      subtitle: Text(fileSizes[file.path] ?? 'Unknown'),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          await BackupService.deleteBackup(file);
                          Navigator.pop(context);
                          _manageBackups(); // Refresh
                        },
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.close)),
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
              _showClearAllDataConfirm();
            },
            child: Text(l10n.clear),
          ),
        ],
      ),
    );
  }

  Future<void> _showClearAllDataConfirm() async {
    final l10n = AppLocalizations.of(context)!;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.clearAllData, style: const TextStyle(color: Colors.red)),
        content: Text(l10n.clearAllDataFinalConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(l10n.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(context);
              // Clear all data
              await TasbihService.resetAllData();
              await AuthService.removePin();
              // TODO: Clear other data
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(l10n.allDataCleared)),
                );
              }
            },
            child: Text(l10n.confirm),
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
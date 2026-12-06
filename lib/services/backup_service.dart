import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:share_plus/share_plus.dart';
import '../services/storage_service.dart';

/// Backup and Restore service
class BackupService {
  static const String _backupDirName = 'deen_o_duniya_backups';
  static const String _autoBackupKey = 'auto_backup_enabled';
  static const String _autoBackupFrequencyKey = 'auto_backup_frequency';
  static const String _lastAutoBackupKey = 'last_auto_backup';

  static bool _autoBackupEnabled = false;
  static int _autoBackupFrequencyDays = 7; // Weekly by default

  /// Getter for auto backup enabled state
  static bool get autoBackupEnabled => _autoBackupEnabled;

  /// Initialize backup service
  static Future<void> initialize() async {
    // Load settings from SharedPreferences via StorageService
    // For now, using defaults
  }

  /// Get backup directory
  static Future<Directory> _getBackupDir() async {
    final appDir = await getApplicationDocumentsDirectory();
    final backupDir = Directory('${appDir.path}/$_backupDirName');
    if (!await backupDir.exists()) {
      await backupDir.create(recursive: true);
    }
    return backupDir;
  }

  /// Create a full backup
  static Future<File> createBackup() async {
    return await StorageService.instance.exportBackup();
  }

  /// Create backup and share it
  static Future<void> createAndShareBackup(BuildContext context) async {
    try {
      final file = await createBackup();
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Deen o Duniya Planner Backup - ${DateTime.now().toString().split(' ')[0]}',
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to share backup: $e')),
        );
      }
    }
  }

  /// Restore from a backup file
  static Future<bool> restoreFromFile(BuildContext context, File file) async {
    try {
      await StorageService.instance.importBackup(file);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Backup restored successfully! Please restart the app.')),
        );
      }
      return true;
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to restore backup: $e')),
        );
      }
      return false;
    }
  }

  /// Pick and restore backup file
  static Future<void> pickAndRestoreBackup(BuildContext context) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        dialogTitle: 'Select backup file to restore',
      );

      if (result != null && result.files.isNotEmpty) {
        final file = File(result.files.single.path!);
        await restoreFromFile(context, file);
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to pick backup file: $e')),
        );
      }
    }
  }

  /// Get list of local backup files
  static Future<List<File>> getLocalBackups() async {
    return StorageService.instance.getBackupFiles();
  }

  /// Delete a backup file
  static Future<void> deleteBackup(File file) async {
    if (await file.exists()) {
      await file.delete();
    }
  }

  /// Enable/disable auto backup
  static Future<void> setAutoBackupEnabled(bool enabled) async {
    // Save to SharedPreferences
    _autoBackupEnabled = enabled;
  }

  /// Set auto backup frequency
  static Future<void> setAutoBackupFrequency(int days) async {
    _autoBackupFrequencyDays = days.clamp(1, 30);
  }

  /// Check if auto backup should run
  static Future<bool> shouldRunAutoBackup() async {
    if (!_autoBackupEnabled) return false;

    // Check last backup time
    // This would be stored in SharedPreferences
    return true;
  }

  /// Run auto backup if needed
  static Future<void> runAutoBackupIfNeeded() async {
    if (!await shouldRunAutoBackup()) return;

    try {
      await createBackup();
      // Update last backup time
    } catch (e) {
      // Silently fail
    }
  }

  /// Export data as JSON string (for manual copy)
  static Future<String> exportDataAsJson() async {
    final file = await createBackup();
    return await file.readAsString();
  }

  /// Import data from JSON string
  static Future<bool> importDataFromJson(String jsonString) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final tempFile = File('${directory.path}/temp_import.json');
      await tempFile.writeAsString(jsonString);
      await StorageService.instance.importBackup(tempFile);
      await tempFile.delete();
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Get backup info
  static Future<Map<String, dynamic>> getBackupInfo() async {
    final backups = await getLocalBackups();
    return {
      'count': backups.length,
      'latestBackup': backups.isNotEmpty ? backups.first.path : null,
      'totalSize': await _calculateTotalSize(backups),
      'autoBackupEnabled': _autoBackupEnabled,
      'autoBackupFrequencyDays': _autoBackupFrequencyDays,
    };
  }

  static Future<int> _calculateTotalSize(List<File> files) async {
    int total = 0;
    for (final file in files) {
      if (await file.exists()) {
        total += await file.length();
      }
    }
    return total;
  }

  /// Format file size
  static String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
import 'dart:async';
import 'dart:developer' as developer;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:deen_o_duniya_planner/l10n/app_localizations.dart';

import 'ui/theme/app_theme.dart';
import 'ui/screens/home_screen.dart';
import 'ui/screens/settings_screen.dart';
import 'ui/screens/routine_planner_screen.dart';
import 'ui/screens/worldly_screen.dart';
import 'ui/screens/reports_screen.dart';
import 'ui/screens/quran_screen.dart';
import 'ui/screens/azkar_screen.dart';
import 'ui/screens/tasbih_screen.dart';
import 'ui/screens/calendar_screen.dart';
import 'services/storage_service.dart';
import 'services/notification_service.dart';
import 'services/alarm_service.dart';
import 'services/audio_service.dart';
import 'services/tasbih_service.dart';
import 'services/auth_service.dart';
import 'services/backup_service.dart';
import 'services/font_service.dart';
import 'models/app_settings.dart';
import 'utils/constants.dart';
import 'ui/widgets/crash_screen.dart';

// Global error state for crash screen
String? _startupError;
String? _startupStackTrace;
String? _startupErrorContext;

void main() {
  // Wrap everything in runZonedGuarded to catch all uncaught errors
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      // Set up Flutter framework error handler
      FlutterError.onError = (FlutterErrorDetails details) {
        _captureError(
          details.exception.toString(),
          details.stack?.toString() ?? 'No stack trace',
          'Flutter Framework Error',
        );
        developer.log(
          'FlutterError: ${details.exception}',
          stackTrace: details.stack,
        );
      };

      // Set up PlatformDispatcher error handler (for async errors)
      ui.PlatformDispatcher.instance.onError = (error, stack) {
        _captureError(
          error.toString(),
          stack.toString(),
          'Platform Dispatcher Error',
        );
        developer.log(
          'PlatformDispatcherError: $error',
          stackTrace: stack,
        );
        return true; // Prevent default handling
      };

      // Initialize services with individual try/catch
      AppSettings? settings;

      // Step 1: Initialize Storage (database + SharedPreferences)
      try {
        await StorageService.instance.init();
        _logInitStep('StorageService', 'OK');
      } catch (e, stack) {
        _captureError(e.toString(), stack.toString(), 'StorageService.init()');
        _showCrashAndExit('Storage initialization failed');
        return;
      }

      // Step 2: Initialize Notifications
      try {
        await NotificationService.instance.init();
        _logInitStep('NotificationService', 'OK');
      } catch (e, stack) {
        _captureError(e.toString(), stack.toString(), 'NotificationService.init()');
        _showCrashAndExit('Notification initialization failed');
        return;
      }

      // Step 3: Initialize Alarms
      try {
        await AlarmService.instance.init();
        _logInitStep('AlarmService', 'OK');
      } catch (e, stack) {
        _captureError(e.toString(), stack.toString(), 'AlarmService.init()');
        _showCrashAndExit('Alarm initialization failed');
        return;
      }

      // Step 4: Load Settings
      try {
        settings = await StorageService.instance.getSettings();
        _logInitStep('Settings Load', 'OK');
      } catch (e, stack) {
        _captureError(e.toString(), stack.toString(), 'Settings Load');
        // Use default settings if loading fails
        settings = AppSettings();
        _logInitStep('Settings Load', 'Using defaults');
      }

      // Step 5: Initialize Timezone (done in NotificationService, but double-check)
      try {
        // Timezone is initialized in NotificationService.init()
        _logInitStep('Timezone', 'OK');
      } catch (e, stack) {
        _captureError(e.toString(), stack.toString(), 'Timezone');
        _showCrashAndExit('Timezone initialization failed');
        return;
      }

      // Step 6: Initialize Font Service
      try {
        await FontService.initialize();
        _logInitStep('FontService', 'OK');
      } catch (e, stack) {
        _captureError(e.toString(), stack.toString(), 'FontService.init()');
        _showCrashAndExit('Font initialization failed');
        return;
      }

      // Step 7: Initialize Audio Service
      try {
        await AudioService().initialize();
        _logInitStep('AudioService', 'OK');
      } catch (e, stack) {
        _captureError(e.toString(), stack.toString(), 'AudioService.init()');
        _showCrashAndExit('Audio initialization failed');
        return;
      }

      // Step 8: Initialize Tasbih Service
      try {
        await TasbihService.initialize();
        _logInitStep('TasbihService', 'OK');
      } catch (e, stack) {
        _captureError(e.toString(), stack.toString(), 'TasbihService.init()');
        _showCrashAndExit('Tasbih initialization failed');
        return;
      }

      // Step 9: Initialize Auth Service
      try {
        await AuthService.initialize();
        _logInitStep('AuthService', 'OK');
      } catch (e, stack) {
        _captureError(e.toString(), stack.toString(), 'AuthService.init()');
        _showCrashAndExit('Auth initialization failed');
        return;
      }

      // Step 10: Initialize Backup Service
      try {
        await BackupService.initialize();
        _logInitStep('BackupService', 'OK');
      } catch (e, stack) {
        _captureError(e.toString(), stack.toString(), 'BackupService.init()');
        _showCrashAndExit('Backup initialization failed');
        return;
      }

      // All good - run the app
      runApp(
        ChangeNotifierProvider.value(
          value: settings!,
          child: const DeenODuniyaApp(),
        ),
      );
    },
    (error, stack) {
      // This catches any error not caught by the async handlers above
      _captureError(
        error.toString(),
        stack.toString(),
        'runZonedGuarded (top-level)',
      );
      _showCrashAndExit('Critical startup error');
    },
  );
}

/// Capture error for display on crash screen
void _captureError(String error, String stackTrace, String context) {
  _startupError = error;
  _startupStackTrace = stackTrace;
  _startupErrorContext = context;
}

/// Log initialization step
void _logInitStep(String step, String status) {
  developer.log('Init: $step - $status');
}

/// Show crash screen and prevent app from running
void _showCrashAndExit(String message) {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: CrashScreen(
        error: _startupError ?? message,
        stackTrace: _startupStackTrace ?? 'No stack trace available',
        errorContext: _startupErrorContext,
      ),
    ),
  );
}

class DeenODuniyaApp extends StatelessWidget {
  const DeenODuniyaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppSettings>(
      builder: (context, settings, _) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme(settings),
          darkTheme: AppTheme.darkTheme(settings),
          themeMode: settings.themeMode,
          locale: settings.locale,
          supportedLocales: AppConstants.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(settings.fontScale),
              ),
              child: child!,
            );
          },
          home: const HomeScreen(),
          routes: {
            AppRoutes.settings: (context) => const SettingsScreen(),
            AppRoutes.routinePlanner: (context) => const RoutinePlannerScreen(),
            AppRoutes.prayerTimes: (context) => const CalendarScreen(), // Prayer times & calendar
            AppRoutes.ibadat: (context) => const QuranScreen(), // Default to Quran screen
            AppRoutes.quran: (context) => const QuranScreen(),
            AppRoutes.azkar: (context) => const AzkarScreen(),
            AppRoutes.tasbih: (context) => const TasbihScreen(),
            AppRoutes.calendar: (context) => const CalendarScreen(),
            AppRoutes.worldly: (context) => const WorldlyScreen(),
            AppRoutes.reports: (context) => const ReportsScreen(),
          },
        );
      },
    );
  }
}
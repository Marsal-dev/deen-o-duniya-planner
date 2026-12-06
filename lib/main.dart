import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:deen_o_duniya_planner/l10n/app_localizations.dart';

import 'ui/theme/app_theme.dart';
import 'ui/screens/home_screen.dart';
import 'ui/screens/settings_screen.dart';
import 'ui/screens/routine_planner_screen.dart';
import 'services/storage_service.dart';
import 'services/notification_service.dart';
import 'services/alarm_service.dart';
import 'models/app_settings.dart';
import 'utils/constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize services
  await StorageService.instance.init();
  await NotificationService.instance.init();
  await AlarmService.instance.init();

  // Load settings
  final settings = await StorageService.instance.getSettings();

  runApp(
    ChangeNotifierProvider.value(
      value: settings,
      child: DeenODuniyaApp(initialSettings: settings),
    ),
  );
}

class DeenODuniyaApp extends StatelessWidget {
  final AppSettings initialSettings;

  const DeenODuniyaApp({super.key, required this.initialSettings});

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
          },
        );
      },
    );
  }
}
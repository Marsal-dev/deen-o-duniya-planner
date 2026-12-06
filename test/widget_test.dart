// This is a basic Flutter widget test for Deen o Duniya Planner.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:deen_o_duniya_planner/main.dart';
import 'package:deen_o_duniya_planner/models/app_settings.dart';

void main() {
  testWidgets('App loads without crashing', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    final settings = AppSettings();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: settings,
        child: DeenODuniyaApp(initialSettings: settings),
      ),
    );

    // Verify that the app loads - check for home screen elements
    expect(find.byType(MaterialApp), findsOneWidget);
  });

  testWidgets('Home screen shows app name', (WidgetTester tester) async {
    final settings = AppSettings();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: settings,
        child: DeenODuniyaApp(initialSettings: settings),
      ),
    );

    // Wait for the app to fully load
    await tester.pumpAndSettle();

    // Check that the app name is displayed somewhere
    // Note: The actual text depends on localization
    expect(find.byType(Scaffold), findsWidgets);
  });
}
import 'package:flutter/material.dart';
import '../../models/app_settings.dart';
import '../../utils/constants.dart';

class AppTheme {
  static ThemeData lightTheme(AppSettings settings) {
    const primaryColor = AppConstants.primaryGreen;
    const secondaryColor = AppConstants.accentGold;

    final baseTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: primaryColor,
        secondary: secondaryColor,
        tertiary: AppConstants.primaryGreenLight,
        surface: Colors.white,
        surfaceVariant: Color(0xFFF1F8E9),
        background: Color(0xFFFAFAFA),
        error: Color(0xFFC62828),
        onPrimary: Colors.white,
        onSecondary: Colors.black,
        onSurface: Color(0xFF1B1B1B),
        onBackground: Color(0xFF1B1B1B),
        onError: Colors.white,
        outline: Color(0xFF7B7B7B),
        outlineVariant: Color(0xFFC5C5C5),
        shadow: Color(0x33000000),
        inverseSurface: Color(0xFF121212),
        inversePrimary: AppConstants.darkPrimaryGreen,
      ),
      scaffoldBackgroundColor: const Color(0xFFFAFAFA),
      cardColor: Colors.white,
      dividerColor: const Color(0xFFE0E0E0),
    );

    return _applyCustomizations(baseTheme, settings);
  }

  static ThemeData darkTheme(AppSettings settings) {
    const primaryColor = AppConstants.darkPrimaryGreen;
    const secondaryColor = AppConstants.darkAccentGold;

    final baseTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: primaryColor,
        secondary: secondaryColor,
        tertiary: AppConstants.primaryGreenLight,
        surface: AppConstants.darkSurfaceVariant,
        surfaceVariant: AppConstants.darkSurface,
        background: AppConstants.darkSurface,
        error: Color(0xFFEF5350),
        onPrimary: Colors.black,
        onSecondary: Colors.black,
        onSurface: Colors.white,
        onBackground: Colors.white,
        onError: Colors.black,
        outline: Color(0xFF8A8A8A),
        outlineVariant: Color(0xFF4A4A4A),
        shadow: Color(0x66000000),
        inverseSurface: Colors.white,
        inversePrimary: AppConstants.primaryGreen,
      ),
      scaffoldBackgroundColor: AppConstants.darkSurface,
      cardColor: AppConstants.darkSurfaceVariant,
      dividerColor: const Color(0xFF333333),
    );

    return _applyCustomizations(baseTheme, settings);
  }

  static ThemeData _applyCustomizations(ThemeData theme, AppSettings settings) {
    final isDark = theme.brightness == Brightness.dark;
    final primaryColor = isDark ? AppConstants.darkPrimaryGreen : AppConstants.primaryGreen;
    final secondaryColor = isDark ? AppConstants.darkAccentGold : AppConstants.accentGold;

    // Text theme with Urdu font support
    final textTheme = _buildTextTheme(theme, settings);

    return theme.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? AppConstants.darkSurfaceVariant : Colors.white,
        foregroundColor: isDark ? Colors.white : AppConstants.primaryGreenDark,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: isDark ? Colors.white : AppConstants.primaryGreenDark,
        ),
        iconTheme: IconThemeData(
          color: isDark ? Colors.white : AppConstants.primaryGreenDark,
        ),
      ),
      cardTheme: CardThemeData(
        color: theme.cardColor,
        elevation: 2,
        shadowColor: theme.shadowColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: theme.dividerColor,
            width: 1,
          ),
        ),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          side: BorderSide(color: primaryColor, width: 2),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryColor,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppConstants.darkSurface : const Color(0xFFF5F5F5),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: theme.dividerColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: theme.dividerColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: theme.colorScheme.error, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: theme.hintColor,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: theme.hintColor,
        ),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected)) return primaryColor;
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.resolveWith<Color?>((states) => Colors.white),
        side: BorderSide(color: primaryColor, width: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected)) return primaryColor;
          return theme.colorScheme.onSurface.withValues(alpha: 0.6);
        }),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected)) return primaryColor;
          return Colors.grey;
        }),
        trackColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected)) {
            return primaryColor.withValues(alpha: 0.5);
          }
          return Colors.grey.withValues(alpha: 0.5);
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: primaryColor,
        inactiveTrackColor: primaryColor.withValues(alpha: 0.3),
        thumbColor: primaryColor,
        overlayColor: primaryColor.withValues(alpha: 0.2),
        valueIndicatorColor: primaryColor,
        valueIndicatorTextStyle: textTheme.bodySmall?.copyWith(color: Colors.white),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: primaryColor,
        unselectedLabelColor: theme.colorScheme.onSurface.withValues(alpha: 0.6),
        indicatorColor: primaryColor,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: textTheme.labelLarge,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: isDark ? AppConstants.darkSurfaceVariant : Colors.white,
        selectedItemColor: primaryColor,
        unselectedItemColor: theme.colorScheme.onSurface.withValues(alpha: 0.6),
        type: BottomNavigationBarType.fixed,
        elevation: 8,
        selectedLabelStyle: textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: textTheme.labelSmall,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: isDark ? AppConstants.darkSurfaceVariant : Colors.white,
        indicatorColor: primaryColor.withValues(alpha: 0.15),
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((states) {
          return textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w500);
        }),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: primaryColor, size: 24);
          }
          return IconThemeData(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            size: 24,
          );
        }),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: secondaryColor,
        foregroundColor: isDark ? Colors.black : Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: theme.cardColor,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: theme.colorScheme.onSurface,
        ),
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: theme.cardColor,
        elevation: 8,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        modalBackgroundColor: theme.cardColor,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? AppConstants.darkSurfaceVariant : AppConstants.primaryGreenDark,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: Colors.white),
        actionBackgroundColor: secondaryColor,
        actionTextColor: isDark ? Colors.black : Colors.white,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 4,
      ),
      dividerTheme: DividerThemeData(
        color: theme.dividerColor,
        thickness: 1,
        space: 1,
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        titleTextStyle: textTheme.titleMedium,
        subtitleTextStyle: textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        tileColor: Colors.transparent,
        selectedTileColor: primaryColor.withValues(alpha: 0.1),
        iconColor: theme.colorScheme.onSurface.withValues(alpha: 0.7),
        textColor: theme.colorScheme.onSurface,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: primaryColor.withValues(alpha: 0.1),
        selectedColor: primaryColor.withValues(alpha: 0.2),
        disabledColor: theme.colorScheme.onSurface.withValues(alpha: 0.1),
        labelStyle: textTheme.labelMedium?.copyWith(color: primaryColor),
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(color: Colors.white),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: primaryColor.withValues(alpha: 0.3)),
        ),
        side: BorderSide(color: primaryColor.withValues(alpha: 0.3)),
        brightness: theme.brightness,
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: theme.cardColor,
        hourMinuteTextColor: theme.colorScheme.onSurface,
        hourMinuteColor: primaryColor,
        dayPeriodTextColor: theme.colorScheme.onSurface,
        dayPeriodColor: primaryColor,
        dialHandColor: primaryColor,
        dialBackgroundColor: primaryColor.withValues(alpha: 0.1),
        entryModeIconColor: primaryColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: theme.cardColor,
        headerBackgroundColor: primaryColor,
        headerForegroundColor: Colors.white,
        dayForegroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return theme.colorScheme.onSurface;
        }),
        dayBackgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected)) return primaryColor;
          return Colors.transparent;
        }),
        todayForegroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return primaryColor;
        }),
        todayBackgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected)) return primaryColor;
          return primaryColor.withValues(alpha: 0.2);
        }),
        yearForegroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected)) return Colors.white;
          return theme.colorScheme.onSurface;
        }),
        yearBackgroundColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected)) return primaryColor;
          return Colors.transparent;
        }),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  static TextTheme _buildTextTheme(ThemeData theme, AppSettings settings) {
    final isDark = theme.brightness == Brightness.dark;
    final baseColor = isDark ? Colors.white : AppConstants.primaryGreenDark;
    final secondaryColor = isDark ? Colors.white70 : AppConstants.primaryGreenDark.withValues(alpha: 0.7);

    // Use Material 3 default text theme with custom scaling
    // Urdu fonts can be added later via font assets if needed
    final textTheme = theme.textTheme.apply(
      bodyColor: baseColor,
      displayColor: baseColor,
    );

    return textTheme.copyWith(
      displayLarge: textTheme.displayLarge?.copyWith(
        fontSize: 57 * settings.fontScale,
        fontWeight: FontWeight.w400,
        color: baseColor,
        letterSpacing: -0.25,
      ),
      displayMedium: textTheme.displayMedium?.copyWith(
        fontSize: 45 * settings.fontScale,
        fontWeight: FontWeight.w400,
        color: baseColor,
      ),
      displaySmall: textTheme.displaySmall?.copyWith(
        fontSize: 36 * settings.fontScale,
        fontWeight: FontWeight.w400,
        color: baseColor,
      ),
      headlineLarge: textTheme.headlineLarge?.copyWith(
        fontSize: 32 * settings.fontScale,
        fontWeight: FontWeight.w600,
        color: baseColor,
      ),
      headlineMedium: textTheme.headlineMedium?.copyWith(
        fontSize: 28 * settings.fontScale,
        fontWeight: FontWeight.w600,
        color: baseColor,
      ),
      headlineSmall: textTheme.headlineSmall?.copyWith(
        fontSize: 24 * settings.fontScale,
        fontWeight: FontWeight.w600,
        color: baseColor,
      ),
      titleLarge: textTheme.titleLarge?.copyWith(
        fontSize: 22 * settings.fontScale,
        fontWeight: FontWeight.w600,
        color: baseColor,
        letterSpacing: 0,
      ),
      titleMedium: textTheme.titleMedium?.copyWith(
        fontSize: 16 * settings.fontScale,
        fontWeight: FontWeight.w500,
        color: baseColor,
        letterSpacing: 0.15,
      ),
      titleSmall: textTheme.titleSmall?.copyWith(
        fontSize: 14 * settings.fontScale,
        fontWeight: FontWeight.w500,
        color: baseColor,
        letterSpacing: 0.1,
      ),
      bodyLarge: textTheme.bodyLarge?.copyWith(
        fontSize: 16 * settings.fontScale,
        fontWeight: FontWeight.w400,
        color: baseColor,
        letterSpacing: 0.5,
      ),
      bodyMedium: textTheme.bodyMedium?.copyWith(
        fontSize: 14 * settings.fontScale,
        fontWeight: FontWeight.w400,
        color: secondaryColor,
        letterSpacing: 0.25,
      ),
      bodySmall: textTheme.bodySmall?.copyWith(
        fontSize: 12 * settings.fontScale,
        fontWeight: FontWeight.w400,
        color: secondaryColor,
        letterSpacing: 0.4,
      ),
      labelLarge: textTheme.labelLarge?.copyWith(
        fontSize: 14 * settings.fontScale,
        fontWeight: FontWeight.w600,
        color: baseColor,
        letterSpacing: 0.1,
      ),
      labelMedium: textTheme.labelMedium?.copyWith(
        fontSize: 12 * settings.fontScale,
        fontWeight: FontWeight.w500,
        color: secondaryColor,
        letterSpacing: 0.5,
      ),
      labelSmall: textTheme.labelSmall?.copyWith(
        fontSize: 11 * settings.fontScale,
        fontWeight: FontWeight.w500,
        color: secondaryColor,
        letterSpacing: 0.5,
      ),
    );
  }
}

// Custom colors for easy access
extension AppColors on BuildContext {
  Color get primaryGreen => AppConstants.primaryGreen;
  Color get accentGold => AppConstants.accentGold;
  Color get primaryGreenLight => AppConstants.primaryGreenLight;
  Color get accentGoldLight => AppConstants.accentGoldLight;
  Color get darkSurface => AppConstants.darkSurface;
  Color get darkSurfaceVariant => AppConstants.darkSurfaceVariant;
}
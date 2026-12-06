import 'package:flutter/material.dart';
import '../models/app_settings.dart';

/// Font service for managing Arabic/Urdu fonts with scaling
class FontService {
  static const List<double> _fontScales = [0.85, 1.0, 1.15, 1.3, 1.5];
  static const List<String> _fontScaleLabels = ['Extra Small', 'Small', 'Normal', 'Large', 'Extra Large'];
  static const List<String> _fontScaleLabelsUrdu = ['ذرا سا چھوٹا', 'چھوٹا', 'عام', 'بڑا', 'ذرا سا بڑا'];
  static const List<String> _fontScaleLabelsRoman = ['Extra Small', 'Small', 'Normal', 'Large', 'Extra Large'];

  /// Available Arabic font families
  static const List<String> arabicFontFamilies = [
    'Amiri',
    'Amiri Quran',
    'KFGQPC Uthmanic Script HAFS',
    'KFGQPC Uthmanic Script HAFS Regular',
    'Scheherazade New',
    'Noto Naskh Arabic',
    'Noto Nastaliq Urdu',
    'Roboto', // System fallback
  ];

  /// Available Quran font families (Uthmanic script)
  static const List<String> quranFontFamilies = [
    'KFGQPC Uthmanic Script HAFS',
    'KFGQPC Uthmanic Script HAFS Regular',
    'Amiri Quran',
    'Amiri',
    'Scheherazade New',
    'Noto Naskh Arabic',
  ];

  /// Get available font scales
  static List<double> get fontScales => _fontScales;

  /// Get font scale labels based on language
  static List<String> getFontScaleLabels(String languageCode) {
    switch (languageCode) {
      case 'ur':
        return _fontScaleLabelsUrdu;
      case 'roman':
        return _fontScaleLabelsRoman;
      default:
        return _fontScaleLabels;
    }
  }

  /// Get current font scale index
  static int getFontScaleIndex(double fontScale) {
    for (int i = 0; i < _fontScales.length; i++) {
      if ((_fontScales[i] - fontScale).abs() < 0.01) {
        return i;
      }
    }
    return 1; // Default to normal (1.0)
  }

  /// Get font scale by index
  static double getFontScaleByIndex(int index) {
    if (index >= 0 && index < _fontScales.length) {
      return _fontScales[index];
    }
    return 1.0;
  }

  /// Get Arabic font family from settings
  static String getArabicFontFamily(AppSettings settings) => settings.arabicFontFamily;

  /// Get Quran font family (Uthmanic script) from settings
  static String getQuranFontFamily(AppSettings settings) => settings.quranFontFamily;

  /// Get Urdu font family from settings
  static String getUrduFontFamily(AppSettings settings) => settings.arabicFontFamily;

  /// Get default font family for system
  static String getDefaultFontFamily() => 'Roboto'; // System default

  /// Build TextStyle for Arabic text with proper scaling
  static TextStyle arabicTextStyle({
    required AppSettings settings,
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    TextDecoration? decoration,
  }) {
    final scale = settings.fontScale;
    final baseSize = fontSize ?? 16.0;

    return TextStyle(
      fontFamily: getArabicFontFamily(settings),
      fontSize: baseSize * scale,
      fontWeight: fontWeight ?? FontWeight.normal,
      color: color,
      height: height ?? 1.5, // Better line height for Arabic
      decoration: decoration,
    );
  }

  /// Build TextStyle for Quran text with proper scaling
  static TextStyle quranTextStyle({
    required AppSettings settings,
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
  }) {
    final scale = settings.fontScale;
    final baseSize = fontSize ?? 20.0; // Larger base for Quran

    return TextStyle(
      fontFamily: getQuranFontFamily(settings),
      fontSize: baseSize * scale,
      fontWeight: fontWeight ?? FontWeight.normal,
      color: color,
      height: height ?? 2.0, // Extra line height for Quran readability
    );
  }

  /// Build TextStyle for Urdu text with proper scaling
  static TextStyle urduTextStyle({
    required AppSettings settings,
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
  }) {
    final scale = settings.fontScale;
    final baseSize = fontSize ?? 16.0;

    return TextStyle(
      fontFamily: getUrduFontFamily(settings),
      fontSize: baseSize * scale,
      fontWeight: fontWeight ?? FontWeight.normal,
      color: color,
      height: height ?? 1.5,
    );
  }

  /// Build TextStyle for Roman Urdu / English text
  static TextStyle latinTextStyle({
    required AppSettings settings,
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    TextDecoration? decoration,
    FontStyle? fontStyle,
  }) {
    final scale = settings.fontScale;
    final baseSize = fontSize ?? 16.0;

    return TextStyle(
      fontFamily: getDefaultFontFamily(),
      fontSize: baseSize * scale,
      fontWeight: fontWeight ?? FontWeight.normal,
      fontStyle: fontStyle,
      color: color,
      height: height ?? 1.4,
      decoration: decoration,
    );
  }

  /// Get appropriate TextStyle based on language
  static TextStyle textStyleForLanguage({
    required AppSettings settings,
    required String languageCode,
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
  }) {
    switch (languageCode) {
      case 'ar': // Arabic
        return arabicTextStyle(
          settings: settings,
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          height: height,
        );
      case 'ur': // Urdu
        return urduTextStyle(
          settings: settings,
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          height: height,
        );
      case 'roman': // Roman Urdu
        return latinTextStyle(
          settings: settings,
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          height: height,
        );
      default: // English
        return latinTextStyle(
          settings: settings,
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          height: height,
        );
    }
  }

  /// Check if Arabic/Urdu font is available
  static bool isArabicFontAvailable() {
    // In a real app, you'd check if the font is loaded
    // For now, assume it's available if bundled
    return true;
  }

  /// Get font scale description
  static String getFontScaleDescription(double scale, String languageCode) {
    final index = getFontScaleIndex(scale);
    final labels = getFontScaleLabels(languageCode);
    if (index >= 0 && index < labels.length) {
      return labels[index];
    }
    return scale.toString();
  }

  /// Initialize font service (load fonts, etc.)
  static Future<void> initialize() async {
    // Fonts are loaded via pubspec.yaml asset bundles
    // This method is called during app startup for consistency
    // In future, could pre-load custom fonts here
    return;
  }
}

/// Widget for displaying Arabic text with proper RTL support and scaling
class ArabicText extends StatelessWidget {
  final String text;
  final AppSettings settings;
  final double? fontSize;
  final FontWeight? fontWeight;
  final Color? color;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final double? height;
  final int? maxLines;
  final TextOverflow? overflow;

  const ArabicText({
    super.key,
    required this.text,
    required this.settings,
    this.fontSize,
    this.fontWeight,
    this.color,
    this.textAlign,
    this.textDirection = TextDirection.rtl,
    this.height,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: textDirection!,
      child: Text(
        text,
        style: FontService.arabicTextStyle(
          settings: settings,
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          height: height,
        ),
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
      ),
    );
  }
}

/// Widget for displaying Quran text with proper styling
class QuranText extends StatelessWidget {
  final String text;
  final AppSettings settings;
  final double? fontSize;
  final FontWeight? fontWeight;
  final Color? color;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final double? height;

  const QuranText({
    super.key,
    required this.text,
    required this.settings,
    this.fontSize,
    this.fontWeight,
    this.color,
    this.textAlign,
    this.textDirection = TextDirection.rtl,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: textDirection!,
      child: Text(
        text,
        style: FontService.quranTextStyle(
          settings: settings,
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          height: height,
        ),
        textAlign: textAlign,
      ),
    );
  }
}

/// Widget for displaying Urdu text with proper RTL support
class UrduText extends StatelessWidget {
  final String text;
  final AppSettings settings;
  final double? fontSize;
  final FontWeight? fontWeight;
  final Color? color;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final double? height;

  const UrduText({
    super.key,
    required this.text,
    required this.settings,
    this.fontSize,
    this.fontWeight,
    this.color,
    this.textAlign,
    this.textDirection = TextDirection.rtl,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: textDirection!,
      child: Text(
        text,
        style: FontService.urduTextStyle(
          settings: settings,
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          height: height,
        ),
        textAlign: textAlign,
      ),
    );
  }
}

/// Widget that auto-detects language and applies appropriate font
class LocalizedText extends StatelessWidget {
  final String text;
  final AppSettings settings;
  final String languageCode;
  final double? fontSize;
  final FontWeight? fontWeight;
  final Color? color;
  final TextAlign? textAlign;
  final double? height;
  final int? maxLines;
  final TextOverflow? overflow;

  const LocalizedText({
    super.key,
    required this.text,
    required this.settings,
    required this.languageCode,
    this.fontSize,
    this.fontWeight,
    this.color,
    this.textAlign,
    this.height,
    this.maxLines,
    this.overflow,
  });

  @override
  Widget build(BuildContext context) {
    final isRTL = languageCode == 'ur' || languageCode == 'ar';
    final textDirection = isRTL ? TextDirection.rtl : TextDirection.ltr;

    return Directionality(
      textDirection: textDirection,
      child: Text(
        text,
        style: FontService.textStyleForLanguage(
          settings: settings,
          languageCode: languageCode,
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          height: height,
        ),
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
      ),
    );
  }
}

/// Rich text widget for mixed Arabic/Latin content
class MixedText extends StatelessWidget {
  final List<TextSpan> spans;
  final AppSettings settings;
  final String primaryLanguage;
  final TextAlign? textAlign;

  const MixedText({
    super.key,
    required this.spans,
    required this.settings,
    required this.primaryLanguage,
    this.textAlign,
  });

  @override
  Widget build(BuildContext context) {
    final isRTL = primaryLanguage == 'ur' || primaryLanguage == 'ar';
    final textDirection = isRTL ? TextDirection.rtl : TextDirection.ltr;

    return Directionality(
      textDirection: textDirection,
      child: RichText(
        textAlign: textAlign ?? (isRTL ? TextAlign.right : TextAlign.left),
        text: TextSpan(
          style: FontService.textStyleForLanguage(
            settings: settings,
            languageCode: primaryLanguage,
          ),
          children: spans,
        ),
      ),
    );
  }
}
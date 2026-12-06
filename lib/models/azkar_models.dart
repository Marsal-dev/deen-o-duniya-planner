/// Azkar (supplications) models

/// Categories of Azkar
enum AzkarCategory {
  morning,      // أذكار الصباح
  evening,      // أذكار المساء
  sleep,        // أذكار النوم
  afterPrayer,  // أذكار بعد الصلاة
  general,      // أذكار عامة
}

/// Represents a single Azkar item
class AzkarItem {
  final String id;
  final AzkarCategory category;
  final String arabic;
  final String urdu;
  final String transliteration;
  final String translation;
  final int count; // How many times to repeat
  final String reference; // Hadith/Quran reference
  final String? audioUrl; // Local asset path for audio
  final String? benefits; // Benefits/virtues

  const AzkarItem({
    required this.id,
    required this.category,
    required this.arabic,
    required this.urdu,
    required this.transliteration,
    required this.translation,
    required this.count,
    required this.reference,
    this.audioUrl,
    this.benefits,
  });

  /// Get category display name in English
  String get categoryNameEn {
    switch (category) {
      case AzkarCategory.morning:
        return 'Morning Azkar';
      case AzkarCategory.evening:
        return 'Evening Azkar';
      case AzkarCategory.sleep:
        return 'Sleep Azkar';
      case AzkarCategory.afterPrayer:
        return 'After Prayer Azkar';
      case AzkarCategory.general:
        return 'General Azkar';
    }
  }

  /// Get category display name in Urdu
  String get categoryNameUr {
    switch (category) {
      case AzkarCategory.morning:
        return 'صبح کے اذکار';
      case AzkarCategory.evening:
        return 'شام کے اذکار';
      case AzkarCategory.sleep:
        return 'سونے کے اذکار';
      case AzkarCategory.afterPrayer:
        return 'نماز کے بعد کے اذکار';
      case AzkarCategory.general:
        return 'عام اذکار';
    }
  }

  /// Get category display name in Roman Urdu
  String get categoryNameRoman {
    switch (category) {
      case AzkarCategory.morning:
        return 'Subh ke Azkar';
      case AzkarCategory.evening:
        return 'Sham ke Azkar';
      case AzkarCategory.sleep:
        return 'Sone ke Azkar';
      case AzkarCategory.afterPrayer:
        return 'Namaz ke baad ke Azkar';
      case AzkarCategory.general:
        return 'Aam Azkar';
    }
  }
}

/// User's Azkar progress tracking
class AzkarProgress {
  final String azkarId;
  final int completedCount;
  final DateTime lastCompleted;
  final bool isCompleted; // For daily tracking

  AzkarProgress({
    required this.azkarId,
    required this.completedCount,
    required this.lastCompleted,
    this.isCompleted = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'azkarId': azkarId,
      'completedCount': completedCount,
      'lastCompleted': lastCompleted.toIso8601String(),
      'isCompleted': isCompleted,
    };
  }

  factory AzkarProgress.fromJson(Map<String, dynamic> json) {
    return AzkarProgress(
      azkarId: json['azkarId'] ?? '',
      completedCount: json['completedCount'] ?? 0,
      lastCompleted: DateTime.parse(json['lastCompleted'] ?? DateTime.now().toIso8601String()),
      isCompleted: json['isCompleted'] ?? false,
    );
  }

  AzkarProgress copyWith({
    String? azkarId,
    int? completedCount,
    DateTime? lastCompleted,
    bool? isCompleted,
  }) {
    return AzkarProgress(
      azkarId: azkarId ?? this.azkarId,
      completedCount: completedCount ?? this.completedCount,
      lastCompleted: lastCompleted ?? this.lastCompleted,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

/// Daily Azkar completion status
class DailyAzkarStatus {
  final DateTime date;
  final Map<String, AzkarProgress> progress; // azkarId -> progress
  final int totalCompleted;
  final int totalAzkar;

  DailyAzkarStatus({
    required this.date,
    required this.progress,
    this.totalCompleted = 0,
    this.totalAzkar = 0,
  });

  double get completionPercentage {
    if (totalAzkar == 0) return 0.0;
    return (totalCompleted / totalAzkar) * 100;
  }

  bool get isFullyCompleted => totalCompleted >= totalAzkar && totalAzkar > 0;

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'progress': progress.map((k, v) => MapEntry(k, v.toJson())),
      'totalCompleted': totalCompleted,
      'totalAzkar': totalAzkar,
    };
  }

  factory DailyAzkarStatus.fromJson(Map<String, dynamic> json) {
    return DailyAzkarStatus(
      date: DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
      progress: (json['progress'] as Map<String, dynamic>? ?? {})
          .map((k, v) => MapEntry(k, AzkarProgress.fromJson(v))),
      totalCompleted: json['totalCompleted'] ?? 0,
      totalAzkar: json['totalAzkar'] ?? 0,
    );
  }
}
/// Tasbih/Dhikr counter models

/// Predefined dhikr types
enum DhikrType {
  subhanAllah,      // سبحان الله
  alhamdulillah,    // الحمد لله
  allahuAkbar,      // الله أكبر
  laIlahaIllallah,  // لا إله إلا الله
  astaghfirullah,   // أستغفر الله
  laHawlaWaLaQuwwata, // لا حول ولا قوة إلا بالله
  subhanAllahWaBihamdihi, // سبحان الله وبحمده
  subhanAllahilAzim,    // سبحان الله العظيم
  allahummaSalli,       // اللهم صل على محمد
  custom,               // Custom dhikr
}

/// Represents a single dhikr counter
class TasbihCounter {
  final String id;
  final String name; // Display name
  final String arabic; // Arabic text
  final String urdu; // Urdu translation
  final String transliteration;
  final DhikrType type;
  final int target; // Target count (e.g., 33, 100, 1000)
  int currentCount;
  final DateTime createdAt;
  DateTime? lastUsedAt;
  final bool isDefault; // Built-in counter
  final int vibrationPattern; // 0=none, 1=light, 2=medium, 3=heavy
  final bool soundEnabled;
  final String? customSoundPath;

  TasbihCounter({
    required this.id,
    required this.name,
    required this.arabic,
    required this.urdu,
    required this.transliteration,
    required this.type,
    required this.target,
    this.currentCount = 0,
    required this.createdAt,
    this.lastUsedAt,
    this.isDefault = false,
    this.vibrationPattern = 1,
    this.soundEnabled = true,
    this.customSoundPath,
  });

  /// Get progress percentage (0.0 to 1.0)
  double get progress => target > 0 ? (currentCount / target).clamp(0.0, 1.0) : 0.0;

  /// Check if target is reached
  bool get isTargetReached => currentCount >= target;

  /// Get remaining count to reach target
  int get remaining => target > currentCount ? target - currentCount : 0;

  /// Increment counter
  void increment() {
    currentCount++;
    lastUsedAt = DateTime.now();
  }

  /// Decrement counter (with minimum 0)
  void decrement() {
    if (currentCount > 0) {
      currentCount--;
      lastUsedAt = DateTime.now();
    }
  }

  /// Reset counter to 0
  void reset() {
    currentCount = 0;
    lastUsedAt = DateTime.now();
  }

  /// Set counter to specific value
  void setCount(int count) {
    currentCount = count.clamp(0, target * 10); // Allow up to 10x target
    lastUsedAt = DateTime.now();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'arabic': arabic,
      'urdu': urdu,
      'transliteration': transliteration,
      'type': type.name,
      'target': target,
      'currentCount': currentCount,
      'createdAt': createdAt.toIso8601String(),
      'lastUsedAt': lastUsedAt?.toIso8601String(),
      'isDefault': isDefault,
      'vibrationPattern': vibrationPattern,
      'soundEnabled': soundEnabled,
      'customSoundPath': customSoundPath,
    };
  }

  factory TasbihCounter.fromJson(Map<String, dynamic> json) {
    return TasbihCounter(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      arabic: json['arabic'] ?? '',
      urdu: json['urdu'] ?? '',
      transliteration: json['transliteration'] ?? '',
      type: DhikrType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => DhikrType.custom,
      ),
      target: json['target'] ?? 33,
      currentCount: json['currentCount'] ?? 0,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      lastUsedAt: json['lastUsedAt'] != null ? DateTime.parse(json['lastUsedAt']) : null,
      isDefault: json['isDefault'] ?? false,
      vibrationPattern: json['vibrationPattern'] ?? 1,
      soundEnabled: json['soundEnabled'] ?? true,
      customSoundPath: json['customSoundPath'],
    );
  }

  TasbihCounter copyWith({
    String? id,
    String? name,
    String? arabic,
    String? urdu,
    String? transliteration,
    DhikrType? type,
    int? target,
    int? currentCount,
    DateTime? createdAt,
    DateTime? lastUsedAt,
    bool? isDefault,
    int? vibrationPattern,
    bool? soundEnabled,
    String? customSoundPath,
  }) {
    return TasbihCounter(
      id: id ?? this.id,
      name: name ?? this.name,
      arabic: arabic ?? this.arabic,
      urdu: urdu ?? this.urdu,
      transliteration: transliteration ?? this.transliteration,
      type: type ?? this.type,
      target: target ?? this.target,
      currentCount: currentCount ?? this.currentCount,
      createdAt: createdAt ?? this.createdAt,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      isDefault: isDefault ?? this.isDefault,
      vibrationPattern: vibrationPattern ?? this.vibrationPattern,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      customSoundPath: customSoundPath ?? this.customSoundPath,
    );
  }
}

/// Predefined default counters
class DefaultTasbihCounters {
  static List<TasbihCounter> get defaults => [
    TasbihCounter(
      id: 'subhanAllah',
      name: 'Subhan Allah',
      arabic: 'سُبْحَانَ اللَّهِ',
      urdu: 'اللہ پاک ہے',
      transliteration: 'Subhan Allah',
      type: DhikrType.subhanAllah,
      target: 33,
      createdAt: DateTime.now(),
      isDefault: true,
      vibrationPattern: 1,
      soundEnabled: true,
    ),
    TasbihCounter(
      id: 'alhamdulillah',
      name: 'Alhamdulillah',
      arabic: 'الْحَمْدُ لِلَّهِ',
      urdu: 'اللہ کی تعریف ہے',
      transliteration: 'Alhamdulillah',
      type: DhikrType.alhamdulillah,
      target: 33,
      createdAt: DateTime.now(),
      isDefault: true,
      vibrationPattern: 1,
      soundEnabled: true,
    ),
    TasbihCounter(
      id: 'allahuAkbar',
      name: 'Allahu Akbar',
      arabic: 'اللَّهُ أَكْبَرُ',
      urdu: 'اللہ سب سے بڑا ہے',
      transliteration: 'Allahu Akbar',
      type: DhikrType.allahuAkbar,
      target: 34,
      createdAt: DateTime.now(),
      isDefault: true,
      vibrationPattern: 1,
      soundEnabled: true,
    ),
    TasbihCounter(
      id: 'laIlahaIllallah',
      name: 'La ilaha illa Allah',
      arabic: 'لَا إِلَٰهَ إِلَّا اللَّهُ',
      urdu: 'اللہ کے سوا کوئی معبود نہیں',
      transliteration: 'La ilaha illa Allah',
      type: DhikrType.laIlahaIllallah,
      target: 100,
      createdAt: DateTime.now(),
      isDefault: true,
      vibrationPattern: 2,
      soundEnabled: true,
    ),
    TasbihCounter(
      id: 'astaghfirullah',
      name: 'Astaghfirullah',
      arabic: 'أَسْتَغْفِرُ اللَّهَ',
      urdu: 'میں اللہ سے مغفرت مانگتا ہوں',
      transliteration: 'Astaghfirullah',
      type: DhikrType.astaghfirullah,
      target: 100,
      createdAt: DateTime.now(),
      isDefault: true,
      vibrationPattern: 1,
      soundEnabled: true,
    ),
    TasbihCounter(
      id: 'laHawlaWaLaQuwwata',
      name: 'La hawla wa la quwwata illa billah',
      arabic: 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
      urdu: 'نہی حول ہے نہ قوت، اللہ کے سوا',
      transliteration: 'La hawla wa la quwwata illa billah',
      type: DhikrType.laHawlaWaLaQuwwata,
      target: 100,
      createdAt: DateTime.now(),
      isDefault: true,
      vibrationPattern: 1,
      soundEnabled: true,
    ),
    TasbihCounter(
      id: 'subhanAllahWaBihamdihi',
      name: 'Subhan Allahi wa bihamdihi',
      arabic: 'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
      urdu: 'اللہ پاک ہے اور اس کی تعریف ہے',
      transliteration: 'Subhan Allahi wa bihamdihi',
      type: DhikrType.subhanAllahWaBihamdihi,
      target: 100,
      createdAt: DateTime.now(),
      isDefault: true,
      vibrationPattern: 2,
      soundEnabled: true,
    ),
    TasbihCounter(
      id: 'subhanAllahilAzim',
      name: 'Subhan Allahil Azim',
      arabic: 'سُبْحَانَ اللَّهِ الْعَظِيمِ',
      urdu: 'اللہ پاک ہے، بہت بڑا ہے',
      transliteration: 'Subhan Allahil Azim',
      type: DhikrType.subhanAllahilAzim,
      target: 100,
      createdAt: DateTime.now(),
      isDefault: true,
      vibrationPattern: 1,
      soundEnabled: true,
    ),
    TasbihCounter(
      id: 'allahummaSalli',
      name: 'Allahumma Salli ala Muhammad',
      arabic: 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ',
      urdu: 'اے اللہ! محمد ﷺ پر درود بفرما',
      transliteration: 'Allahumma salli ala Muhammad',
      type: DhikrType.allahummaSalli,
      target: 10,
      createdAt: DateTime.now(),
      isDefault: true,
      vibrationPattern: 2,
      soundEnabled: true,
    ),
  ];
}

/// Session statistics for tasbih
class TasbihSession {
  final String counterId;
  final int count;
  final DateTime startTime;
  final DateTime endTime;
  final Duration duration;

  TasbihSession({
    required this.counterId,
    required this.count,
    required this.startTime,
    required this.endTime,
  }) : duration = endTime.difference(startTime);

  Map<String, dynamic> toJson() {
    return {
      'counterId': counterId,
      'count': count,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'durationInSeconds': duration.inSeconds,
    };
  }

  factory TasbihSession.fromJson(Map<String, dynamic> json) {
    return TasbihSession(
      counterId: json['counterId'] ?? '',
      count: json['count'] ?? 0,
      startTime: DateTime.parse(json['startTime'] ?? DateTime.now().toIso8601String()),
      endTime: DateTime.parse(json['endTime'] ?? DateTime.now().toIso8601String()),
    );
  }
}

/// Daily tasbih statistics
class DailyTasbihStats {
  final DateTime date;
  final Map<String, int> counterTotals; // counterId -> total count
  int totalDhikr;
  final List<TasbihSession> sessions;

  DailyTasbihStats({
    required this.date,
    required this.counterTotals,
    this.totalDhikr = 0,
    this.sessions = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'counterTotals': counterTotals,
      'totalDhikr': totalDhikr,
      'sessions': sessions.map((s) => s.toJson()).toList(),
    };
  }

  factory DailyTasbihStats.fromJson(Map<String, dynamic> json) {
    return DailyTasbihStats(
      date: DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
      counterTotals: Map<String, int>.from(json['counterTotals'] ?? {}),
      totalDhikr: json['totalDhikr'] ?? 0,
      sessions: (json['sessions'] as List? ?? [])
          .map((s) => TasbihSession.fromJson(s))
          .toList(),
    );
  }
}
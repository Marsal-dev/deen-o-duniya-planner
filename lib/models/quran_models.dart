/// Quran data models for Surah and Ayah

/// Represents a Surah (chapter) in the Quran
class Surah {
  final int number;
  final String name; // Arabic name
  final String englishName;
  final String englishNameTranslation;
  final String revelationType; // Meccan or Medinan
  final int numberOfAyahs;
  final List<Ayah> ayahs;

  Surah({
    required this.number,
    required this.name,
    required this.englishName,
    required this.englishNameTranslation,
    required this.revelationType,
    required this.numberOfAyahs,
    required this.ayahs,
  });

  factory Surah.fromJson(Map<String, dynamic> json) {
    return Surah(
      number: json['number'] ?? 0,
      name: json['name'] ?? '',
      englishName: json['englishName'] ?? '',
      englishNameTranslation: json['englishNameTranslation'] ?? '',
      revelationType: json['revelationType'] ?? '',
      numberOfAyahs: json['numberOfAyahs'] ?? 0,
      ayahs: (json['ayahs'] as List? ?? [])
          .map((a) => Ayah.fromJson(a))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'number': number,
      'name': name,
      'englishName': englishName,
      'englishNameTranslation': englishNameTranslation,
      'revelationType': revelationType,
      'numberOfAyahs': numberOfAyahs,
      'ayahs': ayahs.map((a) => a.toJson()).toList(),
    };
  }

  /// Get display name with number
  String get displayName => '$number. $name';

  /// Get short info
  String get shortInfo => '$englishNameTranslation ($numberOfAyahs ayahs)';
}

/// Represents an Ayah (verse) in the Quran
class Ayah {
  final int number; // Ayah number within surah
  final int surahNumber;
  final String text; // Arabic text
  final String textUthmani; // Uthmanic script
  final String textSimple; // Simple Arabic without diacritics
  final int juz; // Juz number (1-30)
  final int page; // Page number (1-604)
  final int hizbQuarter; // Hizb quarter (1-240)
  final bool sajda; // Has prostration

  Ayah({
    required this.number,
    required this.surahNumber,
    required this.text,
    required this.textUthmani,
    required this.textSimple,
    required this.juz,
    required this.page,
    required this.hizbQuarter,
    required this.sajda,
  });

  factory Ayah.fromJson(Map<String, dynamic> json) {
    return Ayah(
      number: json['number'] ?? 0,
      surahNumber: json['surahNumber'] ?? 0,
      text: json['text'] ?? '',
      textUthmani: json['textUthmani'] ?? '',
      textSimple: json['textSimple'] ?? '',
      juz: json['juz'] ?? 1,
      page: json['page'] ?? 1,
      hizbQuarter: json['hizbQuarter'] ?? 1,
      sajda: json['sajda'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'number': number,
      'surahNumber': surahNumber,
      'text': text,
      'textUthmani': textUthmani,
      'textSimple': textSimple,
      'juz': juz,
      'page': page,
      'hizbQuarter': hizbQuarter,
      'sajda': sajda,
    };
  }

  /// Get reference string (e.g., "2:255")
  String get reference => '$surahNumber:$number';

  /// Get full reference with surah name
  String get fullReference => '${QuranService.getSurahName(surahNumber)} $surahNumber:$number';

  /// Check if this is Ayatul Kursi
  bool get isAyatulKursi => surahNumber == 2 && number == 255;

  /// Check if this is the last two ayahs of Surah Baqarah
  bool get isLastTwoBaqarah => surahNumber == 2 && (number == 285 || number == 286);
}

/// Static helper for surah names (to avoid circular dependency)
class QuranService {
  static String getSurahName(int number) {
    const names = [
      'الفاتحة', 'البقرة', 'آل عمران', 'النساء', 'المائدة', 'الأنعام', 'الأعراف', 'الأنفال', 'التوبة', 'يونس',
      'هود', 'يوسف', 'الرعد', 'إبراهيم', 'الحجر', 'النحل', 'الإسراء', 'الكهف', 'مريم', 'طه',
      'الأنبياء', 'الحج', 'المؤمنون', 'النور', 'الفرقان', 'الشعراء', 'النمل', 'القصص', 'العنكبوت', 'الروم',
      'لقمان', 'السجدة', 'الأحزاب', 'سبأ', 'فاطر', 'يس', 'الصافات', 'ص', 'الزمر', 'غافر',
      'فصلت', 'الشورى', 'الزخرف', 'الدخان', 'الجاثية', 'الأحقاف', 'محمد', 'الفتح', 'الحجرات', 'ق',
      'الذاريات', 'الطور', 'النجم', 'القمر', 'الرحمن', 'الواقعة', 'الحديد', 'المجادلة', 'الحشر', 'الممتحنة',
      'الصف', 'الجمعة', 'المنافقون', 'التغابن', 'الطلاق', 'التحريم', 'الملك', 'القلم', 'الحاقة', 'المعارج',
      'نوح', 'الجن', 'المزمل', 'المدثر', 'القيامة', 'الإنسان', 'المرسلات', 'النبأ', 'النازعات', 'عبس',
      'التكوير', 'الانفطار', 'المطففين', 'الانشقاق', 'البروج', 'الطارق', 'الأعلى', 'الغاشية', 'الفجر', 'البلد',
      'الشمس', 'الليل', 'الضحى', 'الشرح', 'التين', 'العلق', 'القدر', 'البينة', 'الزلزلة', 'العاديات',
      'القارعة', 'التكاثر', 'العصر', 'الهمزة', 'الفيل', 'قريش', 'الماعون', 'الكوثر', 'الكافرون', 'النصر',
      'المسد', 'الإخلاص', 'الفلق', 'الناس'
    ];
    return (number >= 1 && number <= 114) ? names[number - 1] : '';
  }
}
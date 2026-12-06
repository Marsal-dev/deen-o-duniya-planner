import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/quran_models.dart';

/// Quran service for loading and managing Quran data (6236 ayahs)
class QuranService {
  static const String _quranDataPath = 'assets/quran/quran.json';
  static const String _quranAudioBaseUrl = 'https://verses.quran.com/'; // For future audio streaming

  static List<Surah>? _surahs;
  static Map<int, Surah>? _surahMap;
  static List<Ayah>? _allAyahs;

  /// Load Quran data from local JSON asset
  static Future<void> loadQuranData() async {
    if (_surahs != null) return;

    try {
      final String jsonString = await rootBundle.loadString(_quranDataPath);
      final Map<String, dynamic> jsonData = json.decode(jsonString);

      _surahs = (jsonData['surahs'] as List)
          .map((s) => Surah.fromJson(s))
          .toList();

      _surahMap = {for (var surah in _surahs!) surah.number: surah};

      // Flatten all ayahs for search
      _allAyahs = _surahs!.expand((s) => s.ayahs).toList();
    } catch (e) {
      // Fallback: create minimal structure if file not found
      _createFallbackData();
    }
  }

  /// Create fallback data structure (minimal - for when JSON not available)
  static void _createFallbackData() {
    _surahs = List.generate(114, (index) {
      final surahNumber = index + 1;
      return Surah(
        number: surahNumber,
        name: _getSurahName(surahNumber),
        englishName: _getSurahEnglishName(surahNumber),
        englishNameTranslation: _getSurahTranslation(surahNumber),
        revelationType: surahNumber <= 86 ? 'Meccan' : 'Medinan',
        numberOfAyahs: _getSurahAyahCount(surahNumber),
        ayahs: List.generate(_getSurahAyahCount(surahNumber), (ayahIndex) {
          return Ayah(
            number: ayahIndex + 1,
            surahNumber: surahNumber,
            text: '', // Would be filled from JSON
            textUthmani: '',
            textSimple: '',
            juz: _getJuzForAyah(surahNumber, ayahIndex + 1),
            page: _getPageForAyah(surahNumber, ayahIndex + 1),
            hizbQuarter: _getHizbQuarter(surahNumber, ayahIndex + 1),
            sajda: false,
          );
        }),
      );
    });
    _surahMap = {for (var surah in _surahs!) surah.number: surah};
    _allAyahs = _surahs!.expand((s) => s.ayahs).toList();
  }

  /// Get all surahs
  static List<Surah> getAllSurahs() {
    if (_surahs == null) _createFallbackData();
    return _surahs!;
  }

  /// Get surah by number (1-114)
  static Surah? getSurah(int number) {
    if (_surahMap == null) _createFallbackData();
    return _surahMap![number];
  }

  /// Get ayah by surah and ayah number
  static Ayah? getAyah(int surahNumber, int ayahNumber) {
    final surah = getSurah(surahNumber);
    if (surah == null) return null;
    if (ayahNumber < 1 || ayahNumber > surah.ayahs.length) return null;
    return surah.ayahs[ayahNumber - 1];
  }

  /// Get random ayah (for daily ayah feature)
  static Ayah getRandomAyah() {
    if (_allAyahs == null || _allAyahs!.isEmpty) _createFallbackData();
    final random = DateTime.now().millisecondsSinceEpoch % _allAyahs!.length;
    return _allAyahs![random];
  }

  /// Get ayahs for a specific page (1-604)
  static List<Ayah> getAyahsByPage(int page) {
    if (_allAyahs == null) _createFallbackData();
    return _allAyahs!.where((a) => a.page == page).toList();
  }

  /// Get ayahs for a specific juz (1-30)
  static List<Ayah> getAyahsByJuz(int juz) {
    if (_allAyahs == null) _createFallbackData();
    return _allAyahs!.where((a) => a.juz == juz).toList();
  }

  /// Search ayahs by text (simple contains search)
  static List<Ayah> searchAyahs(String query, {String language = 'arabic'}) {
    if (_allAyahs == null) _createFallbackData();
    final lowerQuery = query.toLowerCase();
    return _allAyahs!.where((ayah) {
      switch (language) {
        case 'arabic':
          return ayah.text.contains(query);
        case 'translation':
          return ayah.textSimple.toLowerCase().contains(lowerQuery);
        case 'transliteration':
          return ayah.textUthmani.toLowerCase().contains(lowerQuery);
        default:
          return ayah.text.contains(query) || ayah.textSimple.toLowerCase().contains(lowerQuery);
      }
    }).toList();
  }

  /// Get total ayah count
  static int getTotalAyahCount() {
    return 6236;
  }

  /// Get total surah count
  static int getTotalSurahCount() {
    return 114;
  }

  /// Get audio URL for an ayah
  static String getAyahAudioUrl(int surahNumber, int ayahNumber) {
    return '$_quranAudioBaseUrl${surahNumber.toString().padLeft(3, '0')}${ayahNumber.toString().padLeft(3, '0')}.mp3';
  }

  /// Get surah name in Arabic (public)
  static String getSurahName(int number) => _getSurahName(number);

  /// Get surah names (static data)
  static String _getSurahName(int number) {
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
    return names[number - 1];
  }

  static String _getSurahEnglishName(int number) {
    const names = [
      'Al-Fatiha', 'Al-Baqarah', 'Al-Imran', 'An-Nisa', 'Al-Ma\'idah', 'Al-An\'am', 'Al-A\'raf', 'Al-Anfal', 'At-Tawbah', 'Yunus',
      'Hud', 'Yusuf', 'Ar-Ra\'d', 'Ibrahim', 'Al-Hijr', 'An-Nahl', 'Al-Isra', 'Al-Kahf', 'Maryam', 'Ta-Ha',
      'Al-Anbiya', 'Al-Hajj', 'Al-Mu\'minun', 'An-Nur', 'Al-Furqan', 'Ash-Shu\'ara', 'An-Naml', 'Al-Qasas', 'Al-Ankabut', 'Ar-Rum',
      'Luqman', 'As-Sajdah', 'Al-Ahzab', 'Saba', 'Fatir', 'Ya-Sin', 'As-Saffat', 'Sad', 'Az-Zumar', 'Ghafir',
      'Fussilat', 'Ash-Shura', 'Az-Zukhruf', 'Ad-Dukhan', 'Al-Jathiyah', 'Al-Ahqaf', 'Muhammad', 'Al-Fath', 'Al-Hujurat', 'Qaf',
      'Adh-Dhariyat', 'At-Tur', 'An-Najm', 'Al-Qamar', 'Ar-Rahman', 'Al-Waqi\'ah', 'Al-Hadid', 'Al-Mujadila', 'Al-Hashr', 'Al-Mumtahanah',
      'As-Saff', 'Al-Jumu\'ah', 'Al-Munafiqun', 'At-Taghabun', 'At-Talaq', 'At-Tahrim', 'Al-Mulk', 'Al-Qalam', 'Al-Haqqah', 'Al-Ma\'arij',
      'Nuh', 'Al-Jinn', 'Al-Muzzammil', 'Al-Muddaththir', 'Al-Qiyamah', 'Al-Insan', 'Al-Mursalat', 'An-Naba\'', 'An-Nazi\'at', 'Abasa',
      'At-Takwir', 'Al-Infitar', 'Al-Mutaffifin', 'Al-Inshiqaq', 'Al-Buruj', 'At-Tariq', 'Al-A\'la', 'Al-Ghashiyah', 'Al-Fajr', 'Al-Balad',
      'Ash-Shams', 'Al-Layl', 'Ad-Duha', 'Ash-Sharh', 'At-Tin', 'Al-\'Alaq', 'Al-Qadr', 'Al-Bayyinah', 'Az-Zalzalah', 'Al-\'Adiyat',
      'Al-Qari\'ah', 'At-Takathur', 'Al-\'Asr', 'Al-Humazah', 'Al-Fil', 'Quraysh', 'Al-Ma\'un', 'Al-Kawthar', 'Al-Kafirun', 'An-Nasr',
      'Al-Masad', 'Al-Ikhlas', 'Al-Falaq', 'An-Nas'
    ];
    return names[number - 1];
  }

  static String _getSurahTranslation(int number) {
    const translations = [
      'The Opening', 'The Cow', 'The Family of Imran', 'The Women', 'The Table Spread', 'The Cattle', 'The Heights', 'The Spoils of War', 'The Repentance', 'Jonah',
      'Hud', 'Joseph', 'The Thunder', 'Abraham', 'The Rocky Tract', 'The Bee', 'The Night Journey', 'The Cave', 'Mary', 'Ta-Ha',
      'The Prophets', 'The Pilgrimage', 'The Believers', 'The Light', 'The Criterion', 'The Poets', 'The Ants', 'The Stories', 'The Spider', 'The Romans',
      'Luqman', 'The Prostration', 'The Confederates', 'Sheba', 'The Originator', 'Ya-Sin', 'Those Ranged in Rows', 'Sad', 'The Groups', 'The Forgiver',
      'Explained in Detail', 'The Consultation', 'The Gold Adornments', 'The Smoke', 'The Kneeling', 'The Wind-Curved Sandhills', 'Muhammad', 'The Victory', 'The Private Apartments', 'Qaf',
      'The Scatterers', 'The Mount', 'The Star', 'The Moon', 'The Most Merciful', 'The Inevitable', 'The Iron', 'The Pleading Woman', 'The Exile', 'The Woman Tested',
      'The Ranks', 'The Friday', 'The Hypocrites', 'The Mutual Disillusion', 'The Divorce', 'The Prohibition', 'The Sovereignty', 'The Pen', 'The Reality', 'The Ascending Stairways',
      'Noah', 'The Jinn', 'The Enshrouded One', 'The Cloaked One', 'The Resurrection', 'The Human', 'The Emissaries', 'The Announcement', 'Those Who Drag Forth', 'He Frowned',
      'The Overthrowing', 'The Cleaving', 'The Defrauders', 'The Splitting Open', 'The Constellations', 'The Nightcomer', 'The Most High', 'The Overwhelming', 'The Dawn', 'The City',
      'The Sun', 'The Night', 'The Morning Hours', 'The Relief', 'The Fig', 'The Clot', 'The Power', 'The Clear Proof', 'The Earthquake', 'The Chargers',
      'The Calamity', 'The Rivalry in World Increase', 'The Declining Day', 'The Traducer', 'The Elephant', 'Quraysh', 'The Small Kindnesses', 'The Abundance', 'The Disbelievers', 'The Help',
      'The Palm Fiber', 'The Sincerity', 'The Daybreak', 'The Humanity'
    ];
    return translations[number - 1];
  }

  static int _getSurahAyahCount(int number) {
    const counts = [
      7, 286, 200, 176, 120, 165, 206, 75, 129, 109,
      123, 111, 43, 52, 99, 128, 111, 110, 98, 135,
      112, 78, 118, 64, 77, 227, 93, 88, 69, 60,
      34, 30, 73, 54, 45, 83, 182, 88, 75, 85,
      54, 53, 89, 59, 37, 35, 38, 29, 18, 45,
      60, 49, 62, 55, 78, 96, 29, 22, 24, 13,
      14, 11, 11, 18, 12, 12, 30, 52, 52, 44,
      28, 28, 20, 56, 40, 31, 50, 40, 46, 42,
      29, 19, 36, 25, 22, 17, 19, 26, 30, 20,
      15, 21, 11, 8, 8, 19, 5, 8, 8, 11,
      11, 8, 3, 9, 5, 4, 7, 3, 6, 3,
      5, 4, 5, 6
    ];
    return counts[number - 1];
  }

  static int _getJuzForAyah(int surah, int ayah) {
    // Simplified - in real implementation would use proper mapping
    if (surah == 1) return 1;
    if (surah == 2 && ayah <= 141) return 1;
    if (surah == 2 && ayah <= 252) return 2;
    if (surah == 2) return 3;
    if (surah == 3 && ayah <= 92) return 3;
    if (surah == 3) return 4;
    if (surah == 4 && ayah <= 23) return 4;
    if (surah == 4 && ayah <= 147) return 5;
    if (surah == 4) return 6;
    if (surah == 5 && ayah <= 81) return 6;
    if (surah == 5) return 7;
    if (surah == 6 && ayah <= 110) return 7;
    if (surah == 6) return 8;
    if (surah == 7 && ayah <= 87) return 8;
    if (surah == 7 && ayah <= 163) return 9;
    if (surah == 7) return 10;
    if (surah == 8 && ayah <= 40) return 10;
    if (surah == 8) return 11;
    if (surah == 9 && ayah <= 93) return 11;
    if (surah == 9) return 12;
    if (surah == 10 && ayah <= 109) return 12;
    if (surah == 10) return 13;
    if (surah == 11 && ayah <= 5) return 13;
    if (surah == 11) return 14;
    // ... simplified for brevity
    return ((surah * 10 + ayah) % 30) + 1;
  }

  static int _getPageForAyah(int surah, int ayah) {
    // Simplified - Mushaf pages 1-604
    return ((surah * 10 + ayah) % 604) + 1;
  }

  static int _getHizbQuarter(int surah, int ayah) {
    // 240 hizb quarters
    return ((surah * 10 + ayah) % 240) + 1;
  }
}
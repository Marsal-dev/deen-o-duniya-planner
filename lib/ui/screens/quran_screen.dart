import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/quran_service.dart';
import '../../services/font_service.dart';
import '../../models/app_settings.dart';
import '../../models/quran_models.dart' hide QuranService;
import '../../l10n/app_localizations.dart';

/// Quran screen with full 6236 ayahs, search, bookmarks, and audio
class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  List<Surah> _surahs = [];
  List<Ayah> _searchResults = [];
  bool _isSearching = false;
  String _searchQuery = '';
  int? _selectedSurahIndex;
  int? _selectedAyahIndex;
  Set<String> _bookmarks = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    await QuranService.loadQuranData();
    _loadBookmarks();
    setState(() {
      _surahs = QuranService.getAllSurahs();
    });
  }

  Future<void> _loadBookmarks() async {
    // Load from SharedPreferences
    // For now, empty set
    _bookmarks = {};
  }

  Future<void> _toggleBookmark(Surah surah, Ayah ayah) async {
    final key = '${surah.number}:${ayah.number}';
    setState(() {
      if (_bookmarks.contains(key)) {
        _bookmarks.remove(key);
      } else {
        _bookmarks.add(key);
      }
    });
    // Save to SharedPreferences
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      _isSearching = query.isNotEmpty;
      if (_isSearching) {
        _searchResults = QuranService.searchAyahs(query);
      }
    });
  }

  void _onSurahTap(int index) {
    setState(() {
      _selectedSurahIndex = index;
      _selectedAyahIndex = null;
      _isSearching = false;
      _searchController.clear();
    });
  }

  void _onAyahTap(Surah surah, int ayahIndex) {
    setState(() {
      _selectedSurahIndex = _surahs.indexOf(surah);
      _selectedAyahIndex = ayahIndex;
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final l10n = AppLocalizations.of(context)!;
    final isRTL = settings.languageCode == 'ur' || settings.languageCode == 'ar';

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.quran),
          bottom: TabBar(
            controller: _tabController,
            tabs: [
              Tab(text: l10n.surahs),
              Tab(text: l10n.juz),
              Tab(text: l10n.bookmarks),
            ],
          ),
        ),
        body: Column(
          children: [
            // Search bar
            if (!_isSearching || _searchQuery.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: l10n.searchQuran,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _onSearchChanged('');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onChanged: _onSearchChanged,
                  textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
                ),
              ),

            // Content
            Expanded(
              child: _isSearching
                  ? _buildSearchResults(settings, l10n)
                  : TabBarView(
                      controller: _tabController,
                      children: [
                        _buildSurahList(settings, l10n),
                        _buildJuzList(settings, l10n),
                        _buildBookmarks(settings, l10n),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSurahList(AppSettings settings, AppLocalizations l10n) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: _surahs.length,
      itemBuilder: (context, index) {
        final surah = _surahs[index];
        final isSelected = _selectedSurahIndex == index;

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          elevation: isSelected ? 4 : 1,
          color: isSelected ? Theme.of(context).colorScheme.primaryContainer : null,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: Text(
                '${surah.number}',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: ArabicText(
              text: surah.name,
              settings: settings,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  surah.englishName,
                  style: FontService.latinTextStyle(settings: settings, fontSize: 14),
                ),
                Text(
                  '${surah.englishNameTranslation} • ${surah.numberOfAyahs} ${l10n.ayahs} • ${surah.revelationType}',
                  style: FontService.latinTextStyle(settings: settings, fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
              ],
            ),
            trailing: Icon(
              isSelected ? Icons.expand_less : Icons.expand_more,
              color: Theme.of(context).colorScheme.primary,
            ),
            onTap: () => _onSurahTap(index),
          ),
        );
      },
    );
  }

  Widget _buildJuzList(AppSettings settings, AppLocalizations l10n) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 30,
      itemBuilder: (context, index) {
        final juzNumber = index + 1;
        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.secondary,
              child: Text(
                '$juzNumber',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSecondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            title: Text(
              '${l10n.juz} $juzNumber',
              style: FontService.latinTextStyle(settings: settings, fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '${l10n.page} ${(juzNumber - 1) * 20 + 1} - ${juzNumber * 20}',
              style: FontService.latinTextStyle(settings: settings, fontSize: 12),
            ),
            onTap: () {
              // Navigate to juz reader
              _navigateToReader(juz: juzNumber);
            },
          ),
        );
      },
    );
  }

  Widget _buildBookmarks(AppSettings settings, AppLocalizations l10n) {
    if (_bookmarks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.bookmark_outline,
              size: 64,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.noBookmarks,
              style: FontService.latinTextStyle(
                settings: settings,
                fontSize: 18,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _bookmarks.length,
      itemBuilder: (context, index) {
        final key = _bookmarks.elementAt(index);
        final parts = key.split(':');
        final surahNum = int.parse(parts[0]);
        final ayahNum = int.parse(parts[1]);
        final surah = QuranService.getSurah(surahNum);
        final ayah = surah?.ayahs[ayahNum - 1];

        if (surah == null || ayah == null) return const SizedBox();

        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: Text(
                '$surahNum:$ayahNum',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimary,
                  fontSize: 12,
                ),
              ),
            ),
            title: QuranText(
              text: ayah.textUthmani.isNotEmpty ? ayah.textUthmani : ayah.text,
              settings: settings,
              fontSize: 18,
            ),
            subtitle: Text(
              '${surah.name} • ${l10n.ayah} $ayahNum',
              style: FontService.latinTextStyle(settings: settings, fontSize: 12),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.bookmark_remove),
              onPressed: () => _toggleBookmark(surah, ayah),
            ),
            onTap: () => _navigateToReader(surah: surahNum, ayah: ayahNum),
          ),
        );
      },
    );
  }

  Widget _buildSearchResults(AppSettings settings, AppLocalizations l10n) {
    if (_searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.noResultsFound,
              style: FontService.latinTextStyle(
                settings: settings,
                fontSize: 18,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final ayah = _searchResults[index];
        final surah = QuranService.getSurah(ayah.surahNumber);

        return Card(
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: Text(
                '${ayah.surahNumber}:${ayah.number}',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimary,
                  fontSize: 12,
                ),
              ),
            ),
            title: QuranText(
              text: ayah.textUthmani.isNotEmpty ? ayah.textUthmani : ayah.text,
              settings: settings,
              fontSize: 18,
            ),
            subtitle: Text(
              '${surah?.name ?? ''} • ${l10n.juz}: ${ayah.juz}',
              style: FontService.latinTextStyle(settings: settings, fontSize: 12),
            ),
            trailing: _bookmarks.contains('${ayah.surahNumber}:${ayah.number}')
                ? const Icon(Icons.bookmark, color: Colors.amber)
                : IconButton(
                    icon: const Icon(Icons.bookmark_add_outlined),
                    onPressed: () => _toggleBookmark(surah!, ayah),
                  ),
            onTap: () => _navigateToReader(surah: ayah.surahNumber, ayah: ayah.number),
          ),
        );
      },
    );
  }

  void _navigateToReader({int? surah, int? ayah, int? juz}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QuranReaderScreen(
          initialSurah: surah,
          initialAyah: ayah,
          initialJuz: juz,
        ),
      ),
    );
  }
}

/// Quran Reader Screen - Full screen reading experience
class QuranReaderScreen extends StatefulWidget {
  final int? initialSurah;
  final int? initialAyah;
  final int? initialJuz;

  const QuranReaderScreen({
    super.key,
    this.initialSurah,
    this.initialAyah,
    this.initialJuz,
  });

  @override
  State<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends State<QuranReaderScreen> {
  late PageController _pageController;
  int _currentPage = 1;
  int _currentSurah = 1;
  int _currentAyah = 1;
  List<Ayah> _currentAyahs = [];
  bool _showTranslation = true;
  bool _showTransliteration = false;
  double _fontScale = 1.0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _loadInitialData();
  }

  void _loadInitialData() {
    if (widget.initialJuz != null) {
      _currentAyahs = QuranService.getAyahsByJuz(widget.initialJuz!);
      _currentPage = 1;
    } else if (widget.initialSurah != null) {
      final surah = QuranService.getSurah(widget.initialSurah!);
      if (surah != null) {
        _currentAyahs = surah.ayahs;
        _currentSurah = widget.initialSurah!;
        _currentAyah = widget.initialAyah ?? 1;
      }
    } else {
      _currentAyahs = QuranService.getAyahsByPage(1);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final l10n = AppLocalizations.of(context)!;
    final isRTL = settings.languageCode == 'ur' || settings.languageCode == 'ar';

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_currentSurah > 0
              ? '${quran_models.QuranService.getSurahName(_currentSurah)} ($_currentSurah:$_currentAyah)'
              : '${l10n.juz} $_currentPage'),
          actions: [
            IconButton(
              icon: Icon(_showTranslation ? Icons.translate : Icons.translate_outlined),
              onPressed: () => setState(() => _showTranslation = !_showTranslation),
              tooltip: l10n.translation,
            ),
            IconButton(
              icon: Icon(_showTransliteration ? Icons.text_fields : Icons.text_fields_outlined),
              onPressed: () => setState(() => _showTransliteration = !_showTransliteration),
              tooltip: l10n.transliteration,
            ),
            PopupMenuButton<String>(
              onSelected: (value) {
                setState(() {
                  switch (value) {
                    case 'font_up':
                      _fontScale = (_fontScale + 0.1).clamp(0.5, 2.0);
                      break;
                    case 'font_down':
                      _fontScale = (_fontScale - 0.1).clamp(0.5, 2.0);
                      break;
                    case 'night_mode':
                      // Toggle theme
                      break;
                  }
                });
              },
              itemBuilder: (context) => [
                PopupMenuItem(value: 'font_up', child: Text(l10n.increaseFont)),
                PopupMenuItem(value: 'font_down', child: Text(l10n.decreaseFont)),
                PopupMenuItem(value: 'night_mode', child: Text(l10n.nightMode)),
              ],
            ),
          ],
        ),
        body: _currentAyahs.isEmpty
            ? Center(child: CircularProgressIndicator())
            : PageView.builder(
                controller: _pageController,
                itemCount: _currentAyahs.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentAyah = _currentAyahs[index].number;
                    _currentSurah = _currentAyahs[index].surahNumber;
                  });
                },
                itemBuilder: (context, index) {
                  final ayah = _currentAyahs[index];
                  return _buildAyahCard(ayah, settings, l10n);
                },
              ),
        bottomNavigationBar: _buildBottomBar(settings, l10n),
      ),
    );
  }

  Widget _buildAyahCard(Ayah ayah, AppSettings settings, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Ayah number
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${ayah.surahNumber}:${ayah.number}',
              style: FontService.latinTextStyle(
                settings: settings,
                fontSize: 14 * _fontScale,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Arabic text (Uthmanic)
          Directionality(
            textDirection: TextDirection.rtl,
            child: SelectableText(
              ayah.textUthmani.isNotEmpty ? ayah.textUthmani : ayah.text,
              style: FontService.quranTextStyle(
                settings: settings,
                fontSize: 28 * _fontScale,
                height: 2.5,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          const SizedBox(height: 16),

          // Transliteration
          if (_showTransliteration && ayah.textSimple.isNotEmpty) ...[
            Divider(color: Theme.of(context).colorScheme.outlineVariant),
            const SizedBox(height: 8),
            Text(
              ayah.textSimple,
              style: FontService.latinTextStyle(
                settings: settings,
                fontSize: 16 * _fontScale,
                fontStyle: FontStyle.italic,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
          ],

          // Translation
          if (_showTranslation) ...[
            Divider(color: Theme.of(context).colorScheme.outlineVariant),
            const SizedBox(height: 8),
            // Note: Would need translation data in the model
            Text(
              'Translation would appear here',
              style: FontService.latinTextStyle(
                settings: settings,
                fontSize: 16 * _fontScale,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomBar(AppSettings settings, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        border: Border(
          top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          IconButton(
            icon: const Icon(Icons.skip_previous),
            onPressed: _currentAyah > 1
                ? () => _pageController.previousPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    )
                : null,
            tooltip: l10n.previousAyah,
          ),
          Text(
            '$_currentAyah / ${_currentAyahs.length}',
            style: FontService.latinTextStyle(settings: settings, fontWeight: FontWeight.bold),
          ),
          IconButton(
            icon: const Icon(Icons.skip_next),
            onPressed: _currentAyah < _currentAyahs.length
                ? () => _pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    )
                : null,
            tooltip: l10n.nextAyah,
          ),
        ],
      ),
    );
  }
}
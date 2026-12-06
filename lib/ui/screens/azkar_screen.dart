import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:audioplayers/audioplayers.dart';
import '../../services/azkar_service.dart';
import '../../services/audio_service.dart';
import '../../services/font_service.dart';
import '../../models/app_settings.dart';
import '../../models/azkar_models.dart';
import '../../l10n/app_localizations.dart';

/// Azkar screen with morning, evening, sleep, and general azkar
class AzkarScreen extends StatefulWidget {
  const AzkarScreen({super.key});

  @override
  State<AzkarScreen> createState() => _AzkarScreenState();
}

class _AzkarScreenState extends State<AzkarScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final AudioPlayer _audioPlayer = AudioPlayer();
  final Map<String, int> _currentCounts = {};
  final Map<String, bool> _isPlaying = {};
  final AudioService _audioService = AudioService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    // Load from SharedPreferences
    // For now, initialize with zeros
    for (final category in AzkarCategory.values) {
      for (final azkar in AzkarService.getAzkarByCategory(category)) {
        _currentCounts[azkar.id] = 0;
      }
    }
    setState(() {});
  }

  void _incrementCount(String azkarId) {
    setState(() {
      _currentCounts[azkarId] = (_currentCounts[azkarId] ?? 0) + 1;
    });
    _saveProgress(azkarId);
    _playClickSound();
  }

  void _decrementCount(String azkarId) {
    setState(() {
      final current = _currentCounts[azkarId] ?? 0;
      if (current > 0) {
        _currentCounts[azkarId] = current - 1;
      }
    });
    _saveProgress(azkarId);
  }

  void _resetCount(String azkarId) {
    setState(() {
      _currentCounts[azkarId] = 0;
    });
    _saveProgress(azkarId);
  }

  Future<void> _saveProgress(String azkarId) async {
    // Save to SharedPreferences
  }

  Future<void> _playAzkarAudio(String audioUrl) async {
    if (_isPlaying[audioUrl] == true) {
      await _audioPlayer.pause();
      setState(() => _isPlaying[audioUrl] = false);
    } else {
      // Stop any currently playing
      await _audioPlayer.stop();
      for (final key in _isPlaying.keys) {
        _isPlaying[key] = false;
      }

      try {
        await _audioPlayer.play(AssetSource(audioUrl));
        setState(() => _isPlaying[audioUrl] = true);
      } catch (e) {
        // Try from audio service
        await _audioService.playAzkar(audioUrl);
        setState(() => _isPlaying[audioUrl] = true);
      }
    }
  }

  Future<void> _playClickSound() async {
    await _audioService.playTasbihClick();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final l10n = AppLocalizations.of(context)!;
    final isRTL = settings.languageCode == 'ur' || settings.languageCode == 'ar';

    final categories = [
      AzkarCategory.morning,
      AzkarCategory.evening,
      AzkarCategory.sleep,
      AzkarCategory.afterPrayer,
      AzkarCategory.general,
    ];

    final categoryLabels = categories.map((c) {
      switch (settings.languageCode) {
        case 'ur':
          return c == AzkarCategory.morning ? 'صبح' :
                 c == AzkarCategory.evening ? 'شام' :
                 c == AzkarCategory.sleep ? 'سونے' :
                 c == AzkarCategory.afterPrayer ? 'نماز بعد' : 'عام';
        case 'roman':
          return c == AzkarCategory.morning ? 'Subh' :
                 c == AzkarCategory.evening ? 'Sham' :
                 c == AzkarCategory.sleep ? 'Sone' :
                 c == AzkarCategory.afterPrayer ? 'Namaz Baad' : 'Aam';
        default:
          return c == AzkarCategory.morning ? 'Morning' :
                 c == AzkarCategory.evening ? 'Evening' :
                 c == AzkarCategory.sleep ? 'Sleep' :
                 c == AzkarCategory.afterPrayer ? 'After Prayer' : 'General';
      }
    }).toList();

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.azkar),
          bottom: TabBar(
            controller: _tabController,
            isScrollable: true,
            tabs: categoryLabels.map((label) => Tab(text: label)).toList(),
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: categories.map((category) {
            final azkarList = AzkarService.getAzkarByCategory(category);
            return _buildAzkarList(azkarList, settings, l10n);
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildAzkarList(List<AzkarItem> azkarList, AppSettings settings, AppLocalizations l10n) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: azkarList.length,
      itemBuilder: (context, index) {
        final azkar = azkarList[index];
        final currentCount = _currentCounts[azkar.id] ?? 0;
        final isComplete = currentCount >= azkar.count;
        final progress = azkar.count > 0 ? currentCount / azkar.count : 0.0;

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: isComplete ? 4 : 1,
          color: isComplete
              ? Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3)
              : null,
          child: ExpansionTile(
            initiallyExpanded: index == 0,
            leading: CircleAvatar(
              backgroundColor: isComplete
                  ? Colors.green
                  : Theme.of(context).colorScheme.primary,
              child: Text(
                '${azkar.count}',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
            title: Text(
              azkar.count > 1 ? '${azkar.count}x' : '',
              style: FontService.latinTextStyle(
                settings: settings,
                fontWeight: FontWeight.bold,
                color: isComplete ? Colors.green : null,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ArabicText(
                  text: azkar.arabic.length > 50
                      ? '${azkar.arabic.substring(0, 50)}...'
                      : azkar.arabic,
                  settings: settings,
                  fontSize: 16,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isComplete ? Colors.green : Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
            trailing: Text(
              '$currentCount / ${azkar.count}',
              style: FontService.latinTextStyle(
                settings: settings,
                fontWeight: FontWeight.bold,
                color: isComplete ? Colors.green : Theme.of(context).colorScheme.primary,
              ),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Arabic text
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ArabicText(
                            text: azkar.arabic,
                            settings: settings,
                            fontSize: 20,
                            height: 1.8,
                          ),
                          if (azkar.transliteration.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Text(
                              azkar.transliteration,
                              style: FontService.latinTextStyle(
                                settings: settings,
                                fontSize: 14,
                                fontStyle: FontStyle.italic,
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                          if (azkar.translation.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Text(
                              azkar.translation,
                              style: FontService.latinTextStyle(
                                settings: settings,
                                fontSize: 14,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Urdu translation
                    if (azkar.urdu.isNotEmpty) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.secondaryContainer,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: UrduText(
                          text: azkar.urdu,
                          settings: settings,
                          fontSize: 16,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Reference and benefits
                    if (azkar.reference.isNotEmpty) ...[
                      Row(
                        children: [
                          Icon(
                            Icons.menu_book,
                            size: 16,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            azkar.reference,
                            style: FontService.latinTextStyle(
                              settings: settings,
                              fontSize: 12,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ],

                    if (azkar.benefits != null && azkar.benefits!.isNotEmpty) ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.star,
                            size: 16,
                            color: Colors.amber,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              azkar.benefits!,
                              style: FontService.latinTextStyle(
                                settings: settings,
                                fontSize: 12,
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Counter controls
                    _buildCounterControls(azkar, currentCount, isComplete, settings, l10n),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCounterControls(AzkarItem azkar, int currentCount, bool isComplete, AppSettings settings, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          // Main counter display
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Decrement button
              IconButton(
                icon: const Icon(Icons.remove_circle_outline),
                iconSize: 36,
                onPressed: currentCount > 0 ? () => _decrementCount(azkar.id) : null,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),

              const SizedBox(width: 24),

              // Count display
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                decoration: BoxDecoration(
                  color: isComplete
                      ? Colors.green.withOpacity(0.2)
                      : Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isComplete ? Colors.green : Theme.of(context).colorScheme.primary,
                    width: 2,
                  ),
                ),
                child: Text(
                  '$currentCount',
                  style: FontService.latinTextStyle(
                    settings: settings,
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: isComplete ? Colors.green : Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                ),
              ),

              const SizedBox(width: 24),

              // Increment button
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                iconSize: 36,
                onPressed: currentCount < azkar.count * 2 ? () => _incrementCount(azkar.id) : null,
                color: Theme.of(context).colorScheme.primary,
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Action buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Reset button
              TextButton.icon(
                icon: const Icon(Icons.refresh),
                label: Text(l10n.reset),
                onPressed: () => _resetCount(azkar.id),
              ),

              // Audio button
              if (azkar.audioUrl != null && azkar.audioUrl!.isNotEmpty)
                TextButton.icon(
                  icon: Icon(_isPlaying[azkar.audioUrl!] == true ? Icons.pause_circle : Icons.play_circle),
                  label: Text(l10n.playAudio),
                  onPressed: () => _playAzkarAudio(azkar.audioUrl!),
                ),

              // Bookmark button
              TextButton.icon(
                icon: const Icon(Icons.bookmark_add),
                label: Text(l10n.bookmark),
                onPressed: () {
                  // Save bookmark
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Simple Azkar Card widget for home screen
class AzkarCard extends StatelessWidget {
  final AzkarItem azkar;
  final int currentCount;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final VoidCallback? onReset;

  const AzkarCard({
    super.key,
    required this.azkar,
    required this.currentCount,
    this.onIncrement,
    this.onDecrement,
    this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final isComplete = currentCount >= azkar.count;
    final progress = azkar.count > 0 ? currentCount / azkar.count : 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: isComplete ? Colors.green : Theme.of(context).colorScheme.primary,
                  radius: 20,
                  child: Text(
                    '${azkar.count}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimary,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        azkar.categoryNameEn,
                        style: FontService.latinTextStyle(
                          settings: settings,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      ArabicText(
                        text: azkar.arabic.length > 60
                            ? '${azkar.arabic.substring(0, 60)}...'
                            : azkar.arabic,
                        settings: settings,
                        fontSize: 14,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Text(
                  '$currentCount / ${azkar.count}',
                  style: FontService.latinTextStyle(
                    settings: settings,
                    fontWeight: FontWeight.bold,
                    color: isComplete ? Colors.green : Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
              valueColor: AlwaysStoppedAnimation<Color>(
                isComplete ? Colors.green : Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove),
                  onPressed: currentCount > 0 ? onDecrement : null,
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.add),
                  label: Text(isComplete ? '✓' : '+'),
                  onPressed: currentCount < azkar.count * 2 ? onIncrement : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isComplete ? Colors.green : Theme.of(context).colorScheme.primary,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: onReset,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
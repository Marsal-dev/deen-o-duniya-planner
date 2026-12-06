import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vibration/vibration.dart';
import '../../services/tasbih_service.dart';
import '../../services/audio_service.dart';
import '../../services/font_service.dart';
import '../../models/app_settings.dart';
import '../../models/tasbih_models.dart';
import '../../l10n/app_localizations.dart';

/// Tasbih/Dhikr counter screen with multiple counters
class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen> with TickerProviderStateMixin {
  List<TasbihCounter> _counters = [];
  final AudioService _audioService = AudioService();
  bool _isLoading = true;
  int _selectedIndex = 0;
  late AnimationController _tapAnimationController;
  late Animation<double> _tapAnimation;

  @override
  void initState() {
    super.initState();
    _tapAnimationController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    _tapAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _tapAnimationController, curve: Curves.easeInOut),
    );
    _loadCounters();
    _audioService.initialize();
  }

  Future<void> _loadCounters() async {
    final counters = await TasbihService.loadCounters();
    setState(() {
      _counters = counters;
      _isLoading = false;
    });
  }

  Future<void> _incrementCounter(TasbihCounter counter) async {
    _tapAnimationController.forward().then((_) => _tapAnimationController.reverse());

    final updated = await TasbihService.updateCounter(counter.id, increment: 1);
    if (updated != null) {
      setState(() {
        final index = _counters.indexWhere((c) => c.id == counter.id);
        if (index != -1) _counters[index] = updated;
      });

      // Play sound and vibration
      if (TasbihService.soundEnabled && counter.soundEnabled) {
        if (updated.isTargetReached && updated.currentCount == counter.target) {
          await _audioService.playTasbihComplete();
        } else {
          await _audioService.playTasbihClick();
        }
      }

      if (TasbihService.hapticEnabled) {
        await _audioService.playTasbihVibration(counter.vibrationPattern);
      }
    }
  }

  Future<void> _decrementCounter(TasbihCounter counter) async {
    final updated = await TasbihService.updateCounter(counter.id, decrement: 1);
    if (updated != null) {
      setState(() {
        final index = _counters.indexWhere((c) => c.id == counter.id);
        if (index != -1) _counters[index] = updated;
      });
    }
  }

  Future<void> _resetCounter(TasbihCounter counter) async {
    final updated = await TasbihService.updateCounter(counter.id, reset: true);
    if (updated != null) {
      setState(() {
        final index = _counters.indexWhere((c) => c.id == counter.id);
        if (index != -1) _counters[index] = updated;
      });
    }
  }

  Future<void> _showAddCounterDialog() async {
    final nameController = TextEditingController();
    final arabicController = TextEditingController();
    final urduController = TextEditingController();
    final transliterationController = TextEditingController();
    int target = 33;
    int vibrationPattern = 1;
    bool soundEnabled = true;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(AppLocalizations.of(context)!.addNewCounter),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(labelText: AppLocalizations.of(context)!.name),
                ),
                TextField(
                  controller: arabicController,
                  decoration: InputDecoration(labelText: AppLocalizations.of(context)!.arabicText),
                ),
                TextField(
                  controller: urduController,
                  decoration: InputDecoration(labelText: AppLocalizations.of(context)!.urduTranslation),
                ),
                TextField(
                  controller: transliterationController,
                  decoration: InputDecoration(labelText: AppLocalizations.of(context)!.transliteration),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Text(AppLocalizations.of(context)!.target),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        initialValue: target.toString(),
                        keyboardType: TextInputType.number,
                        onChanged: (v) => target = int.tryParse(v) ?? 33,
                        decoration: const InputDecoration(border: OutlineInputBorder()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<int>(
                  value: vibrationPattern,
                  decoration: InputDecoration(labelText: AppLocalizations.of(context)!.vibration),
                  items: [
                    DropdownMenuItem(value: 0, child: Text(AppLocalizations.of(context)!.none)),
                    DropdownMenuItem(value: 1, child: Text(AppLocalizations.of(context)!.light)),
                    DropdownMenuItem(value: 2, child: Text(AppLocalizations.of(context)!.medium)),
                    DropdownMenuItem(value: 3, child: Text(AppLocalizations.of(context)!.heavy)),
                  ],
                  onChanged: (v) => setState(() => vibrationPattern = v ?? 1),
                ),
                SwitchListTile(
                  title: Text(AppLocalizations.of(context)!.sound),
                  value: soundEnabled,
                  onChanged: (v) => setState(() => soundEnabled = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppLocalizations.of(context)!.cancel),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isEmpty || arabicController.text.isEmpty) return;

                final newCounter = await TasbihService.createCustomCounter(
                  name: nameController.text,
                  arabic: arabicController.text,
                  urdu: urduController.text,
                  transliteration: transliterationController.text,
                  target: target,
                  vibrationPattern: vibrationPattern,
                  soundEnabled: soundEnabled,
                );

                setState(() {
                  _counters.add(newCounter);
                });

                Navigator.pop(context);
              },
              child: Text(AppLocalizations.of(context)!.add),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showCounterSettings(TasbihCounter counter) async {
    // Show settings dialog for counter
    if (!counter.isDefault) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(AppLocalizations.of(context)!.deleteCounter),
          content: Text(AppLocalizations.of(context)!.deleteCounterConfirmation),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(AppLocalizations.of(context)!.cancel),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: Text(AppLocalizations.of(context)!.delete),
            ),
          ],
        ),
      );

      if (confirmed == true) {
        await TasbihService.deleteCounter(counter.id);
        setState(() {
          _counters.removeWhere((c) => c.id == counter.id);
        });
      }
    }
  }

  @override
  void dispose() {
    _tapAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final l10n = AppLocalizations.of(context)!;
    final isRTL = settings.languageCode == 'ur' || settings.languageCode == 'ar';

    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.tasbih),
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: _showAddCounterDialog,
              tooltip: l10n.addNewCounter,
            ),
            IconButton(
              icon: const Icon(Icons.settings),
              onPressed: () => _showSettingsDialog(),
              tooltip: l10n.settings,
            ),
          ],
        ),
        body: _counters.isEmpty
            ? _buildEmptyState(settings, l10n)
            : Column(
                children: [
                  // Counter selector tabs
                  if (_counters.length > 1)
                    SizedBox(
                      height: 50,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: _counters.length,
                        itemBuilder: (context, index) {
                          final counter = _counters[index];
                          final isSelected = _selectedIndex == index;
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: FilterChip(
                              label: Text(counter.name),
                              selected: isSelected,
                              onSelected: (selected) {
                                if (selected) setState(() => _selectedIndex = index);
                              },
                              selectedColor: Theme.of(context).colorScheme.primaryContainer,
                              checkmarkColor: Theme.of(context).colorScheme.primary,
                            ),
                          );
                        },
                      ),
                    ),

                  // Main counter display
                  Expanded(
                    child: PageView.builder(
                      onPageChanged: (index) => setState(() => _selectedIndex = index),
                      itemCount: _counters.length,
                      itemBuilder: (context, index) {
                        return _buildCounterView(_counters[index], settings, l10n);
                      },
                    ),
                  ),

                  // Quick actions
                  _buildQuickActions(settings, l10n),
                ],
              ),
      ),
    );
  }

  Widget _buildEmptyState(AppSettings settings, AppLocalizations l10n) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.spa,
            size: 80,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            l10n.noCountersYet,
            style: FontService.latinTextStyle(
              settings: settings,
              fontSize: 18,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.addFirstCounter,
            style: FontService.latinTextStyle(
              settings: settings,
              fontSize: 14,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            icon: const Icon(Icons.add),
            label: Text(l10n.addNewCounter),
            onPressed: _showAddCounterDialog,
          ),
        ],
      ),
    );
  }

  Widget _buildCounterView(TasbihCounter counter, AppSettings settings, AppLocalizations l10n) {
    final isTargetReached = counter.isTargetReached;
    final progress = counter.progress;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Arabic text
          ScaleTransition(
            scale: _tapAnimation,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: isTargetReached
                    ? Colors.green.withOpacity(0.1)
                    : Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isTargetReached ? Colors.green : Theme.of(context).colorScheme.outlineVariant,
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  // Dhikr name
                  Text(
                    counter.name,
                    style: FontService.latinTextStyle(
                      settings: settings,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: isTargetReached ? Colors.green : Theme.of(context).colorScheme.primary,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Arabic text
                  ArabicText(
                    text: counter.arabic,
                    settings: settings,
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    height: 1.5,
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 8),

                  // Transliteration
                  if (counter.transliteration.isNotEmpty)
                    Text(
                      counter.transliteration,
                      style: FontService.latinTextStyle(
                        settings: settings,
                        fontSize: 16,
                        fontStyle: FontStyle.italic,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),

                  const SizedBox(height: 8),

                  // Urdu translation
                  if (counter.urdu.isNotEmpty)
                    UrduText(
                      text: counter.urdu,
                      settings: settings,
                      fontSize: 16,
                      textAlign: TextAlign.center,
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 32),

          // Main counter
          ScaleTransition(
            scale: _tapAnimation,
            child: GestureDetector(
              onTap: () => _incrementCounter(counter),
              onLongPress: () => _resetCounter(counter),
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: isTargetReached
                        ? [Colors.green.shade400, Colors.green.shade700]
                        : [
                            Theme.of(context).colorScheme.primary,
                            Theme.of(context).colorScheme.primaryContainer,
                          ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: isTargetReached
                          ? Colors.green.withOpacity(0.4)
                          : Theme.of(context).colorScheme.primary.withOpacity(0.4),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${counter.currentCount}',
                        style: FontService.latinTextStyle(
                          settings: settings,
                          fontSize: 64,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        '/ ${counter.target}',
                        style: FontService.latinTextStyle(
                          settings: settings,
                          fontSize: 18,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Progress indicator
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.progress,
                    style: FontService.latinTextStyle(settings: settings, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${(progress * 100).toInt()}%',
                    style: FontService.latinTextStyle(
                      settings: settings,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: progress,
                minHeight: 12,
                borderRadius: BorderRadius.circular(6),
                backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(
                  isTargetReached ? Colors.green : Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Control buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Decrement
              IconButton.filled(
                icon: const Icon(Icons.remove),
                iconSize: 28,
                onPressed: counter.currentCount > 0 ? () => _decrementCounter(counter) : null,
                tooltip: l10n.decrement,
              ),

              // Reset
              IconButton.filled(
                icon: const Icon(Icons.refresh),
                iconSize: 28,
                onPressed: () => _resetCounter(counter),
                tooltip: l10n.reset,
              ),

              // Settings (for custom counters)
              if (!counter.isDefault)
                IconButton.filled(
                  icon: const Icon(Icons.settings),
                  iconSize: 28,
                  onPressed: () => _showCounterSettings(counter),
                  tooltip: l10n.settings,
                ),
            ],
          ),

          const SizedBox(height: 16),

          // Target reached message
          if (isTargetReached)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.check_circle, color: Colors.green),
                  const SizedBox(width: 8),
                  Text(
                    l10n.targetReached,
                    style: FontService.latinTextStyle(
                      settings: settings,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(AppSettings settings, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        border: Border(
          top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Stats
          TextButton.icon(
            icon: const Icon(Icons.bar_chart),
            label: Text(l10n.statistics),
            onPressed: () => _showStatsDialog(),
          ),

          // Reset all
          TextButton.icon(
            icon: const Icon(Icons.refresh),
            label: Text(l10n.resetAll),
            onPressed: () => _showResetAllDialog(),
            style: TextButton.styleFrom(foregroundColor: Colors.orange),
          ),

          // Export
          TextButton.icon(
            icon: const Icon(Icons.download),
            label: Text(l10n.exportData),
            onPressed: () => _exportData(),
          ),
        ],
      ),
    );
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.tasbihSettings),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SwitchListTile(
              title: Text(AppLocalizations.of(context)!.hapticFeedback),
              value: TasbihService.hapticEnabled,
              onChanged: (v) => TasbihService.saveSettings(hapticEnabled: v),
            ),
            SwitchListTile(
              title: Text(AppLocalizations.of(context)!.sound),
              value: TasbihService.soundEnabled,
              onChanged: (v) => TasbihService.saveSettings(soundEnabled: v),
            ),
            SwitchListTile(
              title: Text(AppLocalizations.of(context)!.keepScreenOn),
              value: TasbihService.keepScreenOn,
              onChanged: (v) => TasbihService.saveSettings(keepScreenOn: v),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.close),
          ),
        ],
      ),
    );
  }

  void _showStatsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.statistics),
        content: FutureBuilder<int>(
          future: TasbihService.getTotalDhikrCount(),
          builder: (context, snapshot) {
            return FutureBuilder<int>(
              future: TasbihService.getStreak(),
              builder: (context, streakSnapshot) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ListTile(
                      leading: const Icon(Icons.countertops),
                      title: Text(AppLocalizations.of(context)!.totalDhikr),
                      trailing: Text(
                        '${snapshot.data ?? 0}',
                        style: FontService.latinTextStyle(
                          settings: context.watch<AppSettings>(),
                          fontWeight: FontWeight.bold,
                          fontSize: 24,
                        ),
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.local_fire_department),
                      title: Text(AppLocalizations.of(context)!.streak),
                      trailing: Text(
                        '${streakSnapshot.data ?? 0} ${AppLocalizations.of(context)!.days}',
                        style: FontService.latinTextStyle(
                          settings: context.watch<AppSettings>(),
                          fontWeight: FontWeight.bold,
                          fontSize: 24,
                          color: Colors.orange,
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.close),
          ),
        ],
      ),
    );
  }

  void _showResetAllDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(AppLocalizations.of(context)!.resetAllCounters),
        content: Text(AppLocalizations.of(context)!.resetAllConfirmation),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppLocalizations.of(context)!.cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              for (final counter in _counters) {
                await TasbihService.updateCounter(counter.id, reset: true);
              }
              setState(() {
                for (final counter in _counters) {
                  counter.reset();
                }
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text(AppLocalizations.of(context)!.reset),
          ),
        ],
      ),
    );
  }

  Future<void> _exportData() async {
    final data = await TasbihService.exportData();
    // Show export success or share
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.dataExported)),
      );
    }
  }
}

/// Simple Tasbih Counter Widget for home screen
class TasbihCounterWidget extends StatelessWidget {
  final TasbihCounter counter;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const TasbihCounterWidget({
    super.key,
    required this.counter,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final isTargetReached = counter.isTargetReached;
    final progress = counter.progress;

    return Card(
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: isTargetReached ? Colors.green : Theme.of(context).colorScheme.primary,
                    radius: 20,
                    child: Text(
                      '${counter.target}',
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
                          counter.name,
                          style: FontService.latinTextStyle(
                            settings: settings,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        ArabicText(
                          text: counter.arabic,
                          settings: settings,
                          fontSize: 14,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${counter.currentCount} / ${counter.target}',
                    style: FontService.latinTextStyle(
                      settings: settings,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: isTargetReached ? Colors.green : Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  Text(
                    '${(progress * 100).toInt()}%',
                    style: FontService.latinTextStyle(
                      settings: settings,
                      fontSize: 14,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: progress,
                backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                valueColor: AlwaysStoppedAnimation<Color>(
                  isTargetReached ? Colors.green : Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
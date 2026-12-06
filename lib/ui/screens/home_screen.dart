import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:deen_o_duniya_planner/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import '../../models/app_settings.dart';
import '../../models/routine.dart';
import '../../services/storage_service.dart';
import '../../services/notification_service.dart';
import '../../services/alarm_service.dart';
import '../../utils/constants.dart';
import '../widgets/prayer_times_card.dart';
import '../widgets/today_routine_card.dart';
import '../widgets/islamic_date_card.dart';
import '../widgets/quick_actions.dart';
import '../widgets/daily_ayah_hadith.dart';
import '../widgets/islamic_background.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  late PageController _pageController;
  DailyRoutine? _todayRoutine;
  Map<String, DateTime> _todayPrayerTimes = {};

  final List<Widget> _screens = [
    const _HomeTab(),
    const _RoutineTab(),
    const _PrayerTab(),
    const _IbadatTab(),
    const _MoreTab(),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _loadTodayData();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _loadTodayData() async {
    final storage = StorageService.instance;
    final settings = context.read<AppSettings>();

    final today = DateTime.now();
    final routine = await storage.getDailyRoutine(today);

    setState(() {
      _todayRoutine = routine;
    });

    // Load prayer times (placeholder - will be implemented in Phase 2)
    _todayPrayerTimes = _getMockPrayerTimes(today, settings);
  }

  Map<String, DateTime> _getMockPrayerTimes(DateTime date, AppSettings settings) {
    // Mock prayer times for now - will be replaced with actual calculation in Phase 2
    final base = DateTime(date.year, date.month, date.day);
    return {
      'Fajr': base.add(const Duration(hours: 5, minutes: 30)),
      'Sunrise': base.add(const Duration(hours: 6, minutes: 45)),
      'Dhuhr': base.add(const Duration(hours: 12, minutes: 30)),
      'Asr': base.add(const Duration(hours: 15, minutes: 45)),
      'Maghrib': base.add(const Duration(hours: 18, minutes: 30)),
      'Isha': base.add(const Duration(hours: 20, minutes: 0)),
    };
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final l10n = AppLocalizations.of(context)!;
    final isRTL = settings.locale.languageCode == 'ur';

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: IslamicBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: PageView(
            controller: _pageController,
            onPageChanged: (index) => setState(() => _currentIndex = index),
            children: _screens,
            physics: const NeverScrollableScrollPhysics(),
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 20,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() => _currentIndex = index);
            _pageController.animateToPage(
              index,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          },
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home),
              label: l10n.home,
            ),
            NavigationDestination(
              icon: const Icon(Icons.schedule_outlined),
              selectedIcon: const Icon(Icons.schedule),
              label: l10n.routine,
            ),
            NavigationDestination(
              icon: const Icon(Icons.mosque_outlined),
              selectedIcon: const Icon(Icons.mosque),
              label: l10n.prayers,
            ),
            NavigationDestination(
              icon: const Icon(Icons.favorite_outline),
              selectedIcon: const Icon(Icons.favorite),
              label: l10n.ibadat,
            ),
            NavigationDestination(
              icon: const Icon(Icons.menu_outlined),
              selectedIcon: const Icon(Icons.menu),
              label: l10n.more,
            ),
          ],
        ),
      ),
    ),
  ),
);
  }
}

// Home Tab - Main Dashboard
class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final l10n = AppLocalizations.of(context)!;
    final storage = StorageService.instance;

    return FutureBuilder<DailyRoutine?>(
      future: storage.getDailyRoutine(DateTime.now()),
      builder: (context, routineSnapshot) {
        final routine = routineSnapshot.data;
        final prayerTimes = _getMockPrayerTimes(DateTime.now(), settings);

        return CustomScrollView(
          slivers: [
            SliverAppBar(
              floating: true,
              snap: true,
              backgroundColor: Colors.transparent,
              elevation: 0,
              flexibleSpace: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Theme.of(context).primaryColor.withValues(alpha: 0.1),
                      Theme.of(context).colorScheme.secondary.withValues(alpha: 0.05),
                    ],
                  ),
                ),
              ),
              title: ShaderMask(
                shaderCallback: (bounds) => LinearGradient(
                  colors: [
                    Theme.of(context).primaryColor,
                    Theme.of(context).colorScheme.secondary,
                  ],
                ).createShader(bounds),
                child: Text(
                  l10n.appTitle,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
              actions: [
                IslamicCard3D(
                  margin: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
                  padding: const EdgeInsets.all(10),
                  elevation: 4,
                  onTap: () => Navigator.pushNamed(context, AppRoutes.settings),
                  child: Icon(
                    Icons.settings_outlined,
                    color: Theme.of(context).primaryColor,
                    size: 24,
                  ),
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: Column(
                children: [
                  // Islamic Date Card with 3D effect
                  IslamicCard3D(
                    margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: IslamicDateCard(settings: settings),
                  ),
                  // Prayer Times Card with 3D effect
                  IslamicCard3D(
                    margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    padding: EdgeInsets.zero,
                    child: PrayerTimesCard(
                      prayerTimes: prayerTimes,
                      settings: settings,
                    ),
                  ),
                  // Today's Routine with 3D effect
                  IslamicCard3D(
                    margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    padding: EdgeInsets.zero,
                    child: TodayRoutineCard(
                      routine: routine,
                      prayerTimes: prayerTimes,
                      settings: settings,
                    ),
                  ),
                  // Daily Ayah/Hadith with 3D effect
                  IslamicCard3D(
                    margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    padding: EdgeInsets.zero,
                    child: const DailyAyahHadith(),
                  ),
                  // Quick Actions with 3D effect
                  IslamicCard3D(
                    margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    padding: EdgeInsets.zero,
                    child: const QuickActions(),
                  ),
                  const SizedBox(height: 100), // Space for bottom nav
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Map<String, DateTime> _getMockPrayerTimes(DateTime date, AppSettings settings) {
    final base = DateTime(date.year, date.month, date.day);
    return {
      'Fajr': base.add(const Duration(hours: 5, minutes: 30)),
      'Sunrise': base.add(const Duration(hours: 6, minutes: 45)),
      'Dhuhr': base.add(const Duration(hours: 12, minutes: 30)),
      'Asr': base.add(const Duration(hours: 15, minutes: 45)),
      'Maghrib': base.add(const Duration(hours: 18, minutes: 30)),
      'Isha': base.add(const Duration(hours: 20, minutes: 0)),
    };
  }
}

// Routine Tab
class _RoutineTab extends StatelessWidget {
  const _RoutineTab();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return IslamicBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(l10n.routine),
          actions: [
            IslamicCard3D(
              margin: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
              padding: const EdgeInsets.all(10),
              elevation: 4,
              onTap: () => Navigator.pushNamed(context, AppRoutes.routinePlanner),
              child: Icon(
                Icons.add,
                color: Theme.of(context).primaryColor,
                size: 24,
              ),
            ),
          ],
        ),
        body: _RoutineList(),
        floatingActionButton: IslamicFAB3D(
          onPressed: () => Navigator.pushNamed(context, AppRoutes.routinePlanner),
          icon: Icons.add,
          label: l10n.newRoutine,
          isExtended: true,
        ),
      ),
    );
  }
}

class _RoutineList extends StatefulWidget {
  @override
  State<_RoutineList> createState() => _RoutineListState();
}

class _RoutineListState extends State<_RoutineList> {
  final storage = StorageService.instance;
  List<DailyRoutine> _routines = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadRoutines();
  }

  Future<void> _loadRoutines() async {
    final end = DateTime.now();
    final start = end.subtract(const Duration(days: 30));
    final routines = await storage.getDailyRoutinesForRange(start, end);
    setState(() {
      _routines = routines.reversed.toList(); // Most recent first
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_routines.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.schedule_outlined, size: 64, color: Theme.of(context).hintColor),
            const SizedBox(height: 16),
            Text(l10n.noRoutinesYet, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(l10n.createFirstRoutine, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.routinePlanner),
              icon: const Icon(Icons.add),
              label: Text(l10n.newRoutine),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _routines.length,
      itemBuilder: (context, index) {
        final routine = _routines[index];
        return _RoutineListItem(routine: routine);
      },
    );
  }
}

class _RoutineListItem extends StatelessWidget {
  final DailyRoutine routine;

  const _RoutineListItem({required this.routine});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = context.watch<AppSettings>();
    final completed = routine.tasks.where((t) => t.status == TaskStatus.done).length;
    final total = routine.tasks.length;
    final progress = total > 0 ? completed / total : 0.0;

    return Card(
      child: InkWell(
        onTap: () {
          // Navigate to routine detail
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    _formatDate(routine.date, settings),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  _RoutineTypeChip(type: routine.routineType),
                ],
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: progress,
                backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
                valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
              ),
              const SizedBox(height: 8),
              Text(
                '$completed / $total ${l10n.tasksCompleted}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: routine.tasks.take(3).map((task) {
                  return Chip(
                    label: Text(
                      task.getTitle(settings.languageCode),
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    avatar: _getStatusIcon(task.status),
                    backgroundColor: _getStatusColor(task.status, context),
                    side: BorderSide.none,
                  );
                }).toList(),
              ),
              if (routine.tasks.length > 3) ...[
                const SizedBox(height: 8),
                Text(
                  '+${routine.tasks.length - 3} ${l10n.moreTasks}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).hintColor,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date, AppSettings settings) {
    // Simplified - will use proper localization in Phase 2
    return '${date.day}/${date.month}/${date.year}';
  }

  Widget _getStatusIcon(TaskStatus status) {
    switch (status) {
      case TaskStatus.done:
        return const Icon(Icons.check_circle, color: Colors.green, size: 16);
      case TaskStatus.skipped:
        return const Icon(Icons.cancel, color: Colors.red, size: 16);
      case TaskStatus.later:
        return const Icon(Icons.schedule, color: Colors.orange, size: 16);
      default:
        return const Icon(Icons.circle_outlined, color: Colors.grey, size: 16);
    }
  }

  Color _getStatusColor(TaskStatus status, BuildContext context) {
    switch (status) {
      case TaskStatus.done:
        return Colors.green.withValues(alpha: 0.1);
      case TaskStatus.skipped:
        return Colors.red.withValues(alpha: 0.1);
      case TaskStatus.later:
        return Colors.orange.withValues(alpha: 0.1);
      default:
        return Theme.of(context).colorScheme.surfaceVariant;
    }
  }
}

class _RoutineTypeChip extends StatelessWidget {
  final RoutineType type;

  const _RoutineTypeChip({required this.type});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String label;
    Color color;

    switch (type) {
      case RoutineType.continueYesterday:
        label = l10n.continuedYesterday;
        color = Colors.blue;
        break;
      case RoutineType.weekdayTemplate:
        label = l10n.weekdayTemplate;
        color = Colors.purple;
        break;
      default:
        label = l10n.newRoutine;
        color = Colors.green;
    }

    return Chip(
      label: Text(label, style: const TextStyle(fontSize: 10, color: Colors.white)),
      backgroundColor: color,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    );
  }
}

// Prayer Tab - Full Implementation
class _PrayerTab extends StatelessWidget {
  const _PrayerTab();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = context.watch<AppSettings>();

    return IslamicBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(l10n.prayers),
          actions: [
            IslamicCard3D(
              margin: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
              padding: const EdgeInsets.all(10),
              elevation: 4,
              onTap: () => Navigator.pushNamed(context, AppRoutes.prayerTimes),
              child: Icon(
                Icons.tune,
                color: Theme.of(context).primaryColor,
                size: 24,
              ),
            ),
          ],
        ),
        body: _PrayerTimesView(),
      ),
    );
  }
}

class _PrayerTimesView extends StatefulWidget {
  @override
  State<_PrayerTimesView> createState() => _PrayerTimesViewState();
}

class _PrayerTimesViewState extends State<_PrayerTimesView> {
  Map<String, DateTime> _prayerTimes = {};
  String _nextPrayer = '';
  Duration _timeUntilNext = Duration.zero;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _loadPrayerTimes();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateCountdown());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _loadPrayerTimes() {
    final settings = context.read<AppSettings>();
    final now = DateTime.now();
    final base = DateTime(now.year, now.month, now.day);

    // These would be calculated using the prayer calculation library in Phase 2
    // For now, using mock times
    _prayerTimes = {
      'Fajr': base.add(const Duration(hours: 5, minutes: 15)),
      'Sunrise': base.add(const Duration(hours: 6, minutes: 35)),
      'Dhuhr': base.add(const Duration(hours: 12, minutes: 20)),
      'Asr': base.add(const Duration(hours: 15, minutes: 40)),
      'Maghrib': base.add(const Duration(hours: 18, minutes: 15)),
      'Isha': base.add(const Duration(hours: 19, minutes: 45)),
    };

    _updateCountdown();
    setState(() {});
  }

  void _updateCountdown() {
    final now = DateTime.now();
    final sortedPrayers = _prayerTimes.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));

    String? nextPrayer;
    DateTime? nextTime;

    for (final prayer in sortedPrayers) {
      if (prayer.value.isAfter(now)) {
        nextPrayer = prayer.key;
        nextTime = prayer.value;
        break;
      }
    }

    if (nextPrayer == null) {
      nextPrayer = 'Fajr';
      nextTime = _prayerTimes['Fajr']!.add(const Duration(days: 1));
    }

    if (mounted) {
      setState(() {
        _nextPrayer = nextPrayer!;
        _timeUntilNext = nextTime!.difference(now);
        if (_timeUntilNext.isNegative) _timeUntilNext = Duration.zero;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final l10n = AppLocalizations.of(context)!;
    final isRTL = settings.locale.languageCode == 'ur';
    final prayerNames = _getPrayerNames(settings.languageCode);
    final now = DateTime.now();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            children: [
              // Next Prayer Countdown Card
              IslamicCard3D(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                padding: const EdgeInsets.all(24),
                child: _NextPrayerCountdownCard(
                  nextPrayer: _nextPrayer,
                  prayerName: prayerNames[AppConstants.prayerNamesEn.indexOf(_nextPrayer)] ?? _nextPrayer,
                  timeUntilNext: _timeUntilNext,
                  settings: settings,
                ),
              ),
              // Prayer Times Grid
              IslamicCard3D(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.mosque, color: Theme.of(context).primaryColor, size: 24),
                        const SizedBox(width: 8),
                        Text(
                          l10n.prayerTimes,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _PrayerTimesGrid(
                      prayerTimes: _prayerTimes,
                      prayerNames: prayerNames,
                      now: now,
                      settings: settings,
                    ),
                  ],
                ),
              ),
              // Qibla Direction Card
              IslamicCard3D(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                padding: const EdgeInsets.all(20),
                child: _QiblaDirectionCard(settings: settings),
              ),
              // Sunnah Prayers Card
              IslamicCard3D(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                padding: const EdgeInsets.all(20),
                child: _SunnahPrayersCard(settings: settings),
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<String> _getPrayerNames(String languageCode) {
    switch (languageCode) {
      case 'ur':
        return AppConstants.prayerNamesUrdu;
      case 'roman':
        return AppConstants.prayerNamesRoman;
      default:
        return AppConstants.prayerNamesEn;
    }
  }
}

class _NextPrayerCountdownCard extends StatelessWidget {
  final String nextPrayer;
  final String prayerName;
  final Duration timeUntilNext;
  final AppSettings settings;

  const _NextPrayerCountdownCard({
    required this.nextPrayer,
    required this.prayerName,
    required this.timeUntilNext,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hours = timeUntilNext.inHours.toString().padLeft(2, '0');
    final minutes = (timeUntilNext.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (timeUntilNext.inSeconds % 60).toString().padLeft(2, '0');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [
            theme.primaryColor.withValues(alpha: 0.15),
            theme.colorScheme.secondary.withValues(alpha: 0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(
          color: theme.primaryColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            AppLocalizations.of(context)!.nextPrayer,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.primaryColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            prayerName,
            style: theme.textTheme.displayMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: theme.primaryColor,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _TimeBox(value: hours, label: settings.languageCode == 'ur' ? 'ساعہ' : 'Hr'),
              const SizedBox(width: 8),
              _TimeBox(value: minutes, label: settings.languageCode == 'ur' ? 'منٹ' : 'Min'),
              const SizedBox(width: 8),
              _TimeBox(value: seconds, label: settings.languageCode == 'ur' ? 'سیکنڈ' : 'Sec'),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimeBox extends StatelessWidget {
  final String value;
  final String label;

  const _TimeBox({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.primaryColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: theme.primaryColor.withValues(alpha: 0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: Colors.white,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrayerTimesGrid extends StatelessWidget {
  final Map<String, DateTime> prayerTimes;
  final List<String> prayerNames;
  final DateTime now;
  final AppSettings settings;

  const _PrayerTimesGrid({
    required this.prayerTimes,
    required this.prayerNames,
    required this.now,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sortedPrayers = prayerTimes.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));

    String? currentPrayer;
    String? nextPrayer;

    for (int i = 0; i < sortedPrayers.length; i++) {
      if (sortedPrayers[i].value.isAfter(now)) {
        nextPrayer = sortedPrayers[i].key;
        if (i > 0) currentPrayer = sortedPrayers[i - 1].key;
        break;
      }
    }
    if (nextPrayer == null) {
      nextPrayer = 'Fajr';
      currentPrayer = 'Isha';
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 600 ? 6 : 3;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: 1.3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: prayerNames.length,
          itemBuilder: (context, index) {
            final prayerKey = AppConstants.prayerNamesEn[index];
            final prayerName = prayerNames[index];
            final time = prayerTimes[prayerKey]!;
            final isCurrent = prayerKey == currentPrayer;
            final isNext = prayerKey == nextPrayer;
            final isPassed = time.isBefore(now);

            return IslamicCard3D(
              padding: const EdgeInsets.all(16),
              elevation: isCurrent || isNext ? 12 : 6,
              onTap: () => _showPrayerDetails(context, prayerKey, prayerName, time),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    prayerName,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isCurrent || isNext
                          ? (isCurrent ? theme.primaryColor : theme.colorScheme.secondary)
                          : (isPassed ? theme.hintColor : theme.colorScheme.onSurface),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _formatTime(time),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isCurrent || isNext
                          ? (isCurrent ? theme.primaryColor : theme.colorScheme.secondary)
                          : (isPassed ? theme.hintColor : theme.colorScheme.onSurface),
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (isCurrent || isNext) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: isCurrent ? theme.primaryColor : theme.colorScheme.secondary,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        isCurrent
                            ? AppLocalizations.of(context)!.currentPrayer
                            : AppLocalizations.of(context)!.nextPrayer,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: isCurrent ? Colors.white : Colors.black,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);

    if (settings.languageCode == 'ur') {
      return '${displayHour}:$minute ${period == 'AM' ? 'ص' : 'م'}';
    }
    return '$displayHour:$minute $period';
  }

  void _showPrayerDetails(BuildContext context, String key, String name, DateTime time) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _PrayerDetailSheet(
        prayerName: name,
        prayerTime: time,
        prayerKey: key,
        settings: settings,
      ),
    );
  }
}

class _PrayerDetailSheet extends StatelessWidget {
  final String prayerName;
  final DateTime prayerTime;
  final String prayerKey;
  final AppSettings settings;

  const _PrayerDetailSheet({
    required this.prayerName,
    required this.prayerTime,
    required this.prayerKey,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.5 : 0.2),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.dividerColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            prayerName,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: theme.primaryColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _formatTime(prayerTime),
            style: theme.textTheme.displaySmall?.copyWith(
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 24),
          _PrayerDetailRow(
            icon: Icons.access_time,
            label: l10n.timeRemaining,
            value: _getTimeRemaining(prayerTime),
          ),
          _PrayerDetailRow(
            icon: Icons.mosque,
            label: l10n.prayerType,
            value: _getPrayerType(prayerKey),
          ),
          _PrayerDetailRow(
            icon: Icons.info_outline,
            label: l10n.rakats,
            value: _getRakats(prayerKey),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                  label: Text(l10n.close),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    // Set reminder for this prayer
                  },
                  icon: const Icon(Icons.alarm_add),
                  label: Text(l10n.setReminder),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
          MediaQuery.of(context).viewInsets.bottom > 0
              ? const SizedBox()
              : SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);

    if (settings.languageCode == 'ur') {
      return '${displayHour}:$minute ${period == 'AM' ? 'ص' : 'م'}';
    }
    return '$displayHour:$minute $period';
  }

  String _getTimeRemaining(DateTime prayerTime) {
    final diff = prayerTime.difference(DateTime.now());
    if (diff.isNegative) return 'Passed';
    final h = diff.inHours;
    final m = diff.inMinutes % 60;
    if (settings.languageCode == 'ur') {
      return '$h گھنٹے $m منٹ';
    }
    return '$h hr $m min';
  }

  String _getPrayerType(String key) {
    switch (key) {
      case 'Fajr':
        return 'Farz (2) + Sunnah (2)';
      case 'Dhuhr':
        return 'Farz (4) + Sunnah (4+2)';
      case 'Asr':
        return 'Farz (4) + Sunnah (4)';
      case 'Maghrib':
        return 'Farz (3) + Sunnah (2)';
      case 'Isha':
        return 'Farz (4) + Sunnah (2) + Witr (3)';
      default:
        return '';
    }
  }

  String _getRakats(String key) {
    switch (key) {
      case 'Fajr':
        return '4 (2 Farz + 2 Sunnah)';
      case 'Dhuhr':
        return '12 (4 Farz + 6 Sunnah + 2 Nafl)';
      case 'Asr':
        return '8 (4 Farz + 4 Sunnah)';
      case 'Maghrib':
        return '7 (3 Farz + 2 Sunnah + 2 Nafl)';
      case 'Isha':
        return '17 (4 Farz + 2 Sunnah + 3 Witr + 8 Nafl)';
      default:
        return '';
    }
  }
}

class _PrayerDetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _PrayerDetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: theme.primaryColor, size: 22),
          const SizedBox(width: 12),
          Text(
            label,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.primaryColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _QiblaDirectionCard extends StatelessWidget {
  final AppSettings settings;

  const _QiblaDirectionCard({required this.settings});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.explore, color: theme.primaryColor, size: 24),
            const SizedBox(width: 8),
            Text(
              l10n.qiblaDirection,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            IconButton(
              onPressed: () {
                // Open full screen compass
              },
              icon: Icon(Icons.fullscreen, color: theme.primaryColor),
              tooltip: 'Full Screen Compass',
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          height: 200,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [
                theme.primaryColor.withValues(alpha: 0.1),
                theme.colorScheme.secondary.withValues(alpha: 0.05),
              ],
            ),
            border: Border.all(
              color: theme.primaryColor.withValues(alpha: 0.2),
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Compass background
              CustomPaint(
                painter: _CompassPainter(theme: theme),
                size: const Size(180, 180),
              ),
              // Needle
              Transform.rotate(
                angle: 2.5, // Mock angle - would use real compass
                child: Icon(
                  Icons.navigation,
                  size: 80,
                  color: theme.colorScheme.secondary,
                ),
              ),
              // Center dot
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: theme.primaryColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: theme.primaryColor.withValues(alpha: 0.5),
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _QiblaInfo(
              label: l10n.direction,
              value: '286°',
              icon: Icons.compass_calibration,
              theme: theme,
            ),
            _QiblaInfo(
              label: l10n.distance,
              value: '7,245 km',
              icon: Icons.straighten,
              theme: theme,
            ),
            _QiblaInfo(
              label: l10n.kaaba,
              value: l10n.makkah,
              icon: Icons.location_on,
              theme: theme,
            ),
          ],
        ),
      ],
    );
  }
}

class _CompassPainter extends CustomPainter {
  final ThemeData theme;

  _CompassPainter({required this.theme});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;

    // Outer circle
    final outerPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = theme.primaryColor.withValues(alpha: 0.3);
    canvas.drawCircle(center, radius, outerPaint);

    // Degree marks
    for (int i = 0; i < 360; i += 5) {
      final angle = (i - 90) * math.pi / 180;
      final isMajor = i % 30 == 0;
      final markPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = isMajor ? 2 : 1
        ..color = theme.primaryColor.withValues(alpha: isMajor ? 0.5 : 0.2);

      final startRadius = isMajor ? radius - 20 : radius - 10;
      final start = Offset(
        center.dx + startRadius * math.cos(angle),
        center.dy + startRadius * math.sin(angle),
      );
      final end = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      canvas.drawLine(start, end, markPaint);
    }

    // Cardinal directions
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    final directions = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
    for (int i = 0; i < 8; i++) {
      final angle = (i * 45 - 90) * math.pi / 180;
      final text = directions[i];
      textPainter.text = TextSpan(
        text: text,
        style: TextStyle(
          color: theme.primaryColor,
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
      );
      textPainter.layout();
      final offset = Offset(
        center.dx + (radius - 35) * math.cos(angle) - textPainter.width / 2,
        center.dy + (radius - 35) * math.sin(angle) - textPainter.height / 2,
      );
      textPainter.paint(canvas, offset);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}

class _QiblaInfo extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final ThemeData theme;

  const _QiblaInfo({
    required this.label,
    required this.value,
    required this.icon,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: theme.primaryColor, size: 24),
        const SizedBox(height: 4),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.hintColor,
          ),
        ),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}

class _SunnahPrayersCard extends StatelessWidget {
  final AppSettings settings;

  const _SunnahPrayersCard({required this.settings});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final sunnahPrayers = _getSunnahPrayers(settings.languageCode);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.auto_awesome, color: theme.colorScheme.secondary, size: 24),
            const SizedBox(width: 8),
            Text(
              l10n.sunnahPrayers,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: () => Navigator.pushNamed(context, AppRoutes.calendar), // Sunnah prayers in calendar
              icon: Icon(Icons.expand_more, size: 18, color: theme.primaryColor),
              label: Text(l10n.viewAll, style: TextStyle(color: theme.primaryColor)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: math.min(sunnahPrayers.length, 6), // Show first 6
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            return IslamicCard3D(
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.all(16),
              elevation: 2,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.mosque,
                      color: theme.colorScheme.secondary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      sunnahPrayers[index],
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.chevron_right,
                    color: theme.hintColor,
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  List<String> _getSunnahPrayers(String languageCode) {
    switch (languageCode) {
      case 'ur':
        return AppConstants.sunnahPrayersUrdu;
      case 'roman':
        return AppConstants.sunnahPrayersRoman;
      default:
        return AppConstants.sunnahPrayersEn;
    }
  }
}

// Ibadat Tab - Full Implementation
class _IbadatTab extends StatelessWidget {
  const _IbadatTab();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = context.watch<AppSettings>();

    return IslamicBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Text(l10n.ibadat),
        ),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Quran Card
            IslamicCard3D(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(20),
              onTap: () => Navigator.pushNamed(context, AppRoutes.quran),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(Icons.menu_book, color: Theme.of(context).primaryColor, size: 32),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.quran,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.quranDesc,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).hintColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: Theme.of(context).hintColor),
                ],
              ),
            ),
            // Azkar Card
            IslamicCard3D(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(20),
              onTap: () => Navigator.pushNamed(context, AppRoutes.azkar),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(Icons.music_note, color: Theme.of(context).colorScheme.secondary, size: 32),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.azkar,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.azkarDesc,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).hintColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: Theme.of(context).hintColor),
                ],
              ),
            ),
            // Tasbih Card
            IslamicCard3D(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(20),
              onTap: () => Navigator.pushNamed(context, AppRoutes.tasbih),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.mosque, color: Colors.green, size: 32),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.tasbih,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.tasbihDesc,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).hintColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: Theme.of(context).hintColor),
                ],
              ),
            ),
            // Duas Card
            IslamicCard3D(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(20),
              onTap: () => Navigator.pushNamed(context, AppRoutes.azkar), // Duas are in AzkarScreen
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.purple.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.favorite, color: Colors.purple, size: 32),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.duas,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.duasDesc,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).hintColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: Theme.of(context).hintColor),
                ],
              ),
            ),
            // Islamic Calendar Card
            IslamicCard3D(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(20),
              onTap: () => Navigator.pushNamed(context, AppRoutes.calendar),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.calendar_month, color: Colors.orange, size: 32),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.islamicCalendar,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.calendarDesc,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).hintColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: Theme.of(context).hintColor),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuranTab extends StatefulWidget {
  final AppSettings settings;
  const _QuranTab({required this.settings});

  @override
  State<_QuranTab> createState() => _QuranTabState();
}

class _QuranTabState extends State<_QuranTab> {
  int _currentSurah = 1;
  int _currentAyah = 1;
  String _arabicText = 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ';
  String _translation = 'In the name of Allah, the Entirely Merciful, the Especially Merciful.';
  String _transliteration = 'Bismillahir Rahmanir Raheem';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadDailyAyah();
  }

  void _loadDailyAyah() {
    // In Phase 2, this would load from local database
    // For now, using a few known verses
    final dailyVerses = [
      {'surah': 1, 'ayah': 1, 'arabic': 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', 'trans': 'In the name of Allah, the Entirely Merciful, the Especially Merciful.', 'translit': 'Bismillahir Rahmanir Raheem'},
      {'surah': 2, 'ayah': 255, 'arabic': 'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ', 'trans': 'Allah - there is no deity except Him, the Ever-Living, the Sustainer of existence.', 'translit': 'Allahu la ilaha illa Huwal Hayyul Qayyum'},
      {'surah': 112, 'ayah': 1, 'arabic': 'قُلْ هُوَ اللَّهُ أَحَدٌ', 'trans': 'Say, "He is Allah, [who is] One."', 'translit': 'Qul Huwallahu Ahad'},
      {'surah': 113, 'ayah': 1, 'arabic': 'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ', 'trans': 'Say, "I seek refuge in the Lord of daybreak."', 'translit': 'Qul a\'udhu bi rabbil falaq'},
      {'surah': 114, 'ayah': 1, 'arabic': 'قُلْ أَعُوذُ بِرَبِّ النَّاسِ', 'trans': 'Say, "I seek refuge in the Lord of mankind."', 'translit': 'Qul a\'udhu bi rabbin nas'},
    ];

    final today = DateTime.now();
    final verse = dailyVerses[today.day % dailyVerses.length];

    setState(() {
      _currentSurah = verse['surah'] as int;
      _currentAyah = verse['ayah'] as int;
      _arabicText = verse['arabic'] as String;
      _translation = verse['trans'] as String;
      _transliteration = verse['translit'] as String;
    });
  }

  void _nextAyah() {
    // Mock navigation - would use real Quran data in Phase 2
    setState(() {
      _currentAyah++;
      if (_currentAyah > 7) {
        _currentAyah = 1;
        _currentSurah++;
        if (_currentSurah > 114) _currentSurah = 1;
      }
      _arabicText = 'آيَة ${_currentAyah} سُورَة ${_currentSurah}';
      _translation = 'Verse ${_currentAyah} of Surah ${_currentSurah}';
      _transliteration = 'Ayah $_currentAyah Surah $_currentSurah';
    });
  }

  void _previousAyah() {
    setState(() {
      _currentAyah--;
      if (_currentAyah < 1) {
        _currentSurah--;
        if (_currentSurah < 1) _currentSurah = 114;
        _currentAyah = 7; // Mock
      }
      _arabicText = 'آيَة ${_currentAyah} سُورَة ${_currentSurah}';
      _translation = 'Verse ${_currentAyah} of Surah ${_currentSurah}';
      _transliteration = 'Ayah $_currentAyah Surah $_currentSurah';
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isRTL = widget.settings.locale.languageCode == 'ur';

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            children: [
              // Daily Ayah Card
              IslamicCard3D(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.menu_book, color: theme.primaryColor, size: 28),
                        const SizedBox(width: 12),
                        Text(
                          l10n.dailyAyah,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: theme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: theme.primaryColor.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: theme.primaryColor.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Surah $_currentSurah, Ayah $_currentAyah',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: theme.primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _arabicText,
                            style: theme.textTheme.displaySmall?.copyWith(
                              fontFamily: 'Amiri',
                              fontSize: 32,
                              height: 1.8,
                              color: theme.colorScheme.onSurface,
                            ),
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                          ),
                          if (widget.settings.languageCode != 'ar') ...[
                            const SizedBox(height: 12),
                            Text(
                              _transliteration,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontStyle: FontStyle.italic,
                                color: theme.hintColor,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _translation,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                height: 1.6,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton.filled(
                          onPressed: _previousAyah,
                          icon: Icon(isRTL ? Icons.arrow_forward : Icons.arrow_back),
                          style: IconButton.styleFrom(
                            backgroundColor: theme.primaryColor,
                            foregroundColor: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 16),
                        IslamicFAB3D(
                          onPressed: () {
                            // Play audio
                          },
                          icon: Icons.play_arrow,
                          backgroundColor: theme.colorScheme.secondary,
                        ),
                        const SizedBox(width: 16),
                        IslamicFAB3D(
                          onPressed: () {
                            // Bookmark
                          },
                          icon: Icons.bookmark_add,
                          backgroundColor: theme.primaryColor,
                        ),
                        const SizedBox(width: 16),
                        IconButton.filled(
                          onPressed: _nextAyah,
                          icon: Icon(isRTL ? Icons.arrow_back : Icons.arrow_forward),
                          style: IconButton.styleFrom(
                            backgroundColor: theme.primaryColor,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Surah List Card
              IslamicCard3D(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.library_books, color: theme.primaryColor, size: 24),
                        const SizedBox(width: 8),
                        Text(
                          l10n.surahs,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () => Navigator.pushNamed(context, AppRoutes.quran),
                          child: Text(l10n.viewAll),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 120,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: 20, // Show first 20 surahs
                        itemBuilder: (context, index) {
                          final surahNum = index + 1;
                          final surahNames = _getSurahNames(widget.settings.languageCode);
                          return SizedBox(
                            width: 140,
                            child: IslamicCard3D(
                              margin: const EdgeInsets.only(right: 12),
                              padding: const EdgeInsets.all(16),
                              onTap: () {
                                _currentSurah = surahNum;
                                _currentAyah = 1;
                                _loadDailyAyah();
                              },
                              child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: theme.primaryColor.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '$surahNum',
                                    style: theme.textTheme.headlineSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: theme.primaryColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  surahNames[index],
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              // Bookmarks Card
              IslamicCard3D(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.bookmark, color: theme.colorScheme.secondary, size: 24),
                        const SizedBox(width: 8),
                        Text(
                          l10n.bookmarks,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _emptyBookmarks(context, theme, l10n),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _emptyBookmarks(BuildContext context, ThemeData theme, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.dividerColor,
          style: BorderStyle.solid,
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.bookmark_border,
            size: 48,
            color: theme.hintColor,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.noBookmarks,
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.hintColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.bookmarksDesc,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.hintColor,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  List<String> _getSurahNames(String languageCode) {
    // Short names for first 20 surahs
    final english = [
      'Al-Fatiha', 'Al-Baqarah', 'Al-Imran', 'An-Nisa', 'Al-Ma\'idah',
      'Al-An\'am', 'Al-A\'raf', 'Al-Anfal', 'At-Tawbah', 'Yunus',
      'Hud', 'Yusuf', 'Ar-Ra\'d', 'Ibrahim', 'Al-Hijr',
      'An-Nahl', 'Al-Isra', 'Al-Kahf', 'Maryam', 'Ta-Ha'
    ];
    final urdu = [
      'الفاتحہ', 'البقرہ', 'آل عمران', 'النساء', 'المائدہ',
      'الأنعام', 'الأعراف', 'الأنفال', 'التوبہ', 'یونس',
      'ہود', 'یوسف', 'الرعد', 'ابراہیم', 'الحجر',
      'النحل', 'الإسراء', 'الکہف', 'مریم', 'طٰہٰ'
    ];
    final roman = [
      'Al-Fatiha', 'Al-Baqarah', 'Al-Imran', 'An-Nisa', 'Al-Maidah',
      'Al-An\'am', 'Al-A\'raf', 'Al-Anfal', 'At-Tawbah', 'Yunus',
      'Hud', 'Yusuf', 'Ar-Ra\'d', 'Ibrahim', 'Al-Hijr',
      'An-Nahl', 'Al-Isra', 'Al-Kahf', 'Maryam', 'Ta-Ha'
    ];

    switch (languageCode) {
      case 'ur': return urdu;
      case 'roman': return roman;
      default: return english;
    }
  }
}

class _AzkarTab extends StatefulWidget {
  final AppSettings settings;
  const _AzkarTab({required this.settings});

  @override
  State<_AzkarTab> createState() => _AzkarTabState();
}

class _AzkarTabState extends State<_AzkarTab> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _morningCount = 0;
  int _eveningCount = 0;
  int _sleepCount = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadProgress();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadProgress() {
    // Load from SharedPreferences in Phase 2
    setState(() {
      _morningCount = 3;
      _eveningCount = 1;
      _sleepCount = 2;
    });
  }

  void _incrementCount(int tabIndex) {
    setState(() {
      switch (tabIndex) {
        case 0: _morningCount++; break;
        case 1: _eveningCount++; break;
        case 2: _sleepCount++; break;
      }
    });
    // Save to SharedPreferences
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isRTL = widget.settings.locale.languageCode == 'ur';

    return Column(
      children: [
        // Tab Bar
        Container(
          margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: TabBar(
            controller: _tabController,
            indicator: BoxDecoration(
              color: theme.primaryColor,
              borderRadius: BorderRadius.circular(8),
            ),
            labelColor: Colors.white,
            unselectedLabelColor: theme.hintColor,
            tabs: [
              Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.wb_sunny_outlined, size: 18),
                    const SizedBox(width: 6),
                    Text(l10n.morningAzkar),
                  ],
                ),
              ),
              Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.nights_stay_outlined, size: 18),
                    const SizedBox(width: 6),
                    Text(l10n.eveningAzkar),
                  ],
                ),
              ),
              Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.bedtime_outlined, size: 18),
                    const SizedBox(width: 6),
                    Text(l10n.sleepAzkar),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Tab Bar View
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _AzkarList(
                azkar: _getMorningAzkar(widget.settings.languageCode),
                completedCount: _morningCount,
                totalCount: 10,
                onIncrement: () => _incrementCount(0),
                settings: widget.settings,
              ),
              _AzkarList(
                azkar: _getEveningAzkar(widget.settings.languageCode),
                completedCount: _eveningCount,
                totalCount: 8,
                onIncrement: () => _incrementCount(1),
                settings: widget.settings,
              ),
              _AzkarList(
                azkar: _getSleepAzkar(widget.settings.languageCode),
                completedCount: _sleepCount,
                totalCount: 6,
                onIncrement: () => _incrementCount(2),
                settings: widget.settings,
              ),
            ],
          ),
        ),
      ],
    );
  }

  List<AzkarItem> _getMorningAzkar(String languageCode) {
    final arabic = [
      'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ',
      'اللَّهُمَّ بِكَ أَصْبَحْنَا وَبِكَ أَمْسَيْنَا',
      'رَضِيتُ بِاللَّهِ رَبًّا وَبِالْإِسْلَامِ دِينًا',
      'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ عَدَدَ خَلْقِهِ',
      'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ',
      'اللَّهُمَّ إِنِّي أَسْأَلُكَ عِلْمًا نَافِعًا',
      'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ',
      'اللَّهُمَّ عَافِنِي فِي بَدَنِي',
      'يَا حَيُّ يَا قَيُّومُ بِرَحْمَتِكَ أَسْتَغِيثُ',
      'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ',
    ];
    final urdu = [
      'ہم صبح ہوگئے اور بادشاہی اللہ کی ہو گئی',
      'اے اللہ! تیرے ذریعے صبح ہوئی اور تیرے ذریعے شام ہوئی',
      'میں اللہ کو رب اور اسلام کو دین ماننا پسند کرتا ہوں',
      'اللہ پاک ہے اور اس کی حمد، اس کی مخلوقات کی تعداد کے برابر',
      'اللہ کے سوا کوئی معبود نہیں، وہ واحد ہے، اس کا کوئی شریک نہیں',
      'اے اللہ! میں تجھ سے نفع دینے والا علم مانگتا ہوں',
      'میں اللہ کے کامل کلمات کی پناہ مانگتا ہوں',
      'اے اللہ! مجھے میری جسمانی صحت میں عافیت عطا فرما',
      'اے زندہ و قیوم! تیرے رحم کی دعا کرتا ہوں',
      'اے اللہ! محمد ﷺ پر درود بھیج',
    ];
    final roman = [
      'Asbahna wa asbahal mulku lillah',
      'Allahumma bika asbahna wa bika amsayna',
      'Raditu billahi rabba wa bil islami deena',
      'Subhanallahi wa bihamdihi adada khalqihi',
      'La ilaha illallah wahdahu la sharika lah',
      'Allahumma inni as\'aluka ilman nafi\'a',
      'A\'udhu bikalimatillahit tammati',
      'Allahumma \'afini fi badani',
      'Ya Hayyu Ya Qayyumu birahmatika astaghithu',
      'Allahumma salli \'ala Muhammad',
    ];
    final english = [
      'We have reached the morning and the dominion belongs to Allah',
      'O Allah, by You we enter the morning and by You we enter the evening',
      'I am pleased with Allah as Lord, Islam as religion',
      'Glory be to Allah and praise Him, as many times as His creation',
      'There is no deity but Allah alone, He has no partner',
      'O Allah, I ask You for beneficial knowledge',
      'I seek refuge in the perfect words of Allah',
      'O Allah, grant me wellness in my body',
      'O Living, O Sustainer, by Your mercy I seek help',
      'O Allah, send blessings upon Muhammad',
    ];
    final counts = [1, 1, 3, 3, 10, 3, 3, 3, 3, 10];

    List<String> texts;
    switch (languageCode) {
      case 'ur': texts = urdu; break;
      case 'roman': texts = roman; break;
      default: texts = english; break;
    }

    return List.generate(texts.length, (i) => AzkarItem(
      arabic: arabic[i],
      translation: texts[i],
      count: counts[i],
      completed: i < (_morningCount > 0 ? 1 : 0) ? counts[i] : 0, // Mock
    ));
  }

  List<AzkarItem> _getEveningAzkar(String languageCode) {
    final arabic = [
      'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ',
      'اللَّهُمَّ بِكَ أَمْسَيْنَا وَبِكَ أَصْبَحْنَا',
      'رَضِيتُ بِاللَّهِ رَبًّا وَبِالْإِسْلَامِ دِينًا',
      'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ عَدَدَ خَلْقِهِ',
      'لَا إِلَهَ إِلَّا اللَّهُ وَحْدَهُ لَا شَرِيكَ لَهُ',
      'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنَ الْهَمِّ وَالْحُزْنِ',
      'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ',
      'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ',
    ];
    final urdu = [
      'ہم شام ہوگئے اور بادشاہی اللہ کی ہو گئی',
      'اے اللہ! تیرے ذریعے شام ہوئی اور تیرے ذریعے صبح ہوئی',
      'میں اللہ کو رب اور اسلام کو دین ماننا پسند کرتا ہوں',
      'اللہ پاک ہے اور اس کی حمد، اس کی مخلوقات کی تعداد کے برابر',
      'اللہ کے سوا کوئی معبود نہیں، وہ واحد ہے، اس کا کوئی شریک نہیں',
      'اے اللہ! میں تجھ سے غم اور رنج کی پناہ مانگتا ہوں',
      'میں اللہ کے کامل کلمات کی پناہ مانگتا ہوں',
      'اے اللہ! محمد ﷺ پر درود بھیج',
    ];
    final roman = [
      'Amsayna wa amsal mulku lillah',
      'Allahumma bika amsayna wa bika asbahna',
      'Raditu billahi rabba wa bil islami deena',
      'Subhanallahi wa bihamdihi adada khalqihi',
      'La ilaha illallah wahdahu la sharika lah',
      'Allahumma inni a\'udhu bika minal hammi wal huzn',
      'A\'udhu bikalimatillahit tammati',
      'Allahumma salli \'ala Muhammad',
    ];
    final english = [
      'We have reached the evening and the dominion belongs to Allah',
      'O Allah, by You we enter the evening and by You we enter the morning',
      'I am pleased with Allah as Lord, Islam as religion',
      'Glory be to Allah and praise Him, as many times as His creation',
      'There is no deity but Allah alone, He has no partner',
      'O Allah, I seek refuge in You from anxiety and grief',
      'I seek refuge in the perfect words of Allah',
      'O Allah, send blessings upon Muhammad',
    ];
    final counts = [1, 1, 3, 3, 10, 3, 3, 10];

    List<String> texts;
    switch (languageCode) {
      case 'ur': texts = urdu; break;
      case 'roman': texts = roman; break;
      default: texts = english; break;
    }

    return List.generate(texts.length, (i) => AzkarItem(
      arabic: arabic[i],
      translation: texts[i],
      count: counts[i],
      completed: 0,
    ));
  }

  List<AzkarItem> _getSleepAzkar(String languageCode) {
    final arabic = [
      'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
      'اللَّهُمَّ قِنِي عَذَابَكَ يَوْمَ تَبْعَثُ عِبَادَكَ',
      'سُبْحَانَ اللَّهِ (33) الْحَمْدُ لِلَّهِ (33) اللَّهُ أَكْبَرُ (34)',
      'آمَنَ الرَّسُولُ بِمَا أُنزِلَ إِلَيْهِ',
      'اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَ مَا فِي هَذِهِ اللَّيْلَةِ',
      'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
    ];
    final urdu = [
      'اے اللہ! تیرے نام پر مرتا ہوں اور جیتا ہوں',
      'اے اللہ! مجھے اس دن کے عذاب سے بچا لیں جس دن تجھے بندے اٹھائے جائیں گے',
      'اللہ پاک ہے (33) اللہ کی حمد (33) اللہ سب سے بڑا ہے (34)',
      'رسول نے ایمان لایا جس چیز کا تجھے نزول ہوا',
      'اے اللہ! میں اس رات کی بھلائی مانگتا ہوں',
      'میں اللہ کے کامل کلمات کی پناہ مانگتا ہوں اس کی مخلوق کی برائی سے',
    ];
    final roman = [
      'Bismikallahumma amutu wa ahya',
      'Allahumma qini \'azabaka yawma tab\'athu \'ibadak',
      'Subhanallah (33) Alhamdulillah (33) Allahu Akbar (34)',
      'Amanar rasulu bima unzila ilayh',
      'Allahumma inni as\'aluka khayra ma fi hazihil laylati',
      'A\'udhu bikalimatillahit tammati min sharri ma khalaq',
    ];
    final english = [
      'In Your name O Allah, I die and I live',
      'O Allah, protect me from Your punishment on the Day You resurrect Your servants',
      'Glory to Allah (33), Praise to Allah (33), Allah is Greatest (34)',
      'The Messenger has believed in what was revealed to him',
      'O Allah, I ask You for the good of this night',
      'I seek refuge in the perfect words of Allah from the evil of what He created',
    ];
    final counts = [1, 1, 100, 1, 1, 3];

    List<String> texts;
    switch (languageCode) {
      case 'ur': texts = urdu; break;
      case 'roman': texts = roman; break;
      default: texts = english; break;
    }

    return List.generate(texts.length, (i) => AzkarItem(
      arabic: arabic[i],
      translation: texts[i],
      count: counts[i],
      completed: 0,
    ));
  }
}

class AzkarItem {
  final String arabic;
  final String translation;
  final int count;
  final int completed;

  AzkarItem({
    required this.arabic,
    required this.translation,
    required this.count,
    required this.completed,
  });
}

class _AzkarList extends StatelessWidget {
  final List<AzkarItem> azkar;
  final int completedCount;
  final int totalCount;
  final VoidCallback onIncrement;
  final AppSettings settings;

  const _AzkarList({
    required this.azkar,
    required this.completedCount,
    required this.totalCount,
    required this.onIncrement,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final progress = totalCount > 0 ? completedCount / totalCount : 0.0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      children: [
        // Progress Header
        IslamicCard3D(
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.progress,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '$completedCount / $totalCount',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: theme.primaryColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: progress,
                backgroundColor: theme.primaryColor.withValues(alpha: 0.1),
                valueColor: AlwaysStoppedAnimation<Color>(theme.primaryColor),
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 8),
              Text(
                '${(progress * 100).toInt()}% ${l10n.complete}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.hintColor,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Azkar Items
        ...azkar.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return IslamicCard3D(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Counter
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: theme.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: theme.primaryColor.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '${item.count}',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: theme.primaryColor,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Content
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.arabic,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontFamily: 'Amiri',
                              fontSize: 18,
                              height: 1.6,
                              color: theme.colorScheme.onSurface,
                            ),
                            textAlign: TextAlign.right,
                            textDirection: TextDirection.rtl,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            item.translation,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // Counter buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onIncrement,
                        icon: const Icon(Icons.add, size: 18),
                        label: Text(l10n.count),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          // Play audio
                        },
                        icon: const Icon(Icons.play_arrow, size: 18),
                        label: Text(l10n.play),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

class _TasbihTab extends StatefulWidget {
  final AppSettings settings;
  const _TasbihTab({required this.settings});

  @override
  State<_TasbihTab> createState() => _TasbihTabState();
}

class _TasbihTabState extends State<_TasbihTab> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  int _count = 0;
  int _target = 33;
  String _currentDhikr = 'سُبْحَانَ اللَّهِ';
  String _currentDhikrTranslation = 'Subhanallah';
  final List<String> _dhikrList = [
    'سُبْحَانَ اللَّهِ',
    'الْحَمْدُ لِلَّهِ',
    'اللَّهُ أَكْبَرُ',
    'لَا إِلَهَ إِلَّا اللَّهُ',
    'أَسْتَغْفِرُ اللَّهَ',
    'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
  ];
  final List<String> _dhikrTranslations = [
    'Subhanallah',
    'Alhamdulillah',
    'Allahu Akbar',
    'La ilaha illallah',
    'Astaghfirullah',
    'La hawla wa la quwwata illa billah',
  ];
  int _dhikrIndex = 0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _loadSavedCount();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _loadSavedCount() {
    // Load from SharedPreferences
    setState(() {
      _count = 0;
    });
  }

  void _increment() {
    setState(() {
      _count++;
      if (_count > _target) _count = _target;
    });
    _animationController.forward().then((_) => _animationController.reverse());
    // Haptic feedback
    // Save to SharedPreferences
  }

  void _reset() {
    setState(() {
      _count = 0;
    });
    // Save to SharedPreferences
  }

  void _nextDhikr() {
    setState(() {
      _dhikrIndex = (_dhikrIndex + 1) % _dhikrList.length;
      _currentDhikr = _dhikrList[_dhikrIndex];
      _currentDhikrTranslation = _dhikrTranslations[_dhikrIndex];
      _count = 0;
      _target = _dhikrIndex == 2 ? 34 : 33; // Allahu Akbar is 34
    });
  }

  void _previousDhikr() {
    setState(() {
      _dhikrIndex = (_dhikrIndex - 1 + _dhikrList.length) % _dhikrList.length;
      _currentDhikr = _dhikrList[_dhikrIndex];
      _currentDhikrTranslation = _dhikrTranslations[_dhikrIndex];
      _count = 0;
      _target = _dhikrIndex == 2 ? 34 : 33;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final progress = _target > 0 ? _count / _target : 0.0;
    final isComplete = _count >= _target;

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            children: [
              // Main Tasbih Counter
              IslamicCard3D(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    // Dhikr selector
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        IconButton(
                          onPressed: _previousDhikr,
                          icon: Icon(Icons.chevron_left, color: theme.primaryColor, size: 28),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          children: [
                            Text(
                              _currentDhikr,
                              style: theme.textTheme.displaySmall?.copyWith(
                                fontFamily: 'Amiri',
                                fontSize: 28,
                                fontWeight: FontWeight.w600,
                                color: theme.primaryColor,
                              ),
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.rtl,
                            ),
                            Text(
                              _currentDhikrTranslation,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.hintColor,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 16),
                        IconButton(
                          onPressed: _nextDhikr,
                          icon: Icon(Icons.chevron_right, color: theme.primaryColor, size: 28),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    // Circular Progress
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 200,
                          height: 200,
                          child: CircularProgressIndicator(
                            value: progress.clamp(0.0, 1.0),
                            strokeWidth: 12,
                            backgroundColor: theme.primaryColor.withValues(alpha: 0.1),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              isComplete ? theme.colorScheme.secondary : theme.primaryColor,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: _increment,
                          onLongPress: _reset,
                          child: AnimatedBuilder(
                            animation: _animationController,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: 1.0 + _animationController.value * 0.1,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '$_count',
                                      style: theme.textTheme.displayLarge?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 72,
                                        color: isComplete ? theme.colorScheme.secondary : theme.colorScheme.onSurface,
                                        fontFeatures: const [FontFeature.tabularFigures()],
                                      ),
                                    ),
                                    Text(
                                      '/ $_target',
                                      style: theme.textTheme.titleLarge?.copyWith(
                                        color: theme.hintColor,
                                        fontFeatures: const [FontFeature.tabularFigures()],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    if (isComplete)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.secondary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: theme.colorScheme.secondary.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.celebration, color: theme.colorScheme.secondary, size: 24),
                            const SizedBox(width: 8),
                            Text(
                              l10n.tasbihComplete,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: theme.colorScheme.secondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.tapToCountLongPressReset,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.hintColor,
                      ),
                    ),
                  ],
                ),
              ),
              // Quick Actions
              IslamicCard3D(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.quickTargets,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [33, 100, 1000, 333].map((target) {
                        return IslamicCard3D(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                          onTap: () {
                            setState(() {
                              _target = target;
                              _count = 0;
                            });
                          },
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _target == target ? Icons.check_circle : Icons.circle_outlined,
                                color: _target == target ? theme.primaryColor : theme.hintColor,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                target.toString(),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: _target == target ? theme.primaryColor : theme.colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              // Counters Grid
              IslamicCard3D(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.multipleCounters,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      childAspectRatio: 1.5,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      children: _dhikrList.asMap().entries.map((entry) {
                        final index = entry.key;
                        final dhikr = entry.value;
                        return IslamicCard3D(
                          padding: const EdgeInsets.all(16),
                          elevation: _dhikrIndex == index ? 8 : 2,
                          onTap: () => _dhikrIndex != index ? _nextDhikr() : null,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                dhikr,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontFamily: 'Amiri',
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: _dhikrIndex == index ? theme.primaryColor : theme.colorScheme.onSurface,
                                ),
                                textAlign: TextAlign.center,
                                textDirection: TextDirection.rtl,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _dhikrTranslations[index],
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.hintColor,
                                ),
                              ),
                              if (_dhikrIndex == index) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: theme.primaryColor.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    l10n.active,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: theme.primaryColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DuasTab extends StatefulWidget {
  final AppSettings settings;
  const _DuasTab({required this.settings});

  @override
  State<_DuasTab> createState() => _DuasTabState();
}

class _DuasTabState extends State<_DuasTab> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isRTL = widget.settings.locale.languageCode == 'ur';

    return Column(
      children: [
        // Category Tabs
        Container(
          margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: TabBar(
            controller: _tabController,
            isScrollable: true,
            indicator: BoxDecoration(
              color: theme.primaryColor,
              borderRadius: BorderRadius.circular(8),
            ),
            labelColor: Colors.white,
            unselectedLabelColor: theme.hintColor,
            tabs: [
              Tab(text: l10n.morningEvening),
              Tab(text: l10n.protection),
              Tab(text: l10n.needsWishes),
              Tab(text: l10n.forgiveness),
              Tab(text: l10n.parentsFamily),
            ],
          ),
        ),
        // Dua Lists
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _DuaCategoryList(duas: _getMorningEveningDuas(widget.settings), settings: widget.settings),
              _DuaCategoryList(duas: _getProtectionDuas(widget.settings), settings: widget.settings),
              _DuaCategoryList(duas: _getNeedsDuas(widget.settings), settings: widget.settings),
              _DuaCategoryList(duas: _getForgivenessDuas(widget.settings), settings: widget.settings),
              _DuaCategoryList(duas: _getFamilyDuas(widget.settings), settings: widget.settings),
            ],
          ),
        ),
      ],
    );
  }

  List<DuaItem> _getMorningEveningDuas(AppSettings settings) {
    final arabic = [
      'اللَّهُمَّ إِنِّي أَسْأَلُكَ خَيْرَ هَذَا الْيَوْمِ',
      'اللَّهُمَّ بِكَ أَصْبَحْنَا وَبِكَ أَمْسَيْنَا',
      'رَضِيتُ بِاللَّهِ رَبًّا وَبِالْإِسْلَامِ دِينًا',
    ];
    final urdu = [
      'اے اللہ! میں اس دن کی بھلائی مانگتا ہوں',
      'اے اللہ! تیرے ذریعے صبح ہوئی اور تیرے ذریعے شام ہوئی',
      'میں اللہ کو رب اور اسلام کو دین ماننا پسند کرتا ہوں',
    ];
    final roman = [
      'Allahumma inni as\'aluka khayra hazal yawm',
      'Allahumma bika asbahna wa bika amsayna',
      'Raditu billahi rabba wa bil islami deena',
    ];
    final english = [
      'O Allah, I ask You for the good of this day',
      'O Allah, by You we enter the morning and by You we enter the evening',
      'I am pleased with Allah as Lord, Islam as religion',
    ];

    return _buildDuaList(arabic, urdu, roman, english, settings);
  }

  List<DuaItem> _getProtectionDuas(AppSettings settings) {
    final arabic = [
      'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
      'اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ الْهَمِّ وَالْحُزْنِ',
      'حَسْبِيَ اللَّهُ لَا إِلَهَ إِلَّا هُوَ',
    ];
    final urdu = [
      'میں اللہ کے کامل کلمات کی پناہ مانگتا ہوں برائی سے',
      'اے اللہ! میں غم اور رنج سے تجھ کی پناہ مانگتا ہوں',
      'اللہ Mere لئے کافی ہے، اس کے سوا کوئی معبود نہیں',
    ];
    final roman = [
      'A\'udhu bikalimatillahit tammati min sharri ma khalaq',
      'Allahumma inni a\'udhu bika minal hammi wal huzn',
      'Hasbunallahu la ilaha illa huwa',
    ];
    final english = [
      'I seek refuge in the perfect words of Allah from the evil of what He created',
      'O Allah, I seek refuge in You from anxiety and grief',
      'Allah is sufficient for me, there is no deity except Him',
    ];

    return _buildDuaList(arabic, urdu, roman, english, settings);
  }

  List<DuaItem> _getNeedsDuas(AppSettings settings) {
    final arabic = [
      'رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً وَفِي الْآخِرَةِ حَسَنَةً',
      'اللَّهُمَّ اقْضِ عَنَّا الدَّيْنَ وَأَغْنِنَا مِنَ الْفَقْرِ',
      'رَبِّ إِنِّي لِمَا أَنزَلْتَ إِلَيَّ مِنْ خَيْرٍ فَقِيرٌ',
    ];
    final urdu = [
      'ہمارے رب! ہمیں دنیا میں بھلائی اور آخرت میں بھلائی عطا فرما',
      'اے اللہ! ہمارا قرض ادا فرما اور ہمیں غربت سے بے نیاز کر',
      'اے رب! میں تجھ سے نازل ہونے والی ہر بھلائی کا محتاج ہوں',
    ];
    final roman = [
      'Rabbana atina fid dunya hasanatan wa fil akhirati hasanatan',
      'Allahummaqdi \'annad dayna wa aghnina minal faqr',
      'Rabbi inni lima anzalta ilayya min khayrin faqir',
    ];
    final english = [
      'Our Lord, give us good in this world and good in the Hereafter',
      'O Allah, pay off our debts and enrich us from poverty',
      'My Lord, I am in need of whatever good You send down to me',
    ];

    return _buildDuaList(arabic, urdu, roman, english, settings);
  }

  List<DuaItem> _getForgivenessDuas(AppSettings settings) {
    final arabic = [
      'رَبِّ اغْفِرْ لِي وَتُبْ عَلَيَّ إِنَّكَ أَنْتَ التَّوَّابُ الرَّحِيمُ',
      'اللَّهُمَّ إِنَّكَ عَفُوٌّ تُحِبُّ الْعَفْوَ فَاعْفُ عَنِّي',
      'أَسْتَغْفِرُ اللَّهَ رَبِّي مِنْ كُلِّ ذَنْبٍ وَأَتُوبُ إِلَيْهِ',
    ];
    final urdu = [
      'اے رب! مجھے معاف فرما اور میری توبہقبول فرما، بے شک تو توبہ قبول کرنے والا، رحم کرنے والا ہے',
      'اے اللہ! تو معاف کرنے والا ہے، معاف کرنا پسند کرتا ہے، تو مجھے معاف فرما',
      'میں اپنے رب اللہ سے اپنی ہر گناہ کی معافی مانگتا ہوں اور اس کی طرف رجوع کرتا ہوں',
    ];
    final roman = [
      'Rabbighfir li wa tub \'alayya innaka anta tawwabur raheem',
      'Allahumma innaka \'afuwwun tuhibbul \'afwa fa\'fu \'anni',
      'Astaghfirullah rabbi min kulli dhanbin wa atubu ilayh',
    ];
    final english = [
      'My Lord, forgive me and accept my repentance, for You are the Acceptor of Repentance, the Merciful',
      'O Allah, You are Forgiving and love forgiveness, so forgive me',
      'I seek forgiveness from Allah, my Lord, from every sin and I repent to Him',
    ];

    return _buildDuaList(arabic, urdu, roman, english, settings);
  }

  List<DuaItem> _getFamilyDuas(AppSettings settings) {
    final arabic = [
      'رَبِّ ارْحَمْهُمَا كَمَا رَبَّيَانِي صَغِيرًا',
      'رَبَّنَا هَبْ لَنَا مِنْ أَزْوَاجِنَا وَذُرِّيَّاتِنَا قُرَّةَ أَعْيُنٍ',
      'اللَّهُمَّ أَصْلِحْ لِي دِينِي الَّذِي هُوَ عِصْمَةُ أَمْرِي',
    ];
    final urdu = [
      'اے رب! ان پر رحم فرما جیسے انہوں نے مجھے بچپن میں پالا تھا',
      'ہمارے رب! ہمیں ہمارے جوڑوں اور اولاد میں سے آنکھوں کی ٹھنڈک عطا فرما',
      'اے اللہ! میرا دین درست فرما جو میری بھلائی کا ذریعہ ہے',
    ];
    final roman = [
      'Rabbirhamhuma kama rabbayani sagheera',
      'Rabbana hab lana min azwajina wa dhurriyyatina qurrata a\'yun',
      'Allahumma aslih li dini alladhi huwa \'ismatu amri',
    ];
    final english = [
      'My Lord, have mercy upon them as they brought me up when I was small',
      'Our Lord, grant us from our spouses and offspring comfort to our eyes',
      'O Allah, rectify my religion which is the safeguard of my affair',
    ];

    return _buildDuaList(arabic, urdu, roman, english, settings);
  }

  List<DuaItem> _buildDuaList(
    List<String> arabic,
    List<String> urdu,
    List<String> roman,
    List<String> english,
    AppSettings settings,
  ) {
    List<String> translations;
    switch (settings.languageCode) {
      case 'ur': translations = urdu; break;
      case 'roman': translations = roman; break;
      default: translations = english; break;
    }

    return List.generate(arabic.length, (i) => DuaItem(
      arabic: arabic[i],
      translation: translations[i],
      transliteration: roman[i],
      isFavorite: false,
    ));
  }
}

class DuaItem {
  final String arabic;
  final String translation;
  final String transliteration;
  final bool isFavorite;

  DuaItem({
    required this.arabic,
    required this.translation,
    required this.transliteration,
    required this.isFavorite,
  });
}

class _DuaCategoryList extends StatelessWidget {
  final List<DuaItem> duas;
  final AppSettings settings;

  const _DuaCategoryList({
    required this.duas,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    if (duas.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite_border, size: 64, color: theme.hintColor),
            const SizedBox(height: 16),
            Text(l10n.noDuasInCategory, style: theme.textTheme.titleMedium?.copyWith(color: theme.hintColor)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: duas.length,
      itemBuilder: (context, index) {
        final dua = duas[index];
        return IslamicCard3D(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dua.arabic,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontFamily: 'Amiri',
                            fontSize: 18,
                            height: 1.7,
                            color: theme.colorScheme.onSurface,
                          ),
                          textAlign: TextAlign.right,
                          textDirection: TextDirection.rtl,
                        ),
                        if (settings.languageCode != 'ar') ...[
                          const SizedBox(height: 8),
                          Text(
                            dua.transliteration,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontStyle: FontStyle.italic,
                              color: theme.hintColor,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            dua.translation,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              height: 1.6,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    children: [
                      IconButton(
                        onPressed: () {
                          // Toggle favorite
                        },
                        icon: Icon(
                          dua.isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: dua.isFavorite ? theme.colorScheme.error : theme.hintColor,
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          // Play audio
                        },
                        icon: Icon(Icons.play_arrow, color: theme.primaryColor),
                      ),
                      IconButton(
                        onPressed: () {
                          // Copy to clipboard
                        },
                        icon: Icon(Icons.copy, color: theme.hintColor),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

// More Tab
class _MoreTab extends StatelessWidget {
  const _MoreTab();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.more)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _MoreSection(
            title: l10n.ibadat,
            items: [
              _MoreItem(Icons.menu_book, l10n.quran, l10n.quranDesc,
                () => Navigator.pushNamed(context, AppRoutes.quran)),
              _MoreItem(Icons.music_note, l10n.azkar, l10n.azkarDesc,
                () => Navigator.pushNamed(context, AppRoutes.azkar)),
              _MoreItem(Icons.mosque, l10n.tasbih, l10n.tasbihDesc,
                () => Navigator.pushNamed(context, AppRoutes.tasbih)),
              _MoreItem(Icons.favorite, l10n.duas, l10n.duasDesc,
                () => Navigator.pushNamed(context, AppRoutes.azkar)), // Duas in AzkarScreen
              _MoreItem(Icons.calendar_month, l10n.islamicCalendar, l10n.calendarDesc,
                () => Navigator.pushNamed(context, AppRoutes.calendar)),
            ],
          ),
          _MoreSection(
            title: l10n.worldlyLife,
            items: [
              _MoreItem(Icons.checklist, l10n.todoList, l10n.todoListDesc,
                () => Navigator.pushNamed(context, AppRoutes.worldly)),
              _MoreItem(Icons.timer, l10n.studyWorkTimer, l10n.timerDesc,
                () => Navigator.pushNamed(context, AppRoutes.worldly)),
              _MoreItem(Icons.water_drop, l10n.waterReminder, l10n.waterDesc,
                () => Navigator.pushNamed(context, AppRoutes.worldly)),
              _MoreItem(Icons.fitness_center, l10n.exercise, l10n.exerciseDesc,
                () => Navigator.pushNamed(context, AppRoutes.worldly)),
              _MoreItem(Icons.bedtime, l10n.sleepTracker, l10n.sleepDesc,
                () => Navigator.pushNamed(context, AppRoutes.worldly)),
              _MoreItem(Icons.medication, l10n.medicineReminder, l10n.medicineDesc,
                () => Navigator.pushNamed(context, AppRoutes.worldly)),
              _MoreItem(Icons.attach_money, l10n.expenseTracker, l10n.expenseDesc,
                () => Navigator.pushNamed(context, AppRoutes.worldly)),
              _MoreItem(Icons.account_balance_wallet, l10n.loanRecord, l10n.loanDesc,
                () => Navigator.pushNamed(context, AppRoutes.worldly)),
            ],
          ),
          _MoreSection(
            title: l10n.reportsMotivation,
            items: [
              _MoreItem(Icons.nightlight_round, l10n.nightMuhasaba, l10n.muhasabaDesc,
                () => Navigator.pushNamed(context, AppRoutes.reports)),
              _MoreItem(Icons.local_fire_department, l10n.streaks, l10n.streaksDesc,
                () => Navigator.pushNamed(context, AppRoutes.reports)),
              _MoreItem(Icons.assessment, l10n.weeklyMonthlyReports, l10n.reportsDesc,
                () => Navigator.pushNamed(context, AppRoutes.reports)),
              _MoreItem(Icons.home_repair_service, l10n.homeWidget, l10n.widgetDesc, () {}),
            ],
          ),
          _MoreSection(
            title: l10n.backupRestore,
            items: [
              _MoreItem(Icons.backup, l10n.backupData, l10n.backupDesc, () {}),
              _MoreItem(Icons.restore, l10n.restoreData, l10n.restoreDesc, () {}),
            ],
          ),
          _MoreSection(
            title: l10n.settings,
            items: [
              _MoreItem(Icons.settings, l10n.settings, 'App settings & preferences',
                () => Navigator.pushNamed(context, AppRoutes.settings)),
            ],
          ),
        ],
      ),
    );
  }
}

class _MoreSection extends StatelessWidget {
  final String title;
  final List<_MoreItem> items;

  const _MoreSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: Theme.of(context).primaryColor,
          )),
        ),
        ...items,
        const Divider(),
      ],
    );
  }
}

class _MoreItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MoreItem(this.icon, this.title, this.subtitle, this.onTap);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Theme.of(context).primaryColor.withValues(alpha: 0.1),
        child: Icon(icon, color: Theme.of(context).primaryColor),
      ),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
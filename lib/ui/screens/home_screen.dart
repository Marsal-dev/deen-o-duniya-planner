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
      child: Scaffold(
        body: PageView(
          controller: _pageController,
          onPageChanged: (index) => setState(() => _currentIndex = index),
          children: _screens,
          physics: const NeverScrollableScrollPhysics(),
        ),
        bottomNavigationBar: NavigationBar(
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
              title: Text(l10n.appTitle),
              actions: [
                IconButton(
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
                  tooltip: l10n.settings,
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: Column(
                children: [
                  // Islamic Date Card
                  IslamicDateCard(settings: settings),
                  // Prayer Times Card
                  PrayerTimesCard(
                    prayerTimes: prayerTimes,
                    settings: settings,
                  ),
                  // Today's Routine
                  TodayRoutineCard(
                    routine: routine,
                    prayerTimes: prayerTimes,
                    settings: settings,
                  ),
                  // Daily Ayah/Hadith
                  const DailyAyahHadith(),
                  // Quick Actions
                  const QuickActions(),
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

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.routine),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.routinePlanner),
            tooltip: l10n.newRoutine,
          ),
        ],
      ),
      body: _RoutineList(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.routinePlanner),
        icon: const Icon(Icons.add),
        label: Text(l10n.newRoutine),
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

// Prayer Tab
class _PrayerTab extends StatelessWidget {
  const _PrayerTab();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = context.watch<AppSettings>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.prayers)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.mosque_outlined, size: 64, color: Theme.of(context).hintColor),
            const SizedBox(height: 16),
            Text(l10n.prayerTimesComingSoon, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(l10n.prayerTimesPhase2, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

// Ibadat Tab
class _IbadatTab extends StatelessWidget {
  const _IbadatTab();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.ibadat)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite_outline, size: 64, color: Theme.of(context).hintColor),
            const SizedBox(height: 16),
            Text(l10n.ibadatComingSoon, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(l10n.ibadatPhase3, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
      ),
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
            title: l10n.worldlyLife,
            items: [
              _MoreItem(Icons.checklist, l10n.todoList, l10n.todoListDesc, () {}),
              _MoreItem(Icons.timer, l10n.studyWorkTimer, l10n.timerDesc, () {}),
              _MoreItem(Icons.water_drop, l10n.waterReminder, l10n.waterDesc, () {}),
              _MoreItem(Icons.fitness_center, l10n.exercise, l10n.exerciseDesc, () {}),
              _MoreItem(Icons.bedtime, l10n.sleepTracker, l10n.sleepDesc, () {}),
              _MoreItem(Icons.medication, l10n.medicineReminder, l10n.medicineDesc, () {}),
              _MoreItem(Icons.attach_money, l10n.expenseTracker, l10n.expenseDesc, () {}),
              _MoreItem(Icons.account_balance_wallet, l10n.loanRecord, l10n.loanDesc, () {}),
            ],
          ),
          _MoreSection(
            title: l10n.reportsMotivation,
            items: [
              _MoreItem(Icons.nightlight_round, l10n.nightMuhasaba, l10n.muhasabaDesc, () {}),
              _MoreItem(Icons.local_fire_department, l10n.streaks, l10n.streaksDesc, () {}),
              _MoreItem(Icons.assessment, l10n.weeklyMonthlyReports, l10n.reportsDesc, () {}),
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
      enabled: false, // Disabled for Phase 1
    );
  }
}
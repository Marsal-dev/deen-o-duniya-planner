import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:deen_o_duniya_planner/l10n/app_localizations.dart';
import '../../models/app_settings.dart';
import '../../utils/constants.dart';
import '../widgets/islamic_background.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  DateTime _selectedDate = DateTime.now();
  DateTime _displayMonth = DateTime.now();
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettings>();
    final l10n = AppLocalizations.of(context)!;

    return IslamicBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              colors: [Theme.of(context).primaryColor, Theme.of(context).colorScheme.secondary],
            ).createShader(bounds),
            child: Text(
              l10n.islamicCalendar,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: Theme.of(context).colorScheme.secondary,
            labelColor: Theme.of(context).colorScheme.secondary,
            unselectedLabelColor: Theme.of(context).hintColor,
            tabs: [
              Tab(text: l10n.hijri),
              Tab(text: l10n.gregorian),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _HijriCalendarView(
              selectedDate: _selectedDate,
              displayMonth: _displayMonth,
              onDateChanged: (date) => setState(() => _selectedDate = date),
              onMonthChanged: (month) => setState(() => _displayMonth = month),
              settings: settings,
            ),
            _GregorianCalendarView(
              selectedDate: _selectedDate,
              displayMonth: _displayMonth,
              onDateChanged: (date) => setState(() => _selectedDate = date),
              onMonthChanged: (month) => setState(() => _displayMonth = month),
              settings: settings,
            ),
          ],
        ),
      ),
    );
  }
}

class _HijriCalendarView extends StatelessWidget {
  final DateTime selectedDate;
  final DateTime displayMonth;
  final ValueChanged<DateTime> onDateChanged;
  final ValueChanged<DateTime> onMonthChanged;
  final AppSettings settings;

  const _HijriCalendarView({
    required this.selectedDate,
    required this.displayMonth,
    required this.onDateChanged,
    required this.onMonthChanged,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final hijri = _toHijri(displayMonth);
    final todayHijri = _toHijri(DateTime.now());
    final selectedHijri = _toHijri(selectedDate);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            children: [
              // Hijri Month Header
              IslamicCard3D(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          icon: Icon(Icons.chevron_left, color: theme.primaryColor, size: 28),
                          onPressed: () => onMonthChanged(DateTime(displayMonth.year, displayMonth.month - 1)),
                        ),
                        Column(
                          children: [
                            Text(
                              _getHijriMonthName(hijri.month, settings.languageCode),
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: theme.primaryColor,
                              ),
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.rtl,
                            ),
                            Text(
                              '${hijri.year} هـ',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: theme.colorScheme.secondary,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: Icon(Icons.chevron_right, color: theme.primaryColor, size: 28),
                          onPressed: () => onMonthChanged(DateTime(displayMonth.year, displayMonth.month + 1)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Today indicator
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: theme.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: theme.primaryColor.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.today, color: theme.primaryColor, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            l10n.today,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: theme.primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _formatHijriDate(todayHijri, settings),
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Gregorian equivalent
              IslamicCard3D(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.calendar_today, color: theme.hintColor, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      _formatGregorian(displayMonth, settings),
                      style: theme.textTheme.bodyLarge?.copyWith(color: theme.hintColor),
                    ),
                  ],
                ),
              ),
              // Islamic Events for this month
              _IslamicEventsList(hijriMonth: hijri.month, hijriYear: hijri.year, settings: settings),
            ],
          ),
        ),
        // Calendar Grid
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          sliver: SliverToBoxAdapter(
            child: IslamicCard3D(
              padding: const EdgeInsets.all(16),
              child: _HijriCalendarGrid(
                displayMonth: displayMonth,
                selectedDate: selectedDate,
                onDateChanged: onDateChanged,
                settings: settings,
              ),
            ),
          ),
        ),
      ],
    );
  }

  HijriDate _toHijri(DateTime gregorian) {
    // Umm al-Qura algorithm (simplified - use proper library in production)
    // This is a basic approximation
    final jd = _gregorianToJD(gregorian.year, gregorian.month, gregorian.day);
    return _jdToHijri(jd);
  }

  int _gregorianToJD(int year, int month, int day) {
    int a = (14 - month) ~/ 12;
    int y = year + 4800 - a;
    int m = month + 12 * a - 3;
    return day + ((153 * m + 2) ~/ 5) + 365 * y + (y ~/ 4) - (y ~/ 100) + (y ~/ 400) - 32045;
  }

  HijriDate _jdToHijri(int jd) {
    // Umm al-Qura / Islamic calendar conversion
    // Reference: 1 Muharram 1 AH = July 16, 622 CE (JD 1948439.5)
    const int epoch = 1948439;
    int days = jd - epoch;

    if (days < 0) days = 0;

    int year = (days * 30 + 10646) ~/ 10631;
    int monthStart = epoch + ((year - 1) * 10631 + 10646) ~/ 30;
    int month = ((days - (monthStart - epoch)) ~/ 29) + 1;
    int day = days - (monthStart - epoch) - (month - 1) * 29 + 1;

    // Adjust for Umm al-Qura (leap years: 2,5,7,10,13,16,18,21,24,26,29)
    int leapAdjustment = _getLeapAdjustment(year);
    month += leapAdjustment;
    if (month > 12) {
      month -= 12;
      year++;
    }

    return HijriDate(day: day, month: month, year: year);
  }

  int _getLeapAdjustment(int year) {
    final leapYears = [2, 5, 7, 10, 13, 16, 18, 21, 24, 26, 29];
    int cycleYear = year % 30;
    return leapYears.contains(cycleYear) ? 1 : 0;
  }

  String _getHijriMonthName(int month, String lang) {
    final arabic = [
      '', 'محرم', 'صفر', 'ربيع الأول', 'ربيع الثاني',
      'جمادى الأولى', 'جمادى الآخرة', 'رجب', 'شعبان', 'رمضان',
      'شوال', 'ذو القعدة', 'ذو الحجة'
    ];
    final urdu = [
      '', 'محرم', 'صفر', 'ربیع الاول', 'ربیع الثانی',
      'جمادی الاولی', 'جمادی الثانیہ', 'رجب', 'شعبان', 'رمضان',
      'شوال', 'ذوالقعدہ', 'ذوالحجہ'
    ];
    final roman = [
      '', 'Muharram', 'Safar', 'Rabi al-Awwal', 'Rabi al-Thani',
      'Jumada al-Awwal', 'Jumada al-Thani', 'Rajab', 'Shaban', 'Ramadan',
      'Shawwal', 'Dhul Qadah', 'Dhul Hijjah'
    ];
    final english = [
      '', 'Muharram', 'Safar', 'Rabi al-Awwal', 'Rabi al-Thani',
      'Jumada al-Awwal', 'Jumada al-Thani', 'Rajab', 'Shaban', 'Ramadan',
      'Shawwal', 'Dhul Qadah', 'Dhul Hijjah'
    ];

    switch (lang) {
      case 'ur': return urdu[month];
      case 'roman': return roman[month];
      default: return english[month];
    }
  }

  String _formatHijriDate(HijriDate h, AppSettings settings) {
    final day = h.day.toString().padLeft(2, '0');
    final month = _getHijriMonthName(h.month, settings.languageCode);
    if (settings.languageCode == 'ur') {
      return '$day $month ${h.year} ھ';
    }
    return '$day $month ${h.year} AH';
  }

  String _formatGregorian(DateTime d, AppSettings settings) {
    final months = settings.languageCode == 'ur'
        ? ['', 'جنوری', 'فروری', 'مارچ', 'اپریل', 'مئی', 'جون', 'جولائی', 'اگست', 'ستمبر', 'اکتوبر', 'نومبر', 'دسمبر']
        : ['', 'January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    return '${d.day} ${months[d.month]} ${d.year}';
  }
}

class HijriDate {
  final int day;
  final int month;
  final int year;

  HijriDate({required this.day, required this.month, required this.year});
}

class _IslamicEventsList extends StatelessWidget {
  final int hijriMonth;
  final int hijriYear;
  final AppSettings settings;

  const _IslamicEventsList({
    required this.hijriMonth,
    required this.hijriYear,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final events = _getEventsForMonth(hijriMonth, settings.languageCode);

    if (events.isEmpty) return const SizedBox.shrink();

    return IslamicCard3D(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.celebration, color: theme.colorScheme.secondary, size: 22),
              const SizedBox(width: 8),
              Text(
                l10n.islamicEvents,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...events.map((e) => _EventTile(event: e, theme: theme)).toList(),
        ],
      ),
    );
  }

  List<IslamicEvent> _getEventsForMonth(int month, String lang) {
    final allEvents = _getAllEvents(lang);
    return allEvents.where((e) => e.month == month).toList();
  }

  List<IslamicEvent> _getAllEvents(String lang) {
    // Barelvi-specific Islamic events
    final events = <IslamicEvent>[];

    // Fixed date events
    events.addAll([
      // Muharram
      IslamicEvent(1, 1, _tr('1st Muharram', '1 مہررم', '1 Muharram'), _tr('Islamic New Year', 'اسلامی نئے سال', 'Islamic New Year'), lang),
      IslamicEvent(1, 9, _tr('Tasu\'a', 'تاسوعا', 'Tasua'), _tr('Day before Ashura', 'عاشورہ سے پہلے کا دن', 'Day before Ashura'), lang),
      IslamicEvent(1, 10, _tr('Ashura', 'عاشورہ', 'Ashura'), _tr('Martyrdom of Imam Hussain', 'امام حسین کی شہادت', 'Martyrdom of Imam Hussain'), lang),

      // Safar
      IslamicEvent(2, 20, _tr('Arbaeen', 'اربعین', 'Arbaeen'), _tr('40 days after Ashura', 'عاشورہ کے 40 دن بعد', '40 days after Ashura'), lang),

      // Rabi al-Awwal
      IslamicEvent(3, 12, _tr('Eid Milad un Nabi ﷺ', 'عید میلاد النبی ﷺ', 'Eid Milad un Nabi ﷺ'), _tr('Birth of Prophet Muhammad ﷺ', 'حضور نبی کریم ﷺ کی ولادت', 'Birth of Prophet Muhammad ﷺ'), lang),

      // Rabi al-Thani
      IslamicEvent(4, 11, _tr('Urs Ghaus ul Azam', 'عرس غوث الاعظم', 'Urs Ghaus ul Azam'), _tr('Hazrat Abdul Qadir Jilani', 'حضور غوث الاعزم عبدالقادر جيلانى', 'Hazrat Abdul Qadir Jilani'), lang),

      // Rajab
      IslamicEvent(7, 1, _tr('Start of Rajab', 'رجب کا آغاز', 'Start of Rajab'), _tr('Sacred month begins', 'حرم مہینہ کا آغاز', 'Sacred month begins'), lang),
      IslamicEvent(7, 27, _tr('Shab-e-Meraj', 'شب معراج', 'Shab-e-Meraj'), _tr('Night of Ascension', 'معراج کی رات', 'Night of Ascension'), lang),

      // Shaban
      IslamicEvent(8, 15, _tr('Shab-e-Barat', 'شب برات', 'Shab-e-Barat'), _tr('Night of Forgiveness', 'مغفرت کی رات', 'Night of Forgiveness'), lang),

      // Ramadan
      IslamicEvent(9, 1, _tr('Ramadan Begins', 'رمضان کا آغاز', 'Ramadan Begins'), _tr('First fast', 'پہلا روزہ', 'First fast'), lang),
      IslamicEvent(9, 27, _tr('Laylatul Qadr', 'شہب قدر', 'Laylatul Qadr'), _tr('Night of Power', 'قدر کی رات', 'Night of Power'), lang),

      // Shawwal
      IslamicEvent(10, 1, _tr('Eid ul Fitr', 'عید الڤطر', 'Eid ul Fitr'), _tr('Festival of Breaking Fast', 'رکھنے والوں کا عید', 'Festival of Breaking Fast'), lang),

      // Dhul Qadah
      IslamicEvent(11, 1, _tr('Dhul Qadah Begins', 'ذوالقعدہ کا آغاز', 'Dhul Qadah Begins'), _tr('Sacred month', 'حرم مہینہ', 'Sacred month'), lang),

      // Dhul Hijjah
      IslamicEvent(12, 1, _tr('Dhul Hijjah Begins', 'ذوالحجہ کا آغاز', 'Dhul Hijjah Begins'), _tr('Sacred month, Hajj season', 'حرم مہینہ، حج کا موسم', 'Sacred month, Hajj season'), lang),
      IslamicEvent(12, 8, _tr('Yaum al-Tarwiyah', 'یوم ترویہ', 'Yaum al-Tarwiyah'), _tr('Hajj begins', 'حج کا آغاز', 'Hajj begins'), lang),
      IslamicEvent(12, 9, _tr('Yaum al-Arafah', 'یوم عرفہ', 'Yaum al-Arafah'), _tr('Day of Arafah', 'عرفہ کا دن', 'Day of Arafah'), lang),
      IslamicEvent(12, 10, _tr('Eid ul Adha', 'عید الاذحٰی', 'Eid ul Adha'), _tr('Festival of Sacrifice', 'قربانی کا عید', 'Festival of Sacrifice'), lang),
      IslamicEvent(12, 18, _tr('Eid al-Ghadir', 'عید الغدیر', 'Eid al-Ghadir'), _tr('Event of Ghadir Khumm', 'غدیر خم کا واقعہ', 'Event of Ghadir Khumm'), lang),
    ]);

    // Add Barelvi-specific Urs dates
    events.addAll([
      IslamicEvent(3, 15, _tr('Urs Data Ganj Bakhsh', 'عرس داتا گنج بخش', 'Urs Data Ganj Bakhsh'), _tr('Hazrat Ali Hujwiri (Data Sahib)', 'حضرت علی ہجویری (داتا صاحب)', 'Hazrat Ali Hujwiri (Data Sahib)'), lang),
      IslamicEvent(5, 15, _tr('Urs Aala Hazrat', 'عرس اعلیٰ حضرت', 'Urs Aala Hazrat'), _tr('Imam Ahmad Raza Khan Barelvi', 'امام احمد رضا خان بریلوی', 'Imam Ahmad Raza Khan Barelvi'), lang),
      IslamicEvent(10, 25, _tr('Urs Khwaja Moinuddin Chishti', 'عرس خواجہ معین الدین چشتی', 'Urs Khwaja Moinuddin Chishti'), _tr('Gharib Nawaz Ajmer Sharif', 'غریب نواز عجمیر شریف', 'Gharib Nawaz Ajmer Sharif'), lang),
      IslamicEvent(11, 11, _tr('Giyarween Sharif', 'گیارویں شریف', 'Giyarween Sharif'), _tr('Hazrat Abdul Qadir Jilani', 'حضور غوث الاعزم', 'Hazrat Abdul Qadir Jilani'), lang),
      IslamicEvent(12, 12, _tr('Urs Bibi Fatima', 'عرس بی بی فاطمہ', 'Urs Bibi Fatima'), _tr('Daughter of Prophet ﷺ', 'حضور نبی کریم ﷺ کی بیٹی', 'Daughter of Prophet ﷺ'), lang),
    ]);

    return events;
  }

  String _tr(String en, String ur, String roman) {
    final lang = settings.languageCode;
    switch (lang) {
      case 'ur': return ur;
      case 'roman': return roman;
      default: return en;
    }
  }
}

class IslamicEvent {
  final int month;
  final int day;
  final String title;
  final String description;
  final String lang;

  IslamicEvent(this.month, this.day, this.title, this.description, this.lang);
}

class _EventTile extends StatelessWidget {
  final IslamicEvent event;
  final ThemeData theme;

  const _EventTile({required this.event, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.colorScheme.secondary.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.colorScheme.secondary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              event.day.toString(),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: theme.colorScheme.secondary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event.title,
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  event.description,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
                ),
              ],
            ),
          ),
          Icon(Icons.calendar_month, color: theme.hintColor, size: 20),
        ],
      ),
    );
  }
}

class _HijriCalendarGrid extends StatelessWidget {
  final DateTime displayMonth;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateChanged;
  final AppSettings settings;

  const _HijriCalendarGrid({
    required this.displayMonth,
    required this.selectedDate,
    required this.onDateChanged,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final hijriMonthStart = _getHijriMonthStart(displayMonth);
    final daysInMonth = _getDaysInHijriMonth(hijriMonthStart.month, hijriMonthStart.year);
    final firstWeekday = _getFirstWeekday(hijriMonthStart);

    final weekDays = settings.languageCode == 'ur'
        ? ['ح', 'پ', 'ب', 'ج', 'ج', 'ش', 'ا'] // Urdu short
        : ['S', 'M', 'T', 'W', 'T', 'F', 'S']; // English short

    return Column(
      children: [
        // Weekday headers
        Row(
          children: weekDays.map((d) => Expanded(
            child: Center(
              child: Text(
                d,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.hintColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          )).toList(),
        ),
        const SizedBox(height: 8),
        // Calendar grid
        ...List.generate((daysInMonth + firstWeekday + 6) ~/ 7, (week) {
          return Row(
            children: List.generate(7, (dayOfWeek) {
              int dayIndex = week * 7 + dayOfWeek - firstWeekday;
              if (dayIndex >= 0 && dayIndex < daysInMonth) {
                int day = dayIndex + 1;
                final isSelected = _isSameHijriDay(selectedDate, hijriMonthStart.year, hijriMonthStart.month, day);
                final isToday = _isSameHijriDay(DateTime.now(), hijriMonthStart.year, hijriMonthStart.month, day);

                return Expanded(
                  child: IslamicCard3D(
                    margin: const EdgeInsets.all(2),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    onTap: () => onDateChanged(_hijriToGregorian(hijriMonthStart.year, hijriMonthStart.month, day)),
                    elevation: isSelected ? 6 : (isToday ? 4 : 1),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Text(
                          settings.languageCode == 'ur' ? _toUrduDigits(day.toString()) : day.toString(),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: isSelected || isToday ? FontWeight.w800 : FontWeight.w500,
                            color: isSelected
                                ? theme.colorScheme.onPrimary
                                : (isToday ? theme.colorScheme.secondary : theme.colorScheme.onSurface),
                          ),
                        ),
                        if (isSelected)
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                color: theme.primaryColor,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        if (isToday && !isSelected)
                          Positioned(
                            bottom: 2,
                            child: Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.secondary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              }
              return const Expanded(child: SizedBox());
            }),
          );
        }),
      ],
    );
  }

  int _getDaysInHijriMonth(int month, int year) {
    // Umm al-Qura: 30, 29 alternating, last month 29 or 30 (leap year)
    if (month == 12) {
      // Leap years: 2,5,7,10,13,16,18,21,24,26,29
      final leapYears = [2, 5, 7, 10, 13, 16, 18, 21, 24, 26, 29];
      return leapYears.contains(year % 30) ? 30 : 29;
    }
    return month % 2 == 1 ? 30 : 29;
  }

  int _getFirstWeekday(HijriDate hijriStart) {
    final gregorian = _hijriToGregorian(hijriStart.year, hijriStart.month, 1);
    return gregorian.weekday % 7; // 0 = Sunday
  }

  bool _isSameHijriDay(DateTime gregorian, int hYear, int hMonth, int hDay) {
    final h = _toHijri(gregorian);
    return h.year == hYear && h.month == hMonth && h.day == hDay;
  }

  HijriDate _toHijri(DateTime gregorian) {
    final jd = _gregorianToJD(gregorian.year, gregorian.month, gregorian.day);
    return _jdToHijri(jd);
  }

  int _gregorianToJD(int year, int month, int day) {
    int a = (14 - month) ~/ 12;
    int y = year + 4800 - a;
    int m = month + 12 * a - 3;
    return day + ((153 * m + 2) ~/ 5) + 365 * y + (y ~/ 4) - (y ~/ 100) + (y ~/ 400) - 32045;
  }

  HijriDate _jdToHijri(int jd) {
    const int epoch = 1948439;
    int days = jd - epoch;
    if (days < 0) days = 0;
    int year = (days * 30 + 10646) ~/ 10631;
    int monthStart = epoch + ((year - 1) * 10631 + 10646) ~/ 30;
    int month = ((days - (monthStart - epoch)) ~/ 29) + 1;
    int day = days - (monthStart - epoch) - (month - 1) * 29 + 1;
    int leapAdjustment = _getLeapAdjustment(year);
    month += leapAdjustment;
    if (month > 12) { month -= 12; year++; }
    return HijriDate(day: day, month: month, year: year);
  }

  int _getLeapAdjustment(int year) {
    final leapYears = [2, 5, 7, 10, 13, 16, 18, 21, 24, 26, 29];
    return leapYears.contains(year % 30) ? 1 : 0;
  }

  DateTime _hijriToGregorian(int hYear, int hMonth, int hDay) {
    // Inverse of above - approximate
    final epoch = 1948439;
    int yearStart = epoch + ((hYear - 1) * 10631 + 10646) ~/ 30;
    int monthStart = yearStart + (hMonth - 1) * 29;
    int jd = monthStart + hDay - 1;
    return _jdToGregorian(jd);
  }

  DateTime _jdToGregorian(int jd) {
    int a = jd + 32044;
    int b = (4 * a + 3) ~/ 146097;
    int c = a - (146097 * b) ~/ 4;
    int d = (4 * c + 3) ~/ 1461;
    int e = c - (1461 * d) ~/ 4;
    int m = (5 * e + 2) ~/ 153;
    int day = e - (153 * m + 2) ~/ 5 + 1;
    int month = m + 3 - 12 * (m ~/ 10);
    int year = 100 * b + d - 4800 + (m ~/ 10);
    return DateTime(year, month, day);
  }

  HijriDate _getHijriMonthStart(DateTime gregorian) {
    final h = _toHijri(gregorian);
    return HijriDate(day: 1, month: h.month, year: h.year);
  }

  String _toUrduDigits(String s) {
    const urduDigits = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
    return s.split('').map((c) => urduDigits[int.tryParse(c) ?? 0]).join();
  }
}

class _GregorianCalendarView extends StatelessWidget {
  final DateTime selectedDate;
  final DateTime displayMonth;
  final ValueChanged<DateTime> onDateChanged;
  final ValueChanged<DateTime> onMonthChanged;
  final AppSettings settings;

  const _GregorianCalendarView({
    required this.selectedDate,
    required this.displayMonth,
    required this.onDateChanged,
    required this.onMonthChanged,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final today = DateTime.now();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            children: [
              // Gregorian Month Header
              IslamicCard3D(
                margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: Icon(Icons.chevron_left, color: theme.primaryColor, size: 28),
                      onPressed: () => onMonthChanged(DateTime(displayMonth.year, displayMonth.month - 1)),
                    ),
                    Text(
                      _formatMonthYear(displayMonth, settings),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: theme.primaryColor,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.chevron_right, color: theme.primaryColor, size: 28),
                      onPressed: () => onMonthChanged(DateTime(displayMonth.year, displayMonth.month + 1)),
                    ),
                  ],
                ),
              ),
              // Today indicator
              IslamicCard3D(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.today, color: theme.primaryColor, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      l10n.today,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _formatFullDate(today, settings),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              // Hijri equivalent
              IslamicCard3D(
                margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.mosque, color: theme.colorScheme.secondary, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      _getHijriEquivalent(displayMonth, settings),
                      style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.secondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Calendar Grid
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          sliver: SliverToBoxAdapter(
            child: IslamicCard3D(
              padding: const EdgeInsets.all(16),
              child: _GregorianCalendarGrid(
                displayMonth: displayMonth,
                selectedDate: selectedDate,
                onDateChanged: onDateChanged,
                settings: settings,
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _formatMonthYear(DateTime d, AppSettings settings) {
    final months = settings.languageCode == 'ur'
        ? ['', 'جنوری', 'فروری', 'مارچ', 'اپریل', 'مئی', 'جون', 'جولائی', 'اگست', 'ستمبر', 'اکتوبر', 'نومبر', 'دسمبر']
        : ['', 'January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    return '${months[d.month]} ${d.year}';
  }

  String _formatFullDate(DateTime d, AppSettings settings) {
    final months = settings.languageCode == 'ur'
        ? ['', 'جنوری', 'فروری', 'مارچ', 'اپریل', 'مئی', 'جون', 'جولائی', 'اگست', 'ستمبر', 'اکتوبر', 'نومبر', 'دسمبر']
        : ['', 'January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    return '${d.day} ${months[d.month]} ${d.year}';
  }

  String _getHijriEquivalent(DateTime gregorian, AppSettings settings) {
    // Simplified - would use proper conversion
    return 'Muharram 1446 AH'; // Placeholder
  }
}

class _GregorianCalendarGrid extends StatelessWidget {
  final DateTime displayMonth;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateChanged;
  final AppSettings settings;

  const _GregorianCalendarGrid({
    required this.displayMonth,
    required this.selectedDate,
    required this.onDateChanged,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final today = DateTime.now();

    final firstDay = DateTime(displayMonth.year, displayMonth.month, 1);
    final lastDay = DateTime(displayMonth.year, displayMonth.month + 1, 0);
    final daysInMonth = lastDay.day;
    final firstWeekday = firstDay.weekday % 7;

    final weekDays = settings.languageCode == 'ur'
        ? ['اتوار', 'پیر', 'منگل', 'بدھ', 'جمعرات', 'جمعہ', 'ہفتہ']
        : ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];

    return Column(
      children: [
        Row(
          children: weekDays.map((d) => Expanded(
            child: Center(
              child: Text(
                d,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.hintColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          )).toList(),
        ),
        const SizedBox(height: 8),
        ...List.generate((daysInMonth + firstWeekday + 6) ~/ 7, (week) {
          return Row(
            children: List.generate(7, (dayOfWeek) {
              int dayIndex = week * 7 + dayOfWeek - firstWeekday;
              if (dayIndex >= 0 && dayIndex < daysInMonth) {
                int day = dayIndex + 1;
                final date = DateTime(displayMonth.year, displayMonth.month, day);
                final isSelected = _isSameDay(selectedDate, date);
                final isToday = _isSameDay(today, date);

                return Expanded(
                  child: IslamicCard3D(
                    margin: const EdgeInsets.all(2),
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    onTap: () => onDateChanged(date),
                    elevation: isSelected ? 6 : (isToday ? 4 : 1),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Text(
                          settings.languageCode == 'ur' ? _toUrduDigits(day.toString()) : day.toString(),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: isSelected || isToday ? FontWeight.w800 : FontWeight.w500,
                            color: isSelected
                                ? theme.colorScheme.onPrimary
                                : (isToday ? theme.colorScheme.secondary : theme.colorScheme.onSurface),
                          ),
                        ),
                        if (isSelected)
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                color: theme.primaryColor,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        if (isToday && !isSelected)
                          Positioned(
                            bottom: 2,
                            child: Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.secondary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              }
              return const Expanded(child: SizedBox());
            }),
          );
        }),
      ],
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _toUrduDigits(String s) {
    const urduDigits = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
    return s.split('').map((c) => urduDigits[int.tryParse(c) ?? 0]).join();
  }
}
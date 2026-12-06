import 'dart:async';
import 'package:flutter/material.dart';
import 'package:deen_o_duniya_planner/l10n/app_localizations.dart';
import '../../models/app_settings.dart';
import '../../utils/constants.dart';

class PrayerTimesCard extends StatelessWidget {
  final Map<String, DateTime> prayerTimes;
  final AppSettings settings;

  const PrayerTimesCard({
    super.key,
    required this.prayerTimes,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isRTL = settings.locale.languageCode == 'ur';
    final prayerNames = _getPrayerNames(settings.languageCode);
    final now = DateTime.now();

    // Find current and next prayer
    String? currentPrayer;
    String? nextPrayer;
    DateTime? nextPrayerTime;

    final sortedPrayers = prayerTimes.entries.toList()
      ..sort((a, b) => a.value.compareTo(b.value));

    for (int i = 0; i < sortedPrayers.length; i++) {
      final prayer = sortedPrayers[i];
      if (prayer.value.isAfter(now)) {
        nextPrayer = prayer.key;
        nextPrayerTime = prayer.value;
        if (i > 0) {
          currentPrayer = sortedPrayers[i - 1].key;
        }
        break;
      }
    }

    // If all prayers passed, next is tomorrow's Fajr
    if (nextPrayer == null) {
      nextPrayer = 'Fajr';
      nextPrayerTime = prayerTimes['Fajr']!.add(const Duration(days: 1));
      currentPrayer = 'Isha';
    }

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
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
                const Spacer(),
                if (nextPrayerTime != null)
                  _NextPrayerCountdown(
                    prayerName: prayerNames[AppConstants.prayerNamesEn.indexOf(nextPrayer!)] ?? nextPrayer!,
                    targetTime: nextPrayerTime!,
                    settings: settings,
                  ),
              ],
            ),
            const SizedBox(height: 16),
            // Prayer times grid
            LayoutBuilder(
              builder: (context, constraints) {
                final crossAxisCount = constraints.maxWidth > 600 ? 6 : 3;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    childAspectRatio: 1.3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  itemCount: AppConstants.prayerNamesEn.length,
                  itemBuilder: (context, index) {
                    final prayerKey = AppConstants.prayerNamesEn[index];
                    final prayerName = prayerNames[index];
                    final time = prayerTimes[prayerKey]!;
                    final isCurrent = prayerKey == currentPrayer;
                    final isNext = prayerKey == nextPrayer;
                    final isPassed = time.isBefore(now);

                    return _PrayerTimeTile(
                      prayerName: prayerName,
                      time: time,
                      isCurrent: isCurrent,
                      isNext: isNext,
                      isPassed: isPassed,
                      settings: settings,
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 12),
            // Forbidden times info
            _ForbiddenTimesInfo(settings: settings),
          ],
        ),
      ),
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

class _PrayerTimeTile extends StatelessWidget {
  final String prayerName;
  final DateTime time;
  final bool isCurrent;
  final bool isNext;
  final bool isPassed;
  final AppSettings settings;

  const _PrayerTimeTile({
    required this.prayerName,
    required this.time,
    required this.isCurrent,
    required this.isNext,
    required this.isPassed,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final timeStr = _formatTime(time);

    Color borderColor;
    Color bgColor;
    Color textColor;

    if (isCurrent) {
      borderColor = theme.primaryColor;
      bgColor = theme.primaryColor.withValues(alpha: 0.1);
      textColor = theme.primaryColor;
    } else if (isNext) {
      borderColor = theme.colorScheme.secondary;
      bgColor = theme.colorScheme.secondary.withValues(alpha: 0.1);
      textColor = theme.colorScheme.secondary;
    } else if (isPassed) {
      borderColor = theme.dividerColor;
      bgColor = theme.colorScheme.surfaceVariant;
      textColor = theme.hintColor;
    } else {
      borderColor = theme.dividerColor;
      bgColor = theme.colorScheme.surface;
      textColor = theme.colorScheme.onSurface;
    }

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: isCurrent || isNext ? 2 : 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            // Show prayer details
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  prayerName,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  timeStr,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: textColor,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (isCurrent) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: theme.primaryColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      AppLocalizations.of(context)!.currentPrayer,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ] else if (isNext) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      AppLocalizations.of(context)!.nextPrayer,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: Colors.black,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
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
}

class _NextPrayerCountdown extends StatefulWidget {
  final String prayerName;
  final DateTime targetTime;
  final AppSettings settings;

  const _NextPrayerCountdown({
    required this.prayerName,
    required this.targetTime,
    required this.settings,
  });

  @override
  State<_NextPrayerCountdown> createState() => _NextPrayerCountdownState();
}

class _NextPrayerCountdownState extends State<_NextPrayerCountdown> {
  late Timer _timer;
  Duration _remaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    _updateRemaining();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateRemaining());
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _updateRemaining() {
    final now = DateTime.now();
    final remaining = widget.targetTime.difference(now);
    if (mounted) {
      setState(() {
        _remaining = remaining.isNegative ? Duration.zero : remaining;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hours = _remaining.inHours.toString().padLeft(2, '0');
    final minutes = (_remaining.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (_remaining.inSeconds % 60).toString().padLeft(2, '0');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.colorScheme.secondary),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.access_time, size: 16, color: theme.colorScheme.secondary),
          const SizedBox(width: 6),
          Text(
            '${AppLocalizations.of(context)!.nextPrayer} $hours:$minutes:$seconds',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.secondary,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _ForbiddenTimesInfo extends StatelessWidget {
  final AppSettings settings;

  const _ForbiddenTimesInfo({required this.settings});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.error.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.error.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: theme.colorScheme.error, size: 20),
              const SizedBox(width: 8),
              Text(
                l10n.forbiddenTimes,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.forbiddenTimesDesc,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              _ForbiddenTimeChip(
                label: l10n.sunrisePeriod,
                color: Colors.orange,
              ),
              _ForbiddenTimeChip(
                label: l10n.zawalToKubra,
                color: Colors.red,
              ),
              _ForbiddenTimeChip(
                label: l10n.sunsetPeriod,
                color: Colors.deepOrange,
              ),
              _ForbiddenTimeChip(
                label: l10n.noNaflAfterFajrAsr,
                color: Colors.amber,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ForbiddenTimeChip extends StatelessWidget {
  final String label;
  final Color color;

  const _ForbiddenTimeChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
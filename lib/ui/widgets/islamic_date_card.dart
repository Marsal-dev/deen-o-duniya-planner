import 'package:flutter/material.dart';
import 'package:deen_o_duniya_planner/l10n/app_localizations.dart';
import '../../models/app_settings.dart';
import '../../utils/constants.dart';

class IslamicDateCard extends StatelessWidget {
  final AppSettings settings;

  const IslamicDateCard({super.key, required this.settings});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final hijriDate = _calculateHijriDate(DateTime.now(), settings.hijriAdjustment);
    final gregorianDate = DateTime.now();

    return Card(
      margin: const EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.primaryColor.withValues(alpha: 0.1),
              theme.colorScheme.secondary.withValues(alpha: 0.1),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.islamicDate,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.primaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatHijriDate(hijriDate, settings.languageCode),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: theme.primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          l10n.gregorianDate,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.secondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatGregorianDate(gregorianDate, settings.languageCode),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.secondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Adjustment button
              OutlinedButton.icon(
                onPressed: () => _showHijriAdjustmentDialog(context),
                icon: const Icon(Icons.edit_calendar),
                label: Text(l10n.adjustHijriDate),
                style: OutlinedButton.styleFrom(
                  foregroundColor: theme.primaryColor,
                  side: BorderSide(color: theme.primaryColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Map<String, int> _calculateHijriDate(DateTime gregorian, int adjustment) {
    // Simplified Hijri calculation - will be replaced with proper library in Phase 2
    // Using a basic approximation
    final baseDate = DateTime(1970, 1, 1);
    final diffDays = gregorian.difference(baseDate).inDays;
    const hijriEpochOffset = 1948439; // Days from 1970-01-01 to 1 Muharram 1 AH

    int hijriDays = diffDays + hijriEpochOffset + adjustment;

    // Very rough conversion (not accurate, placeholder for Phase 2)
    final hijriYear = (hijriDays / 354.37).floor() + 1;
    int remainingDays = hijriDays % 354;

    const monthLengths = [30, 29, 30, 29, 30, 29, 30, 29, 30, 29, 30, 29];
    int hijriMonth = 1;
    int hijriDay = 1;

    for (int i = 0; i < monthLengths.length; i++) {
      if (remainingDays >= monthLengths[i]) {
        remainingDays -= monthLengths[i];
        hijriMonth++;
      } else {
        hijriDay = remainingDays + 1;
        break;
      }
    }

    return {'year': hijriYear, 'month': hijriMonth, 'day': hijriDay};
  }

  String _formatHijriDate(Map<String, int> hijri, String languageCode) {
    final day = hijri['day']!;
    final month = hijri['month']!;
    final year = hijri['year']!;

    String monthName;
    switch (languageCode) {
      case 'ur':
        monthName = AppConstants.hijriMonthsUrdu[month - 1];
        break;
      case 'roman':
        monthName = AppConstants.hijriMonthsRoman[month - 1];
        break;
      default:
        monthName = AppConstants.hijriMonthsEn[month - 1];
    }

    if (languageCode == 'ur') {
      return '$day $monthName $year ھ';
    }
    return '$day $monthName $year AH';
  }

  String _formatGregorianDate(DateTime date, String languageCode) {
    final months = languageCode == 'ur'
        ? ['جنوری', 'فروری', 'مارچ', 'اپریل', 'مئی', 'جون', 'جولائی', 'اگست', 'ستمبر', 'اکتوبر', 'نومبر', 'دسمبر']
        : ['January', 'February', 'March', 'April', 'May', 'June',
           'July', 'August', 'September', 'October', 'November', 'December'];

    if (languageCode == 'ur') {
      return '${date.day} ${months[date.month - 1]} ${date.year}';
    }
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  void _showHijriAdjustmentDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    int adjustment = settings.hijriAdjustment;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(l10n.adjustHijriDate),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.hijriAdjustmentDesc),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () => setState(() => adjustment--),
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text(
                    '$adjustment ${l10n.days}',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  IconButton(
                    onPressed: () => setState(() => adjustment++),
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () {
                settings.setHijriAdjustment(adjustment);
                Navigator.pop(context);
              },
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:deen_o_duniya_planner/l10n/app_localizations.dart';
import '../../models/app_settings.dart';
import '../../utils/constants.dart';

class DailyAyahHadith extends StatelessWidget {
  const DailyAyahHadith({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final settings = context.watch<AppSettings>();

    // Placeholder content - will be replaced with actual dataset in Phase 3
    final content = _getDailyContent(settings.languageCode);

    return Card(
      margin: const EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.colorScheme.secondary.withValues(alpha: 0.1),
              theme.colorScheme.secondary.withValues(alpha: 0.05),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      content['isAyah'] == true ? Icons.menu_book : Icons.format_quote,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          content['title'] ?? '',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: theme.colorScheme.secondary,
                          ),
                        ),
                        Text(
                          content['subtitle'] ?? '',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.hintColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () {
                      // Refresh content
                    },
                    tooltip: l10n.refresh,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: theme.dividerColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (content['arabic'] != null) ...[
                      Text(
                        content['arabic']!,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontFamily: 'JameelNoori',
                          fontSize: 18 * settings.fontScale,
                          height: 1.8,
                        ),
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                      ),
                      const SizedBox(height: 12),
                    ],
                    Text(
                      content['translation'] ?? '',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        height: 1.6,
                      ),
                    ),
                    if (content['reference'] != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        content['reference']!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.hintColor,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        // Copy to clipboard
                      },
                      icon: const Icon(Icons.copy, size: 18),
                      label: Text(l10n.copy),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        // Share
                      },
                      icon: const Icon(Icons.share, size: 18),
                      label: Text(l10n.share),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Map<String, dynamic> _getDailyContent(String languageCode) {
    // Placeholder - will be replaced with actual dataset in Phase 3
    // Source: Kanz-ul-Iman translation, Sahih Bukhari/Muslim for hadith
    // PLACEHOLDER - TO BE REVIEWED BY SCHOLAR

    if (languageCode == 'ur') {
      return {
        'title': 'آج کی آیت',
        'subtitle': 'کنز الدین ترجمہ',
        'isAyah': true,
        'arabic': 'وَٱذْكُرُوا۟ نِعْمَةَ ٱللَّهِ عَلَيْكُمْ',
        'translation': 'اللہ کی نعمتوں کو یاد رکھو جو تم پر ہیں',
        'reference': 'سورہ آل عمران: ۱۰۳',
      };
    } else if (languageCode == 'roman') {
      return {
        'title': 'Aaj ki Ayat',
        'subtitle': 'Kanz-ul-Iman Translation',
        'isAyah': true,
        'arabic': 'وَٱذْكُرُوا۟ نِعْمَةَ ٱللَّهِ عَلَيْكُمْ',
        'translation': 'Allah ki nematon ko yaad rakho jo tum par hain',
        'reference': 'Surah Al-Imran: 103',
      };
    }
    return {
      'title': "Today's Verse",
      'subtitle': 'Kanz-ul-Iman Translation',
      'isAyah': true,
      'arabic': 'وَٱذْكُرُوا۟ نِعْمَةَ ٱللَّهِ عَلَيْكُمْ',
      'translation': 'And remember the favor of Allah upon you',
      'reference': 'Surah Al-Imran: 103',
      'source': 'PLACEHOLDER - Source: Kanz-ul-Iman (Quran translation by Imam Ahmed Raza Khan). TO BE REVIEWED BY SUNNI HANAFI BARELVI SCHOLAR.',
    };
  }
}
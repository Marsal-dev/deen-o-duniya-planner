import 'package:flutter/material.dart';
import 'package:deen_o_duniya_planner/l10n/app_localizations.dart';
import '../../utils/constants.dart';

class QuickActions extends StatelessWidget {
  const QuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.quickActions,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 4,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.9,
            children: [
              _QuickActionItem(
                icon: Icons.mosque,
                label: l10n.prayerTimes,
                color: theme.primaryColor,
                onTap: () {
                  // Navigate to prayer times
                },
              ),
              _QuickActionItem(
                icon: Icons.menu_book,
                label: l10n.quran,
                color: Colors.green[700]!,
                onTap: () {
                  // Navigate to Quran
                },
              ),
              _QuickActionItem(
                icon: Icons.favorite,
                label: l10n.azkar,
                color: Colors.red[600]!,
                onTap: () {
                  // Navigate to Azkar
                },
              ),
              _QuickActionItem(
                icon: Icons.nights_stay,
                label: l10n.tasbeeh,
                color: Colors.purple[600]!,
                onTap: () {
                  // Navigate to Tasbeeh
                },
              ),
              _QuickActionItem(
                icon: Icons.restaurant_menu,
                label: l10n.fasting,
                color: Colors.orange[700]!,
                onTap: () {
                  // Navigate to Fasting
                },
              ),
              _QuickActionItem(
                icon: Icons.calendar_today,
                label: l10n.islamicCalendar,
                color: Colors.blue[700]!,
                onTap: () {
                  // Navigate to Calendar
                },
              ),
              _QuickActionItem(
                icon: Icons.explore,
                label: l10n.qibla,
                color: Colors.teal[600]!,
                onTap: () {
                  // Navigate to Qibla
                },
              ),
              _QuickActionItem(
                icon: Icons.calculate,
                label: l10n.zakat,
                color: Colors.amber[700]!,
                onTap: () {
                  // Navigate to Zakat
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickActionItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionItem({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: color.withValues(alpha: 0.1),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: color,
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
  }
}
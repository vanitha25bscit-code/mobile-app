import 'package:material_ui/material_ui.dart';

import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import 'icon_badge.dart';

/// Displays learning streak metrics, freeze protection, and daily reminder status.
class StreakReminderCard extends StatelessWidget {
  const StreakReminderCard({
    super.key,
    required this.appState,
    this.onStartPractice,
    this.onEditReminder,
  });

  final AppState appState;
  final VoidCallback? onStartPractice;
  final VoidCallback? onEditReminder;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final progress = appState.progress;
    final isDue = appState.isReminderDueNow;
    final goalMet = appState.isDailyGoalMetToday;

    final Color accent;
    final IconData icon;
    final String title;
    final String subtitle;

    if (goalMet) {
      accent = AppTheme.successGreen;
      icon = Icons.verified_rounded;
      title = 'Daily practice complete!';
      subtitle =
          '${progress.streakDays}-day streak · Best ${progress.longestStreakDays}d · ${progress.todayXp}/${progress.dailyXpGoal} XP';
    } else if (isDue) {
      accent = AppTheme.accentCoral;
      icon = Icons.notifications_active_rounded;
      title = 'Time for your daily English practice!';
      subtitle =
          'Keep your ${progress.streakDays}-day streak alive · Goal: ${progress.dailyXpGoal} XP';
    } else if (progress.reminderEnabled) {
      accent = AppTheme.warmAmber;
      icon = Icons.alarm_rounded;
      title = 'Daily reminder at ${appState.formattedReminderTime}';
      subtitle =
          '${progress.streakDays}-day streak · Best ${progress.longestStreakDays}d · ${progress.activeDaysCount} active days';
    } else {
      accent = scheme.primary;
      icon = Icons.local_fire_department_rounded;
      title = '${progress.streakDays}-day learning streak';
      subtitle =
          'Best ${progress.longestStreakDays}d · Daily reminder paused';
    }

    return Card(
      color: isDue ? AppTheme.accentCoral.withValues(alpha: 0.08) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(
          color: isDue
              ? AppTheme.accentCoral.withValues(alpha: 0.45)
              : scheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconBadge(
                  icon: icon,
                  color: accent,
                  size: 44,
                  iconSize: 22,
                  radius: 14,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (progress.streakFreezeAvailable)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.skyCyan.withValues(alpha: 0.13),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.ac_unit_rounded,
                          size: 13,
                          color: AppTheme.skyCyan,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'Freeze',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.skyCyan,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            if (onStartPractice != null || onEditReminder != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  if (onStartPractice != null && !goalMet)
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: onStartPractice,
                        icon: const Icon(Icons.play_arrow_rounded, size: 18),
                        label: const Text('Practice now'),
                      ),
                    ),
                  if (onStartPractice != null &&
                      !goalMet &&
                      onEditReminder != null)
                    const SizedBox(width: 8),
                  if (onEditReminder != null)
                    OutlinedButton.icon(
                      onPressed: onEditReminder,
                      icon: const Icon(Icons.schedule_rounded, size: 17),
                      label: Text(
                        progress.reminderEnabled
                            ? appState.formattedReminderTime
                            : 'Enable',
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

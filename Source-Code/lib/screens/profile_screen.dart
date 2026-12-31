import 'package:material_ui/material_ui.dart';

import '../models/learning_models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_card.dart';
import '../widgets/section_header.dart';
import '../widgets/xp_chart.dart';
import 'bookmarks_screen.dart';
import 'edit_profile_screen.dart';
import 'progress_dashboard_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.appState});

  final AppState appState;

  IconData _achievementIcon(String name) {
    switch (name) {
      case 'school':
        return Icons.school_rounded;
      case 'fire':
        return Icons.local_fire_department_rounded;
      case 'bookmark':
        return Icons.bookmark_rounded;
      case 'trophy':
        return Icons.emoji_events_rounded;
      case 'build':
        return Icons.extension_rounded;
      case 'bolt':
        return Icons.bolt_rounded;
      case 'star':
        return Icons.star_rounded;
      case 'medal':
        return Icons.military_tech_rounded;
      case 'phone':
        return Icons.phone_in_talk_rounded;
      case 'mic':
        return Icons.record_voice_over_rounded;
      case 'voice':
        return Icons.graphic_eq_rounded;
      case 'pronounce':
        return Icons.spatial_audio_off_rounded;
      default:
        return Icons.workspace_premium_rounded;
    }
  }

  Future<void> _editName(BuildContext context) async {
    final updated = await showDialog<String>(
      context: context,
      builder: (_) => _EditNameDialog(initialName: appState.progress.learnerName),
    );
    if (updated != null && updated.trim().isNotEmpty) {
      await appState.updateLearnerName(updated);
    }
  }

  void _openEditProfile(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EditProfileScreen(appState: appState),
      ),
    );
  }

  Future<void> _pickReminderTime(BuildContext context) async {
    final initial = TimeOfDay(
      hour: appState.progress.reminderHour,
      minute: appState.progress.reminderMinute,
    );
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
    );
    if (picked != null) {
      await appState.setReminderTime(picked.hour, picked.minute);
    }
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(appState.isGuest ? 'Exit guest mode?' : 'Sign out?'),
        content: const Text(
          'Your lessons, XP, and streaks remain safely saved on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(appState.isGuest ? 'Continue to Login' : 'Sign Out'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await appState.signOut();
    }
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reset learning progress?'),
        content: const Text(
          'This clears XP, streaks, completed lessons, saved words, and quiz records on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await appState.resetProgress();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Progress reset to a fresh start.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final progress = appState.progress;
    final achievements = appState.achievements;
    final initials = progress.learnerName
        .split(' ')
        .where((p) => p.isNotEmpty)
        .take(2)
        .map((p) => p[0].toUpperCase())
        .join();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Profile',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          GradientCard(
            gradient: AppTheme.heroGradient,
            shadowColor: AppTheme.primarySeed,
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.65),
                      width: 2,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white.withValues(alpha: 0.22),
                    child: Text(
                      initials.isEmpty ? 'CL' : initials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 19,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        progress.learnerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      if (appState.userEmail.isNotEmpty)
                        Text(
                          appState.userEmail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        )
                      else if (appState.isGuest)
                        const Text(
                          'Guest session',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${progress.totalXp} XP',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${progress.streakDays}d streak',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              progress.targetLevel,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit profile & account settings',
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.18),
                  ),
                  onPressed: () => _openEditProfile(context),
                  icon: const Icon(Icons.edit_rounded, color: Colors.white, size: 19),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SectionHeader(
            title: 'Weekly Activity',
            actionLabel: 'Full dashboard',
            onAction: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => ProgressDashboardScreen(appState: appState),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daily Goal: ${progress.dailyXpGoal} XP',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 14),
                  XpChart(
                    entries: appState.lastSevenDaysXp,
                    goal: progress.dailyXpGoal,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Preferences'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Appearance',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      segments: const <ButtonSegment<ThemeMode>>[
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.system,
                          icon: Icon(Icons.brightness_auto_rounded),
                          label: Text('Auto'),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.light,
                          icon: Icon(Icons.light_mode_rounded),
                          label: Text('Light'),
                        ),
                        ButtonSegment<ThemeMode>(
                          value: ThemeMode.dark,
                          icon: Icon(Icons.dark_mode_rounded),
                          label: Text('Dark'),
                        ),
                      ],
                      selected: <ThemeMode>{progress.themeMode},
                      onSelectionChanged: (selection) {
                        if (selection.isNotEmpty) {
                          appState.setThemeMode(selection.first);
                        }
                      },
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Target CEFR Level',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: CefrLevel.all.map((lvl) {
                      return ChoiceChip(
                        label: Text(lvl),
                        selected: progress.targetLevel == lvl,
                        onSelected: (_) => appState.setTargetLevel(lvl),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Daily XP Goal',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      Text(
                        '${progress.dailyXpGoal} XP',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: scheme.primary,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: progress.dailyXpGoal.toDouble().clamp(20, 200),
                    min: 20,
                    max: 200,
                    divisions: 18,
                    label: '${progress.dailyXpGoal} XP',
                    onChanged: (value) => appState.setDailyXpGoal(value.round()),
                  ),
                  const Divider(height: 24),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: progress.reminderEnabled,
                    onChanged: (v) => appState.setReminderEnabled(v),
                    title: Text(
                      'Daily Practice Reminder',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    subtitle: Text(
                      progress.reminderEnabled
                          ? 'Scheduled for ${appState.formattedReminderTime}'
                          : 'Reminders paused',
                    ),
                  ),
                  if (progress.reminderEnabled)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: OutlinedButton.icon(
                        onPressed: () => _pickReminderTime(context),
                        icon: const Icon(Icons.alarm_rounded, size: 18),
                        label: Text(
                          'Reminder Time: ${appState.formattedReminderTime}',
                        ),
                      ),
                    ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        Icons.local_fire_department_rounded,
                        size: 18,
                        color: scheme.secondary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Streak: ${progress.streakDays}d · Best: ${progress.longestStreakDays}d · Freeze ${progress.streakFreezeAvailable ? "Ready" : "Used"}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          SectionHeader(
            title:
                'Achievements (${achievements.where((a) => a.unlocked).length}/${achievements.length})',
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.2,
            ),
            itemCount: achievements.length,
            itemBuilder: (context, index) {
              final item = achievements[index];
              final color = item.unlocked ? scheme.tertiary : scheme.onSurfaceVariant;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _achievementIcon(item.iconName),
                        color: item.unlocked
                            ? color
                            : color.withValues(alpha: 0.4),
                        size: 24,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: item.unlocked
                                  ? null
                                  : scheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 22),
          FilledButton.icon(
            onPressed: () => _openEditProfile(context),
            icon: const Icon(Icons.manage_accounts_rounded),
            label: const Text(
              'Edit Profile & Account Settings',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => BookmarksScreen(appState: appState),
              ),
            ),
            icon: const Icon(Icons.bookmarks_rounded),
            label: Text(
              'Saved Bookmarks (${appState.totalBookmarksCount})',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.tonalIcon(
            onPressed: () => _confirmSignOut(context),
            icon: Icon(
              appState.isGuest ? Icons.login_rounded : Icons.logout_rounded,
            ),
            label: Text(
              appState.isGuest ? 'Sign In / Create Account' : 'Sign Out',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => _confirmReset(context),
            icon: Icon(Icons.restart_alt_rounded, color: scheme.error),
            label: Text(
              'Reset Progress',
              style: TextStyle(color: scheme.error, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              'CalloraLang v1.0.0 · 100% Offline-First',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditNameDialog extends StatefulWidget {
  const _EditNameDialog({required this.initialName});

  final String initialName;

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Update learner name'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(hintText: 'Your name'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('Save'),
        ),
      ],
    );
  }
}


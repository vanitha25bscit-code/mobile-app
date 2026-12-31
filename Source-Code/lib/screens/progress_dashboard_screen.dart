import 'package:material_ui/material_ui.dart';

import '../data/learning_content.dart';
import '../models/learner_profile.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_card.dart';
import '../widgets/icon_badge.dart';
import '../widgets/progress_ring.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_pill.dart';
import '../widgets/xp_chart.dart';

class ProgressDashboardScreen extends StatefulWidget {
  const ProgressDashboardScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<ProgressDashboardScreen> createState() =>
      _ProgressDashboardScreenState();
}

class _ProgressDashboardScreenState extends State<ProgressDashboardScreen> {
  String _historyFilter = 'All';

  static const List<String> _filters = <String>[
    'All',
    'Lesson',
    'Speaking',
    'Phone Call',
    'Pronunciation',
    'Quiz',
    'Vocabulary',
    'Voice Chat',
  ];

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Lesson':
        return Icons.school_rounded;
      case 'Speaking':
        return Icons.record_voice_over_rounded;
      case 'Phone Call':
        return Icons.phone_in_talk_rounded;
      case 'Pronunciation':
        return Icons.spatial_audio_off_rounded;
      case 'Quiz':
        return Icons.quiz_rounded;
      case 'Vocabulary':
        return Icons.menu_book_rounded;
      case 'Voice Chat':
        return Icons.graphic_eq_rounded;
      case 'Sentence':
        return Icons.extension_rounded;
      default:
        return Icons.bolt_rounded;
    }
  }

  Color _categoryColor(String category) {
    switch (category) {
      case 'Lesson':
        return AppTheme.primarySeed;
      case 'Speaking':
        return AppTheme.accentCoral;
      case 'Phone Call':
        return AppTheme.irisViolet;
      case 'Pronunciation':
        return AppTheme.skyCyan;
      case 'Quiz':
        return AppTheme.warmAmber;
      case 'Vocabulary':
        return AppTheme.successGreen;
      case 'Voice Chat':
        return AppTheme.tealAccent;
      default:
        return AppTheme.primarySeed;
    }
  }

  String _formatTimestamp(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return 'Recent';
    final now = DateTime.now();
    final sameDay = dt.year == now.year && dt.month == now.month && dt.day == now.day;
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    if (sameDay) return 'Today · $hh:$mm';
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$d/$m · $hh:$mm';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final progress = widget.appState.progress;
    final masteryPct = (widget.appState.overallMasteryRatio * 100).round();
    final avgPron = widget.appState.averagePronunciationScore;
    final history = _historyFilter == 'All'
        ? progress.learningHistory
        : progress.learningHistory
            .where((e) => e.category == _historyFilter)
            .toList();

    final skillRows = <_SkillMetric>[
      _SkillMetric(
        label: 'Structured Lessons',
        done: progress.completedLessonIds.length,
        total: LearningContent.lessons.length,
        color: AppTheme.primarySeed,
      ),
      _SkillMetric(
        label: 'Daily Speaking',
        done: progress.completedSpeakingIds.length,
        total: LearningContent.speakingTopics.length,
        color: AppTheme.accentCoral,
      ),
      _SkillMetric(
        label: 'Telephone Role-Play',
        done: progress.completedCallIds.length,
        total: LearningContent.phoneScenarios.length,
        color: AppTheme.irisViolet,
      ),
      _SkillMetric(
        label: 'Pronunciation Drills',
        done: progress.completedPronunciationIds.length,
        total: LearningContent.pronunciationDrills.length,
        color: AppTheme.skyCyan,
      ),
      _SkillMetric(
        label: 'Vocabulary Mastered',
        done: progress.masteredWordIds.length,
        total: LearningContent.vocabulary.length,
        color: AppTheme.successGreen,
      ),
      _SkillMetric(
        label: 'Sentence Syntax',
        done: progress.completedSentenceIds.length,
        total: LearningContent.sentenceChallenges.length,
        color: AppTheme.warmAmber,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Progress Dashboard',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          GradientCard(
            gradient: AppTheme.heroGradient,
            shadowColor: AppTheme.primarySeed,
            borderRadius: 24,
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'OVERALL PERFORMANCE',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${progress.totalXp} Total XP',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${progress.streakDays}-day streak (Best ${progress.longestStreakDays}d) · ${progress.activeDaysCount} active days',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                ProgressRing(
                  progress: widget.appState.overallMasteryRatio,
                  size: 84,
                  strokeWidth: 8,
                  centerText: '$masteryPct%',
                  subText: 'Mastery',
                  color: Colors.white,
                  trackColor: Colors.white24,
                  textColor: Colors.white,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: StatPill(
                  icon: Icons.quiz_rounded,
                  value: '${progress.bestQuizScore}%',
                  label: 'Best Quiz',
                  color: AppTheme.warmAmber,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatPill(
                  icon: Icons.spatial_audio_off_rounded,
                  value: '$avgPron%',
                  label: 'Avg Clarity',
                  color: AppTheme.skyCyan,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatPill(
                  icon: Icons.graphic_eq_rounded,
                  value: '${progress.completedVoiceSessions}',
                  label: 'AI Chats',
                  color: AppTheme.successGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          const SectionHeader(title: 'Skill Breakdown'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: skillRows.map((row) {
                  final ratio =
                      row.total == 0 ? 0.0 : (row.done / row.total).clamp(0.0, 1.0);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              row.label,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13.5,
                              ),
                            ),
                            Text(
                              '${row.done}/${row.total}',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 12.5,
                                color: row.color,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: ratio,
                            minHeight: 7,
                            color: row.color,
                            backgroundColor: row.color.withValues(alpha: 0.14),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 22),
          const SectionHeader(title: '7-Day XP Performance'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: XpChart(
                entries: widget.appState.lastSevenDaysXp,
                goal: progress.dailyXpGoal,
              ),
            ),
          ),
          const SizedBox(height: 22),
          SectionHeader(
            title: 'Learning History (${history.length})',
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final f = _filters[index];
                return FilterChip(
                  label: Text(f),
                  selected: _historyFilter == f,
                  onSelected: (_) => setState(() => _historyFilter = f),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          if (history.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(
                      Icons.history_rounded,
                      size: 36,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No learning history yet',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Complete a lesson, quiz, call, or speaking session to see your activity timeline here.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            )
          else
            ...history.map((LearningHistoryEntry entry) {
              final accent = _categoryColor(entry.category);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    leading: IconBadge(
                      icon: _categoryIcon(entry.category),
                      color: accent,
                      size: 42,
                      iconSize: 20,
                      radius: 12,
                    ),
                    title: Text(
                      entry.title,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        '${entry.category} · ${entry.detail} · ${_formatTimestamp(entry.timestampIso)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    trailing: entry.xpEarned > 0
                        ? Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.successGreen.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '+${entry.xpEarned} XP',
                              style: const TextStyle(
                                color: AppTheme.successGreen,
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                          )
                        : null,
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _SkillMetric {
  const _SkillMetric({
    required this.label,
    required this.done,
    required this.total,
    required this.color,
  });

  final String label;
  final int done;
  final int total;
  final Color color;
}

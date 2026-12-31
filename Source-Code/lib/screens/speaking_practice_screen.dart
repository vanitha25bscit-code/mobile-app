import 'package:material_ui/material_ui.dart';

import '../data/learning_content.dart';
import '../models/learning_models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_card.dart';
import '../widgets/icon_badge.dart';
import 'speaking_session_screen.dart';

class SpeakingPracticeScreen extends StatefulWidget {
  const SpeakingPracticeScreen({
    super.key,
    required this.appState,
    this.initialDifficulty = 'All',
  });

  final AppState appState;
  final String initialDifficulty;

  @override
  State<SpeakingPracticeScreen> createState() => _SpeakingPracticeScreenState();
}

class _SpeakingPracticeScreenState extends State<SpeakingPracticeScreen> {
  late String _selectedDifficulty;

  static const List<String> _filters = <String>[
    'All',
    ...CallDifficulty.all,
    'Saved',
  ];

  @override
  void initState() {
    super.initState();
    _selectedDifficulty = widget.initialDifficulty;
  }

  Color _difficultyColor(String difficulty) {
    switch (difficulty) {
      case CallDifficulty.beginner:
        return AppTheme.successGreen;
      case CallDifficulty.intermediate:
        return AppTheme.primarySeed;
      case CallDifficulty.advanced:
        return AppTheme.irisViolet;
      default:
        return AppTheme.primarySeed;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final completed = widget.appState.progress.completedSpeakingIds;
    final bookmarked = widget.appState.progress.bookmarkedSpeakingIds;
    final total = LearningContent.speakingTopics.length;
    final topics = _selectedDifficulty == 'All'
        ? LearningContent.speakingTopics
        : (_selectedDifficulty == 'Saved'
            ? LearningContent.speakingTopics
                .where((t) => bookmarked.contains(t.id))
                .toList()
            : LearningContent.speakingTopics
                .where((t) => t.difficulty == _selectedDifficulty)
                .toList());

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Daily Speaking',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          GradientCard(
            gradient: AppTheme.sunsetGradient,
            shadowColor: AppTheme.accentCoral,
            padding: const EdgeInsets.all(18),
            borderRadius: 24,
            child: Row(
              children: [
                const IconBadge(
                  icon: Icons.record_voice_over_rounded,
                  gradient: LinearGradient(
                    colors: <Color>[Color(0x44FFFFFF), Color(0x22FFFFFF)],
                  ),
                  size: 50,
                  iconSize: 26,
                  radius: 15,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Daily English Speaking',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${completed.length} of $total topics practiced · Beginner to Advanced',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final diff = _filters[index];
                final count = diff == 'All'
                    ? total
                    : (diff == 'Saved'
                        ? bookmarked.length
                        : LearningContent.speakingTopics
                            .where((t) => t.difficulty == diff)
                            .length);
                return FilterChip(
                  label: Text('$diff ($count)'),
                  selected: _selectedDifficulty == diff,
                  onSelected: (_) => setState(() => _selectedDifficulty = diff),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          ...topics.map((topic) {
            final isDone = completed.contains(topic.id);
            final isSaved = bookmarked.contains(topic.id);
            final accent = _difficultyColor(topic.difficulty);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => SpeakingSessionScreen(
                          topic: topic,
                          appState: widget.appState,
                        ),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconBadge(
                          icon: isDone
                              ? Icons.check_circle_rounded
                              : Icons.mic_rounded,
                          color: accent,
                          size: 48,
                          iconSize: 23,
                          radius: 15,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: accent.withValues(alpha: 0.13),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '${topic.difficulty} · ${topic.cefr}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: accent,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    '${topic.durationMinutes} min · +${topic.xpReward} XP',
                                    style: Theme.of(context).textTheme.labelSmall,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                topic.title,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                topic.subtitle,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      height: 1.38,
                                    ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                topic.situation,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: scheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          tooltip: isSaved ? 'Remove bookmark' : 'Bookmark topic',
                          onPressed: () async {
                            await widget.appState
                                .toggleBookmarkedSpeaking(topic.id);
                            if (mounted) setState(() {});
                          },
                          icon: Icon(
                            isSaved
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_outline_rounded,
                            color: isSaved
                                ? scheme.secondary
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../data/learning_content.dart';
import '../providers/app_state.dart';
import 'flashcards_screen.dart';
import 'quiz_screen.dart';
import 'sentence_builder_screen.dart';

class PracticeScreen extends StatelessWidget {
  const PracticeScreen({super.key, required this.appState});

  final AppState appState;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final progress = appState.progress;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Practice Lab',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          Text(
            'Sharpen vocabulary, grammar, and fluency with bite-sized interactive drills.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.4,
                ),
          ),
          const SizedBox(height: 18),
          _PracticeTile(
            icon: Icons.quiz_rounded,
            color: scheme.primary,
            title: 'Interactive Quiz',
            subtitle: 'Test Vocabulary, Grammar & Idioms with instant feedback and explanations.',
            metric: 'Best: ${progress.bestQuizScore}% · ${progress.quizzesCompleted} taken',
            actionLabel: 'Start quiz',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => QuizScreen(appState: appState)),
            ),
          ),
          const SizedBox(height: 14),
          _PracticeTile(
            icon: Icons.style_rounded,
            color: scheme.secondary,
            title: 'Smart Flashcards',
            subtitle: 'Flip cards for IPA pronunciation, meaning, examples, and track mastery.',
            metric: '${progress.masteredWordIds.length}/${LearningContent.vocabulary.length} mastered',
            actionLabel: 'Review cards',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => FlashcardsScreen(appState: appState)),
            ),
          ),
          const SizedBox(height: 14),
          _PracticeTile(
            icon: Icons.extension_rounded,
            color: scheme.tertiary,
            title: 'Sentence Builder',
            subtitle: 'Assemble natural English sentences by arranging word tokens in order.',
            metric: '${progress.completedSentenceIds.length}/${LearningContent.sentenceChallenges.length} solved',
            actionLabel: 'Build sentences',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => SentenceBuilderScreen(appState: appState)),
            ),
          ),
          const SizedBox(height: 22),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.tips_and_updates_rounded, color: scheme.onPrimaryContainer),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Daily Fluency Tip',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Read every flashcard example sentence aloud twice to train natural rhythm and pronunciation.',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                height: 1.4,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PracticeTile extends StatelessWidget {
  const _PracticeTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.metric,
    required this.actionLabel,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String metric;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(icon, color: color, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          metric,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.4,
                    ),
              ),
              const SizedBox(height: 14),
              FilledButton.tonalIcon(
                onPressed: onTap,
                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                label: Text(actionLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../data/learning_content.dart';
import '../providers/app_state.dart';
import '../services/audio_recording_service.dart';
import '../theme/app_theme.dart';
import '../widgets/audio_recorder_card.dart';
import '../widgets/gradient_card.dart';
import '../widgets/icon_badge.dart';
import 'bookmarks_screen.dart';
import 'daily_vocab_screen.dart';
import 'flashcards_screen.dart';
import 'phone_practice_screen.dart';
import 'pronunciation_screen.dart';
import 'quiz_screen.dart';
import 'sentence_builder_screen.dart';
import 'speaking_practice_screen.dart';
import 'voice_chat_screen.dart';

class PracticeScreen extends StatelessWidget {
  const PracticeScreen({super.key, required this.appState});

  final AppState appState;

  void _openRecorderSheet(BuildContext context) {
    final service = AudioRecordingService();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AudioRecorderCard(
                recordingService: service,
                title: 'Voice Recorder Studio',
                subtitle:
                    'Record your spoken English, play back any take, or delete recordings anytime.',
              ),
            ],
          ),
        );
      },
    ).whenComplete(() => service.dispose());
  }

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
          GradientCard(
            gradient: AppTheme.oceanGradient,
            shadowColor: AppTheme.skyCyan,
            padding: const EdgeInsets.all(18),
            borderRadius: 24,
            child: Row(
              children: [
                const IconBadge(
                  icon: Icons.bolt_rounded,
                  gradient: LinearGradient(
                    colors: <Color>[Color(0x44FFFFFF), Color(0x22FFFFFF)],
                  ),
                  size: 48,
                  iconSize: 26,
                  radius: 15,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Build daily fluency',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${progress.totalXp} XP earned · ${progress.streakDays}-day streak',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _PracticeTile(
            icon: Icons.quiz_rounded,
            gradient: AppTheme.indigoGradient,
            color: AppTheme.primarySeed,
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
            gradient: AppTheme.sunsetGradient,
            color: AppTheme.accentCoral,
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
            gradient: AppTheme.emeraldGradient,
            color: AppTheme.successGreen,
            title: 'Sentence Builder',
            subtitle: 'Assemble natural English sentences by arranging word tokens in order.',
            metric: '${progress.completedSentenceIds.length}/${LearningContent.sentenceChallenges.length} solved',
            actionLabel: 'Build sentences',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => SentenceBuilderScreen(appState: appState)),
            ),
          ),
          const SizedBox(height: 14),
          _PracticeTile(
            icon: Icons.phone_in_talk_rounded,
            gradient: AppTheme.violetGradient,
            color: AppTheme.irisViolet,
            title: 'Telephone Conversations',
            subtitle: 'Realistic Live AI Role-Play & guided calls across Personal, Educational & Professional contexts.',
            metric: '${progress.completedCallIds.length}/${LearningContent.phoneScenarios.length} calls · Live AI + Guided',
            actionLabel: 'Practice calls',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => PhonePracticeScreen(appState: appState),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _PracticeTile(
            icon: Icons.record_voice_over_rounded,
            gradient: AppTheme.sunsetGradient,
            color: AppTheme.accentCoral,
            title: 'Daily Speaking Practice',
            subtitle: 'Guided aloud phrases, timed speaking prompts & self-checks across 3 levels.',
            metric: '${progress.completedSpeakingIds.length}/${LearningContent.speakingTopics.length} topics · 3 levels',
            actionLabel: 'Start speaking',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SpeakingPracticeScreen(appState: appState),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _PracticeTile(
            icon: Icons.graphic_eq_rounded,
            gradient: AppTheme.heroGradient,
            color: AppTheme.primarySeed,
            title: 'Real-Time AI Voice Chat',
            subtitle: 'Speak freely in English and hear intelligent spoken replies with live grammar tips.',
            metric: '${progress.completedVoiceSessions} voice sessions · 4 AI partners',
            actionLabel: 'Start voice chat',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => VoiceChatScreen(appState: appState),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _PracticeTile(
            icon: Icons.spatial_audio_off_rounded,
            gradient: AppTheme.oceanGradient,
            color: AppTheme.skyCyan,
            title: 'Pronunciation Coach',
            subtitle: 'Practice tricky English sounds with instant word-level feedback & corrections.',
            metric: '${progress.completedPronunciationIds.length}/${LearningContent.pronunciationDrills.length} drills mastered',
            actionLabel: 'Check pronunciation',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => PronunciationScreen(appState: appState),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _PracticeTile(
            icon: Icons.auto_awesome_rounded,
            gradient: AppTheme.sunsetGradient,
            color: AppTheme.accentCoral,
            title: 'Daily English Vocabulary',
            subtitle: 'Learn 5 curated daily words with meanings, examples, and AI voice playback.',
            metric: '${progress.masteredWordIds.length}/${LearningContent.vocabulary.length} mastered',
            actionLabel: 'Open daily words',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => DailyVocabScreen(appState: appState),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _PracticeTile(
            icon: Icons.mic_none_rounded,
            gradient: AppTheme.emeraldGradient,
            color: AppTheme.successGreen,
            title: 'Voice Recorder Studio',
            subtitle: 'Record your English speech, play back takes, and delete recordings anytime.',
            metric: 'Record · Stop · Playback · Delete',
            actionLabel: 'Open recorder',
            onTap: () => _openRecorderSheet(context),
          ),
          const SizedBox(height: 14),
          _PracticeTile(
            icon: Icons.bookmarks_rounded,
            gradient: AppTheme.sunsetGradient,
            color: AppTheme.accentCoral,
            title: 'Saved Bookmarks',
            subtitle: 'Quickly revisit your favorite phone calls, speaking topics, and saved vocabulary.',
            metric: '${appState.totalBookmarksCount} saved items',
            actionLabel: 'Open bookmarks',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => BookmarksScreen(appState: appState),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Row(
                children: [
                  const IconBadge(
                    icon: Icons.tips_and_updates_rounded,
                    color: AppTheme.warmAmber,
                    size: 46,
                    iconSize: 23,
                    radius: 14,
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
    required this.gradient,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.metric,
    required this.actionLabel,
    required this.onTap,
  });

  final IconData icon;
  final Gradient gradient;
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
                  IconBadge(
                    icon: icon,
                    gradient: gradient,
                    size: 50,
                    iconSize: 25,
                    radius: 15,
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
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            metric,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: color,
                            ),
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
                      height: 1.42,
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

import 'package:material_ui/material_ui.dart';

import '../data/learning_content.dart';
import '../models/learning_models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/category_card.dart';
import '../widgets/gradient_card.dart';
import '../widgets/icon_badge.dart';
import '../widgets/progress_ring.dart';
import '../widgets/section_header.dart';
import '../widgets/stat_pill.dart';
import '../widgets/streak_reminder_card.dart';
import '../widgets/xp_chart.dart';
import 'lesson_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.appState,
    required this.onNavigateTab,
    required this.onOpenCategory,
    required this.onOpenQuiz,
    required this.onOpenFlashcards,
    required this.onOpenSentenceBuilder,
    required this.onOpenPhonePractice,
    required this.onOpenSpeakingPractice,
    required this.onOpenVoiceChat,
    required this.onOpenPronunciation,
    required this.onOpenDailyVocab,
    required this.onOpenProgressDashboard,
    required this.onOpenBookmarks,
  });

  final AppState appState;
  final ValueChanged<int> onNavigateTab;
  final ValueChanged<String> onOpenCategory;
  final VoidCallback onOpenQuiz;
  final VoidCallback onOpenFlashcards;
  final VoidCallback onOpenSentenceBuilder;
  final ValueChanged<String> onOpenPhonePractice;
  final ValueChanged<String> onOpenSpeakingPractice;
  final VoidCallback onOpenVoiceChat;
  final VoidCallback onOpenPronunciation;
  final VoidCallback onOpenDailyVocab;
  final VoidCallback onOpenProgressDashboard;
  final VoidCallback onOpenBookmarks;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final chars = parts.take(2).map((p) => p[0].toUpperCase()).join();
    return chars.isEmpty ? 'CL' : chars;
  }

  double _lessonCategoryProgress(String category) {
    final total = LearningContent.lessons.where((l) => l.category == category);
    if (total.isEmpty) return 0;
    final done = total
        .where((l) => appState.progress.completedLessonIds.contains(l.id))
        .length;
    return done / total.length;
  }

  String _lessonCategorySubtitle(String category) {
    final total = LearningContent.lessons.where((l) => l.category == category);
    final done = total
        .where((l) => appState.progress.completedLessonIds.contains(l.id))
        .length;
    return '$done/${total.length} lessons';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final progress = appState.progress;
    final nextLesson = appState.nextRecommendedLesson;
    final wordOfDay = LearningContent.wordOfTheDay();
    final isSaved = progress.savedWordIds.contains(wordOfDay.id);
    final goalPct = (appState.dailyGoalRatio * 100).round();

    final vocabTotal = LearningContent.vocabulary.length;
    final masteredCount = progress.masteredWordIds.length;
    final sentenceTotal = LearningContent.sentenceChallenges.length;
    final sentenceDone = progress.completedSentenceIds.length;

    final categories = <_CategoryItem>[
      _CategoryItem(
        icon: Icons.forum_rounded,
        title: 'Speaking & Daily',
        subtitle: _lessonCategorySubtitle('Daily'),
        progress: _lessonCategoryProgress('Daily'),
        color: scheme.primary,
        onTap: () => onOpenCategory('Daily'),
      ),
      _CategoryItem(
        icon: Icons.business_center_rounded,
        title: 'Business English',
        subtitle: _lessonCategorySubtitle('Business'),
        progress: _lessonCategoryProgress('Business'),
        color: const Color(0xFF0E7490),
        onTap: () => onOpenCategory('Business'),
      ),
      _CategoryItem(
        icon: Icons.extension_rounded,
        title: 'Grammar & Syntax',
        subtitle: '$sentenceDone/$sentenceTotal drills',
        progress: sentenceTotal == 0 ? 0 : sentenceDone / sentenceTotal,
        color: AppTheme.successGreen,
        onTap: onOpenSentenceBuilder,
      ),
      _CategoryItem(
        icon: Icons.menu_book_rounded,
        title: 'Vocabulary',
        subtitle: '$vocabTotal words & idioms',
        progress: vocabTotal == 0 ? 0 : progress.savedWordIds.length / vocabTotal,
        color: AppTheme.accentCoral,
        onTap: () => onNavigateTab(3),
      ),
      _CategoryItem(
        icon: Icons.style_rounded,
        title: 'Smart Flashcards',
        subtitle: '$masteredCount/$vocabTotal mastered',
        progress: vocabTotal == 0 ? 0 : masteredCount / vocabTotal,
        color: AppTheme.warmAmber,
        onTap: onOpenFlashcards,
      ),
      _CategoryItem(
        icon: Icons.quiz_rounded,
        title: 'Skill Quizzes',
        subtitle: 'Best ${progress.bestQuizScore}%',
        progress: progress.bestQuizScore / 100.0,
        color: const Color(0xFF7C3AED),
        onTap: onOpenQuiz,
      ),
    ];

    final dailyGoals = <_DailyGoalItem>[
      _DailyGoalItem(
        label: 'Complete at least 1 lesson',
        done: progress.completedLessonIds.isNotEmpty,
      ),
      _DailyGoalItem(
        label: 'Master 3 vocabulary cards',
        done: masteredCount >= 3,
      ),
      _DailyGoalItem(
        label: 'Reach ${progress.dailyXpGoal} XP today',
        done: progress.todayXp >= progress.dailyXpGoal,
      ),
    ];

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          _UserProfileHeader(
            greeting: _greeting(),
            name: progress.learnerName,
            initials: _initials(progress.learnerName),
            subtitle: appState.userEmail.isNotEmpty
                ? appState.userEmail
                : (appState.isGuest ? 'Guest learner' : 'CalloraLang Learner'),
            levelCode: progress.targetLevel,
            hasActiveStreak: progress.streakDays > 0,
            isDark: isDark,
            onOpenProfile: () => onNavigateTab(4),
            onToggleTheme: () => appState.setThemeMode(
              isDark ? ThemeMode.light : ThemeMode.dark,
            ),
          ),
          const SizedBox(height: 18),
          GradientCard(
            gradient: AppTheme.heroGradient,
            shadowColor: AppTheme.primarySeed,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'CONTINUE LEARNING',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        nextLesson.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${nextLesson.level} · ${nextLesson.durationMinutes} min · +${nextLesson.xpReward} XP',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => LessonDetailScreen(
                                lesson: nextLesson,
                                appState: appState,
                              ),
                            ),
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: scheme.primary,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                        ),
                        icon: const Icon(Icons.play_arrow_rounded, size: 20),
                        label: const Text(
                          'Start lesson',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                ProgressRing(
                  progress: appState.dailyGoalRatio,
                  size: 86,
                  strokeWidth: 8,
                  centerText: '$goalPct%',
                  subText: 'Daily',
                  color: Colors.white,
                  trackColor: Colors.white24,
                  textColor: Colors.white,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          StreakReminderCard(
            appState: appState,
            onStartPractice: () => onNavigateTab(2),
            onEditReminder: () => onNavigateTab(4),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: StatPill(
                  icon: Icons.local_fire_department_rounded,
                  value: '${progress.streakDays}d',
                  label: 'Streak',
                  color: scheme.secondary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatPill(
                  icon: Icons.bolt_rounded,
                  value: '${progress.totalXp}',
                  label: 'Total XP',
                  color: scheme.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatPill(
                  icon: Icons.check_circle_rounded,
                  value:
                      '${progress.completedLessonIds.length}/${LearningContent.lessons.length}',
                  label: 'Lessons',
                  color: scheme.tertiary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          SectionHeader(
            title: 'Learning Categories',
            actionLabel: 'View path',
            onAction: () => onOpenCategory('All'),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.08,
            ),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final item = categories[index];
              return CategoryCard(
                icon: item.icon,
                title: item.title,
                subtitle: item.subtitle,
                progress: item.progress,
                accentColor: item.color,
                onTap: item.onTap,
              );
            },
          ),
          const SizedBox(height: 22),
          SectionHeader(
            title: 'Real-Time AI Voice Chat',
            actionLabel: 'Start call',
            onAction: onOpenVoiceChat,
          ),
          const SizedBox(height: 8),
          Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onOpenVoiceChat,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const IconBadge(
                      icon: Icons.graphic_eq_rounded,
                      gradient: AppTheme.heroGradient,
                      size: 48,
                      iconSize: 24,
                      radius: 14,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Speak naturally with AI Coach',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '4 voice partners · Live STT + spoken replies · ${progress.completedVoiceSessions} sessions',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          SectionHeader(
            title: 'Pronunciation Practice',
            actionLabel: 'Open coach',
            onAction: onOpenPronunciation,
          ),
          const SizedBox(height: 8),
          Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onOpenPronunciation,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const IconBadge(
                      icon: Icons.spatial_audio_off_rounded,
                      gradient: AppTheme.oceanGradient,
                      size: 48,
                      iconSize: 24,
                      radius: 14,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Instant Feedback & Fixes',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${progress.completedPronunciationIds.length}/${LearningContent.pronunciationDrills.length} drills mastered · IPA + mouth tips',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          SectionHeader(
            title: 'Telephone Conversation Practice',
            actionLabel: 'All calls',
            onAction: () => onOpenPhonePractice('All'),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const IconBadge(
                        icon: Icons.phone_in_talk_rounded,
                        gradient: AppTheme.violetGradient,
                        size: 46,
                        iconSize: 23,
                        radius: 14,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Speak naturally on calls',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${progress.completedCallIds.length}/${LearningContent.phoneScenarios.length} scenarios completed',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ...CallDifficulty.all.map((diff) {
                        return ActionChip(
                          avatar: const Icon(Icons.call_rounded, size: 16),
                          label: Text(diff),
                          onPressed: () => onOpenPhonePractice(diff),
                        );
                      }),
                      ...CallCategory.all.map((cat) {
                        return ActionChip(
                          avatar: const Icon(Icons.label_outline_rounded, size: 16),
                          label: Text(cat),
                          onPressed: () => onOpenPhonePractice('cat:$cat'),
                        );
                      }),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          SectionHeader(
            title: 'Daily Speaking Practice',
            actionLabel: 'All topics',
            onAction: () => onOpenSpeakingPractice('All'),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const IconBadge(
                        icon: Icons.record_voice_over_rounded,
                        gradient: AppTheme.sunsetGradient,
                        size: 46,
                        iconSize: 23,
                        radius: 14,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Daily Speaking Habit',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${progress.completedSpeakingIds.length}/${LearningContent.speakingTopics.length} topics completed',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: CallDifficulty.all.map((diff) {
                      return ActionChip(
                        avatar: const Icon(Icons.mic_rounded, size: 16),
                        label: Text(diff),
                        onPressed: () => onOpenSpeakingPractice(diff),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          const SectionHeader(title: "Today's Goals"),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  ...dailyGoals.map((goal) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Icon(
                            goal.done
                                ? Icons.check_circle_rounded
                                : Icons.radio_button_unchecked_rounded,
                            color: goal.done
                                ? AppTheme.successGreen
                                : scheme.onSurfaceVariant,
                            size: 22,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              goal.label,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    decoration: goal.done
                                        ? TextDecoration.lineThrough
                                        : null,
                                    color: goal.done
                                        ? scheme.onSurfaceVariant
                                        : null,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: appState.dailyGoalRatio,
                      minHeight: 7,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${progress.todayXp} / ${progress.dailyXpGoal} XP today',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          SectionHeader(
            title: 'Daily English Vocabulary',
            actionLabel: "Today's 5",
            onAction: onOpenDailyVocab,
          ),
          const SizedBox(height: 8),
          Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onOpenDailyVocab,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const IconBadge(
                      icon: Icons.auto_awesome_rounded,
                      gradient: AppTheme.sunsetGradient,
                      size: 48,
                      iconSize: 24,
                      radius: 14,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '5 Curated Words & Meanings',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'With voice playback & examples · ${progress.masteredWordIds.length}/$vocabTotal mastered',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          SectionHeader(
            title: 'Word of the Day',
            actionLabel: 'Dictionary',
            onAction: () => onNavigateTab(3),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              wordOfDay.word,
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${wordOfDay.phonetic}  ·  ${wordOfDay.partOfSpeech}',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: scheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      Chip(
                        label: Text(
                          wordOfDay.level,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        visualDensity: VisualDensity.compact,
                      ),
                      IconButton(
                        tooltip: isSaved ? 'Remove bookmark' : 'Bookmark word',
                        onPressed: () => appState.toggleSavedWord(wordOfDay.id),
                        icon: Icon(
                          isSaved ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
                          color: isSaved ? scheme.secondary : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    wordOfDay.definition,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.4),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '"${wordOfDay.example}"',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontStyle: FontStyle.italic,
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                  ),
                  if (wordOfDay.synonyms.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: wordOfDay.synonyms
                          .map((syn) => Chip(
                                label: Text(syn, style: const TextStyle(fontSize: 12)),
                                visualDensity: VisualDensity.compact,
                              ))
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          SectionHeader(
            title: 'Saved Bookmarks',
            actionLabel: 'View all (${appState.totalBookmarksCount})',
            onAction: onOpenBookmarks,
          ),
          const SizedBox(height: 8),
          Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onOpenBookmarks,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const IconBadge(
                      icon: Icons.bookmarks_rounded,
                      color: AppTheme.accentCoral,
                      size: 46,
                      iconSize: 22,
                      radius: 14,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Favorite Conversations & Vocabulary',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${progress.bookmarkedCallIds.length + progress.bookmarkedSpeakingIds.length} conversations · ${progress.savedWordIds.length} words saved',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          SectionHeader(
            title: 'Weekly Momentum',
            actionLabel: 'Dashboard',
            onAction: onOpenProgressDashboard,
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: XpChart(
                entries: appState.lastSevenDaysXp,
                goal: progress.dailyXpGoal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UserProfileHeader extends StatelessWidget {
  const _UserProfileHeader({
    required this.greeting,
    required this.name,
    required this.initials,
    required this.subtitle,
    required this.levelCode,
    required this.hasActiveStreak,
    required this.isDark,
    required this.onOpenProfile,
    required this.onToggleTheme,
  });

  final String greeting;
  final String name;
  final String initials;
  final String subtitle;
  final String levelCode;
  final bool hasActiveStreak;
  final bool isDark;
  final VoidCallback onOpenProfile;
  final VoidCallback onToggleTheme;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpenProfile,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
          child: Row(
            children: [
              Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.all(2.5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [scheme.primary, AppTheme.accentCoral],
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 23,
                      backgroundColor: scheme.primaryContainer,
                      child: Text(
                        initials,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: scheme.onPrimaryContainer,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  if (hasActiveStreak)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: AppTheme.successGreen,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Theme.of(context).cardTheme.color ?? Colors.white,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      greeting,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$levelCode · ${CefrLevel.label(levelCode).split(' ').first}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
              IconButton(
                tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
                onPressed: onToggleTheme,
                icon: Icon(
                  isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryItem {
  const _CategoryItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.progress,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final double progress;
  final Color color;
  final VoidCallback onTap;
}

class _DailyGoalItem {
  const _DailyGoalItem({required this.label, required this.done});

  final String label;
  final bool done;
}

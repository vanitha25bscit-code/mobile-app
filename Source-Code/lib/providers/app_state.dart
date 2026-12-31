import 'package:material_ui/material_ui.dart';

import '../data/learning_content.dart';
import '../models/learner_profile.dart';
import '../models/learning_models.dart';
import '../services/auth_service.dart';
import '../services/progress_store.dart';

/// Central reactive state controller for CalloraLang.
class AppState extends ChangeNotifier {
  AppState({ProgressStore? store, AuthService? authService})
      : _store = store ?? ProgressStore(),
        _authService = authService ?? AuthService();

  final ProgressStore _store;
  final AuthService _authService;
  LearnerProgress _progress = const LearnerProgress();
  bool _loaded = false;
  String _selectedLearnCategory = 'All';

  LearnerProgress get progress => _progress;
  bool get isLoaded => _loaded;
  String get selectedLearnCategory => _selectedLearnCategory;
  ThemeMode get themeMode => _progress.themeMode;
  bool get isAuthenticated => _progress.isAuthenticated;
  bool get isGuest => _progress.isGuest;
  String get userEmail => _progress.userEmail;

  Future<void> init() async {
    _progress = await _store.load();
    _reconcileDate();
    _loaded = true;
    notifyListeners();
  }

  String _dateKey(DateTime dt) {
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '${dt.year}-$m-$d';
  }

  void _reconcileDate() {
    final now = DateTime.now();
    final today = _dateKey(now);
    final yesterday = _dateKey(now.subtract(const Duration(days: 1)));
    final twoDaysAgo = _dateKey(now.subtract(const Duration(days: 2)));

    if (_progress.lastActiveDate.isEmpty) return;

    var updatedTodayXp = _progress.todayXp;
    var updatedStreak = _progress.streakDays;
    var updatedFreeze = _progress.streakFreezeAvailable;

    if (_progress.lastActiveDate != today) {
      updatedTodayXp = 0;
      if (_progress.lastActiveDate == yesterday) {
        // Streak stays intact; waiting for today's activity.
      } else if (_progress.lastActiveDate == twoDaysAgo &&
          _progress.streakFreezeAvailable &&
          _progress.streakDays > 0) {
        // Consume 1 streak freeze to protect a 1-day gap.
        updatedFreeze = false;
      } else {
        updatedStreak = 0;
      }
      _progress = _progress.copyWith(
        todayXp: updatedTodayXp,
        streakDays: updatedStreak,
        streakFreezeAvailable: updatedFreeze,
      );
    }
  }

  void _awardXp(int amount) {
    if (amount <= 0) return;
    final now = DateTime.now();
    final today = _dateKey(now);
    final yesterday = _dateKey(now.subtract(const Duration(days: 1)));
    final twoDaysAgo = _dateKey(now.subtract(const Duration(days: 2)));

    final isSameDay = _progress.lastActiveDate == today;
    final isConsecutive = _progress.lastActiveDate == yesterday ||
        (_progress.lastActiveDate == twoDaysAgo && _progress.streakDays > 0);

    final nextStreak = isSameDay
        ? (_progress.streakDays == 0 ? 1 : _progress.streakDays)
        : (isConsecutive ? _progress.streakDays + 1 : 1);

    final nextLongest = nextStreak > _progress.longestStreakDays
        ? nextStreak
        : _progress.longestStreakDays;
    final nextActiveDays =
        isSameDay ? _progress.activeDaysCount : _progress.activeDaysCount + 1;
    final nextFreeze =
        nextStreak >= 7 ? true : _progress.streakFreezeAvailable;

    final nextWeekly = Map<String, int>.from(_progress.weeklyXp);
    nextWeekly[today] = (nextWeekly[today] ?? 0) + amount;

    _progress = _progress.copyWith(
      totalXp: _progress.totalXp + amount,
      todayXp: (isSameDay ? _progress.todayXp : 0) + amount,
      streakDays: nextStreak,
      longestStreakDays: nextLongest,
      activeDaysCount: nextActiveDays,
      streakFreezeAvailable: nextFreeze,
      lastActiveDate: today,
      weeklyXp: nextWeekly,
    );
  }

  Future<void> _persist() async {
    notifyListeners();
    await _store.save(_progress);
  }

  void _appendHistory({
    required String title,
    required String category,
    required String detail,
    required int xpEarned,
    int? scorePercent,
  }) {
    final entry = LearningHistoryEntry(
      id: 'hist_${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      category: category,
      detail: detail,
      xpEarned: xpEarned,
      scorePercent: scorePercent,
      timestampIso: DateTime.now().toIso8601String(),
    );
    final next = <LearningHistoryEntry>[entry, ..._progress.learningHistory];
    if (next.length > 50) {
      next.removeRange(50, next.length);
    }
    _progress = _progress.copyWith(learningHistory: next);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _progress = _progress.copyWith(themeMode: mode);
    await _persist();
  }

  Future<void> updateLearnerName(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _progress = _progress.copyWith(learnerName: trimmed);
    if (_progress.userEmail.isNotEmpty) {
      await _authService.updateAccountName(
        email: _progress.userEmail,
        newName: trimmed,
      );
    }
    await _persist();
  }

  Future<void> updateProfileDetails({
    required String name,
    String? bio,
    String? nativeLanguage,
    String? learningGoal,
  }) async {
    final trimmedName = name.trim();
    _progress = _progress.copyWith(
      learnerName: trimmedName.isNotEmpty ? trimmedName : _progress.learnerName,
      bio: bio != null ? bio.trim() : _progress.bio,
      nativeLanguage: nativeLanguage ?? _progress.nativeLanguage,
      learningGoal: learningGoal ?? _progress.learningGoal,
    );
    if (trimmedName.isNotEmpty && _progress.userEmail.isNotEmpty) {
      await _authService.updateAccountName(
        email: _progress.userEmail,
        newName: trimmedName,
      );
    }
    await _persist();
  }

  Future<AuthResult> changePassword({required String newPassword}) {
    return _authService.resetPassword(
      email: _progress.userEmail,
      newPassword: newPassword,
    );
  }

  Future<void> setTargetLevel(String level) async {
    _progress = _progress.copyWith(targetLevel: level);
    await _persist();
  }

  Future<void> setDailyXpGoal(int goal) async {
    _progress = _progress.copyWith(dailyXpGoal: goal.clamp(20, 200));
    await _persist();
  }

  Future<void> setReminderEnabled(bool enabled) async {
    _progress = _progress.copyWith(reminderEnabled: enabled);
    await _persist();
  }

  Future<void> setReminderTime(int hour, int minute) async {
    _progress = _progress.copyWith(
      reminderHour: hour.clamp(0, 23),
      reminderMinute: minute.clamp(0, 59),
    );
    await _persist();
  }

  bool get isDailyGoalMetToday =>
      _progress.todayXp >= _progress.dailyXpGoal && _progress.dailyXpGoal > 0;

  bool get isReminderDueNow {
    if (!_progress.reminderEnabled || isDailyGoalMetToday) return false;
    final now = DateTime.now();
    final nowMins = now.hour * 60 + now.minute;
    final targetMins = _progress.reminderHour * 60 + _progress.reminderMinute;
    return nowMins >= targetMins;
  }

  String get formattedReminderTime {
    final h = _progress.reminderHour;
    final m = _progress.reminderMinute.toString().padLeft(2, '0');
    final period = h >= 12 ? 'PM' : 'AM';
    final hour12 = h % 12 == 0 ? 12 : h % 12;
    return '$hour12:$m $period';
  }

  void setLearnCategory(String category) {
    if (_selectedLearnCategory == category) return;
    _selectedLearnCategory = category;
    notifyListeners();
  }

  Future<AuthResult> signUp({
    required String name,
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    final result = await _authService.signUp(
      name: name,
      email: email,
      password: password,
    );
    if (result.success && result.account != null) {
      _progress = _progress.copyWith(
        learnerName: result.account!.name,
        userEmail: result.account!.email,
        isAuthenticated: true,
        isGuest: false,
      );
      if (rememberMe) {
        await _persist();
      } else {
        notifyListeners();
      }
    }
    return result;
  }

  Future<AuthResult> signIn({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    final result = await _authService.signIn(
      email: email,
      password: password,
    );
    if (result.success && result.account != null) {
      _progress = _progress.copyWith(
        learnerName: result.account!.name,
        userEmail: result.account!.email,
        isAuthenticated: true,
        isGuest: false,
      );
      if (rememberMe) {
        await _persist();
      } else {
        notifyListeners();
      }
    }
    return result;
  }

  Future<AuthResult> resetPassword({
    required String email,
    required String newPassword,
  }) {
    return _authService.resetPassword(email: email, newPassword: newPassword);
  }

  Future<void> continueAsGuest() async {
    _progress = _progress.copyWith(
      learnerName: _progress.learnerName.trim().isEmpty ? 'Guest Learner' : _progress.learnerName,
      userEmail: '',
      isAuthenticated: true,
      isGuest: true,
    );
    await _persist();
  }

  Future<void> signOut() async {
    _progress = _progress.copyWith(
      isAuthenticated: false,
      isGuest: false,
    );
    await _persist();
  }

  Future<void> markLessonOpened(String lessonId) async {
    if (_progress.lastLessonId == lessonId) return;
    _progress = _progress.copyWith(lastLessonId: lessonId);
    await _persist();
  }

  Future<bool> completeLesson(Lesson lesson) async {
    final alreadyDone = _progress.completedLessonIds.contains(lesson.id);
    final nextSet = Set<String>.from(_progress.completedLessonIds)..add(lesson.id);
    _progress = _progress.copyWith(
      completedLessonIds: nextSet,
      lastLessonId: lesson.id,
    );
    if (!alreadyDone) {
      _awardXp(lesson.xpReward);
    }
    _appendHistory(
      title: lesson.title,
      category: 'Lesson',
      detail: '${lesson.level} · ${lesson.category}',
      xpEarned: alreadyDone ? 0 : lesson.xpReward,
    );
    await _persist();
    return !alreadyDone;
  }

  Future<void> toggleSavedWord(String wordId) async {
    final nextSet = Set<String>.from(_progress.savedWordIds);
    if (nextSet.contains(wordId)) {
      nextSet.remove(wordId);
    } else {
      nextSet.add(wordId);
    }
    _progress = _progress.copyWith(savedWordIds: nextSet);
    await _persist();
  }

  Future<void> toggleBookmarkedCall(String callId) async {
    final nextSet = Set<String>.from(_progress.bookmarkedCallIds);
    if (nextSet.contains(callId)) {
      nextSet.remove(callId);
    } else {
      nextSet.add(callId);
    }
    _progress = _progress.copyWith(bookmarkedCallIds: nextSet);
    await _persist();
  }

  Future<void> toggleBookmarkedSpeaking(String topicId) async {
    final nextSet = Set<String>.from(_progress.bookmarkedSpeakingIds);
    if (nextSet.contains(topicId)) {
      nextSet.remove(topicId);
    } else {
      nextSet.add(topicId);
    }
    _progress = _progress.copyWith(bookmarkedSpeakingIds: nextSet);
    await _persist();
  }

  Future<void> setWordMastered(String wordId, bool mastered) async {
    final wasMastered = _progress.masteredWordIds.contains(wordId);
    final nextSet = Set<String>.from(_progress.masteredWordIds);
    if (mastered) {
      nextSet.add(wordId);
    } else {
      nextSet.remove(wordId);
    }
    _progress = _progress.copyWith(masteredWordIds: nextSet);
    if (mastered && !wasMastered) {
      _awardXp(10);
      final wordMatch =
          LearningContent.vocabulary.where((w) => w.id == wordId);
      final wordTitle = wordMatch.isNotEmpty ? wordMatch.first.word : wordId;
      _appendHistory(
        title: wordTitle,
        category: 'Vocabulary',
        detail: 'Marked word mastered',
        xpEarned: 10,
      );
    }
    await _persist();
  }

  Future<void> recordQuizResult({
    required int score,
    required int total,
  }) async {
    final percent = total == 0 ? 0 : ((score / total) * 100).round();
    final xpEarned = (score * 8) + (percent >= 80 ? 15 : 0);
    _progress = _progress.copyWith(
      quizzesCompleted: _progress.quizzesCompleted + 1,
      bestQuizScore: percent > _progress.bestQuizScore ? percent : _progress.bestQuizScore,
    );
    _awardXp(xpEarned);
    _appendHistory(
      title: 'Fluency Quiz ($score/$total)',
      category: 'Quiz',
      detail: '$percent% score',
      xpEarned: xpEarned,
      scorePercent: percent,
    );
    await _persist();
  }

  Future<bool> completeSentence(String sentenceId) async {
    final alreadyDone = _progress.completedSentenceIds.contains(sentenceId);
    final nextSet = Set<String>.from(_progress.completedSentenceIds)..add(sentenceId);
    _progress = _progress.copyWith(completedSentenceIds: nextSet);
    if (!alreadyDone) {
      _awardXp(15);
    }
    _appendHistory(
      title: 'Sentence Builder',
      category: 'Sentence',
      detail: 'Solved syntax challenge',
      xpEarned: alreadyDone ? 0 : 15,
    );
    await _persist();
    return !alreadyDone;
  }

  Future<bool> completePhoneCall(PhoneScenario scenario) async {
    final alreadyDone = _progress.completedCallIds.contains(scenario.id);
    final nextSet = Set<String>.from(_progress.completedCallIds)..add(scenario.id);
    _progress = _progress.copyWith(completedCallIds: nextSet);
    if (!alreadyDone) {
      _awardXp(scenario.xpReward);
    }
    _appendHistory(
      title: scenario.title,
      category: 'Phone Call',
      detail: '${scenario.category} · ${scenario.difficulty}',
      xpEarned: alreadyDone ? 0 : scenario.xpReward,
    );
    await _persist();
    return !alreadyDone;
  }

  Future<bool> completeSpeakingTopic(SpeakingTopic topic) async {
    final alreadyDone = _progress.completedSpeakingIds.contains(topic.id);
    final nextSet = Set<String>.from(_progress.completedSpeakingIds)..add(topic.id);
    _progress = _progress.copyWith(completedSpeakingIds: nextSet);
    if (!alreadyDone) {
      _awardXp(topic.xpReward);
    }
    _appendHistory(
      title: topic.title,
      category: 'Speaking',
      detail: '${topic.difficulty} · ${topic.cefr}',
      xpEarned: alreadyDone ? 0 : topic.xpReward,
    );
    await _persist();
    return !alreadyDone;
  }

  Future<void> recordVoiceSession({required int userTurns}) async {
    final xp = (userTurns * 10).clamp(15, 50);
    _progress = _progress.copyWith(
      completedVoiceSessions: _progress.completedVoiceSessions + 1,
    );
    _awardXp(xp);
    _appendHistory(
      title: 'AI Voice Conversation',
      category: 'Voice Chat',
      detail: '$userTurns spoken turns',
      xpEarned: xp,
    );
    await _persist();
  }

  Future<bool> recordPronunciationAttempt({
    required PronunciationDrill drill,
    required int accuracyPercent,
  }) async {
    final prevBest = _progress.bestPronunciationScores[drill.id] ?? 0;
    final nextScores = Map<String, int>.from(_progress.bestPronunciationScores);
    if (accuracyPercent > prevBest) {
      nextScores[drill.id] = accuracyPercent;
    }

    final passed = accuracyPercent >= 70;
    final alreadyMastered = _progress.completedPronunciationIds.contains(drill.id);
    final nextDone = Set<String>.from(_progress.completedPronunciationIds);
    if (passed) {
      nextDone.add(drill.id);
    }

    _progress = _progress.copyWith(
      bestPronunciationScores: nextScores,
      completedPronunciationIds: nextDone,
    );

    final earnedNew = passed && !alreadyMastered;
    if (earnedNew) {
      _awardXp(drill.xpReward);
    }
    _appendHistory(
      title: drill.title,
      category: 'Pronunciation',
      detail: '$accuracyPercent% clarity · ${drill.difficulty}',
      xpEarned: earnedNew ? drill.xpReward : 0,
      scorePercent: accuracyPercent,
    );
    await _persist();
    return earnedNew;
  }

  Future<void> resetProgress() async {
    final keptName = _progress.learnerName;
    final keptEmail = _progress.userEmail;
    final keptAuth = _progress.isAuthenticated;
    final keptGuest = _progress.isGuest;
    final keptTheme = _progress.themeMode;
    _progress = LearnerProgress(
      learnerName: keptName,
      userEmail: keptEmail,
      isAuthenticated: keptAuth,
      isGuest: keptGuest,
      themeMode: keptTheme,
    );
    await _store.clear();
    await _persist();
  }

  Lesson get nextRecommendedLesson {
    if (_progress.lastLessonId.isNotEmpty) {
      final last = LearningContent.lessons.where((l) => l.id == _progress.lastLessonId);
      if (last.isNotEmpty && !_progress.completedLessonIds.contains(last.first.id)) {
        return last.first;
      }
    }
    for (final lesson in LearningContent.lessons) {
      if (!_progress.completedLessonIds.contains(lesson.id)) {
        return lesson;
      }
    }
    return LearningContent.lessons.first;
  }

  double get dailyGoalRatio {
    if (_progress.dailyXpGoal <= 0) return 0;
    return (_progress.todayXp / _progress.dailyXpGoal).clamp(0.0, 1.0);
  }

  double get courseProgressRatio {
    final total = LearningContent.lessons.length;
    if (total == 0) return 0;
    return (_progress.completedLessonIds.length / total).clamp(0.0, 1.0);
  }

  int get totalBookmarksCount =>
      _progress.savedWordIds.length +
      _progress.bookmarkedCallIds.length +
      _progress.bookmarkedSpeakingIds.length;

  int get averagePronunciationScore {
    final scores = _progress.bestPronunciationScores.values;
    if (scores.isEmpty) return 0;
    final sum = scores.fold<int>(0, (a, b) => a + b);
    return (sum / scores.length).round();
  }

  double get overallMasteryRatio {
    final completed = _progress.completedLessonIds.length +
        _progress.completedSpeakingIds.length +
        _progress.completedCallIds.length +
        _progress.completedPronunciationIds.length +
        _progress.masteredWordIds.length +
        _progress.completedSentenceIds.length;
    final total = LearningContent.lessons.length +
        LearningContent.speakingTopics.length +
        LearningContent.phoneScenarios.length +
        LearningContent.pronunciationDrills.length +
        LearningContent.vocabulary.length +
        LearningContent.sentenceChallenges.length;
    if (total == 0) return 0;
    return (completed / total).clamp(0.0, 1.0);
  }

  List<MapEntry<String, int>> get lastSevenDaysXp {
    const weekdays = <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final now = DateTime.now();
    return List<MapEntry<String, int>>.generate(7, (i) {
      final dt = now.subtract(Duration(days: 6 - i));
      final label = weekdays[dt.weekday - 1];
      final key = _dateKey(dt);
      return MapEntry<String, int>(label, _progress.weeklyXp[key] ?? 0);
    });
  }

  List<Achievement> get achievements => <Achievement>[
        Achievement(
          id: 'first_lesson',
          title: 'First Step',
          description: 'Complete your first lesson.',
          iconName: 'school',
          unlocked: _progress.completedLessonIds.isNotEmpty,
        ),
        Achievement(
          id: 'streak_3',
          title: 'Streak Starter',
          description: 'Study for 3 consecutive days.',
          iconName: 'fire',
          unlocked: _progress.streakDays >= 3,
        ),
        Achievement(
          id: 'streak_7',
          title: 'Week Warrior',
          description: 'Reach a 7-day learning streak.',
          iconName: 'fire',
          unlocked: _progress.longestStreakDays >= 7 || _progress.streakDays >= 7,
        ),
        Achievement(
          id: 'word_collector',
          title: 'Word Collector',
          description: 'Bookmark or master 5 words.',
          iconName: 'bookmark',
          unlocked: (_progress.savedWordIds.length + _progress.masteredWordIds.length) >= 5,
        ),
        Achievement(
          id: 'quiz_ace',
          title: 'Quiz Ace',
          description: 'Score 80% or higher on a quiz.',
          iconName: 'trophy',
          unlocked: _progress.bestQuizScore >= 80,
        ),
        Achievement(
          id: 'grammar_pro',
          title: 'Syntax Builder',
          description: 'Solve 3 sentence challenges.',
          iconName: 'build',
          unlocked: _progress.completedSentenceIds.length >= 3,
        ),
        Achievement(
          id: 'xp_100',
          title: 'Momentum',
          description: 'Earn 100 total XP.',
          iconName: 'bolt',
          unlocked: _progress.totalXp >= 100,
        ),
        Achievement(
          id: 'halfway',
          title: 'Halfway Hero',
          description: 'Complete 4 structured lessons.',
          iconName: 'star',
          unlocked: _progress.completedLessonIds.length >= 4,
        ),
        Achievement(
          id: 'champion',
          title: 'Callora Champion',
          description: 'Complete all 8 lessons.',
          iconName: 'medal',
          unlocked: _progress.completedLessonIds.length >= LearningContent.lessons.length,
        ),
        Achievement(
          id: 'phone_pro',
          title: 'Phone Pro',
          description: 'Complete 2 telephone practice calls.',
          iconName: 'phone',
          unlocked: _progress.completedCallIds.length >= 2,
        ),
        Achievement(
          id: 'daily_speaker',
          title: 'Daily Speaker',
          description: 'Complete 2 daily speaking sessions.',
          iconName: 'mic',
          unlocked: _progress.completedSpeakingIds.length >= 2,
        ),
        Achievement(
          id: 'voice_chat',
          title: 'AI Conversationalist',
          description: 'Complete a real-time AI voice chat.',
          iconName: 'voice',
          unlocked: _progress.completedVoiceSessions >= 1,
        ),
        Achievement(
          id: 'clear_speaker',
          title: 'Clear Speaker',
          description: 'Master 2 pronunciation drills (70%+).',
          iconName: 'pronounce',
          unlocked: _progress.completedPronunciationIds.length >= 2,
        ),
      ];
}

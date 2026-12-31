import 'package:material_ui/material_ui.dart';

class LearningHistoryEntry {
  const LearningHistoryEntry({
    required this.id,
    required this.title,
    required this.category,
    required this.detail,
    required this.xpEarned,
    required this.timestampIso,
    this.scorePercent,
  });

  final String id;
  final String title;
  final String category;
  final String detail;
  final int xpEarned;
  final String timestampIso;
  final int? scorePercent;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'category': category,
        'detail': detail,
        'xpEarned': xpEarned,
        'timestampIso': timestampIso,
        if (scorePercent != null) 'scorePercent': scorePercent,
      };

  factory LearningHistoryEntry.fromJson(Map<String, dynamic> json) {
    return LearningHistoryEntry(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Activity',
      category: json['category'] as String? ?? 'General',
      detail: json['detail'] as String? ?? '',
      xpEarned: (json['xpEarned'] as num?)?.toInt() ?? 0,
      timestampIso: json['timestampIso'] as String? ?? '',
      scorePercent: (json['scorePercent'] as num?)?.toInt(),
    );
  }
}

/// Persisted learner profile and progress snapshot for CalloraLang.
class LearnerProgress {
  const LearnerProgress({
    this.learnerName = 'Alex Rivera',
    this.bio = '',
    this.nativeLanguage = 'English',
    this.learningGoal = 'Fluent Speaking',
    this.userEmail = '',
    this.isAuthenticated = false,
    this.isGuest = false,
    this.targetLevel = 'B1',
    this.dailyXpGoal = 60,
    this.themeMode = ThemeMode.system,
    this.totalXp = 0,
    this.todayXp = 0,
    this.streakDays = 0,
    this.longestStreakDays = 0,
    this.activeDaysCount = 0,
    this.streakFreezeAvailable = true,
    this.reminderEnabled = true,
    this.reminderHour = 19,
    this.reminderMinute = 0,
    this.lastActiveDate = '',
    this.weeklyXp = const <String, int>{},
    this.completedLessonIds = const <String>{},
    this.savedWordIds = const <String>{},
    this.bookmarkedCallIds = const <String>{},
    this.bookmarkedSpeakingIds = const <String>{},
    this.masteredWordIds = const <String>{},
    this.completedSentenceIds = const <String>{},
    this.completedCallIds = const <String>{},
    this.completedSpeakingIds = const <String>{},
    this.completedPronunciationIds = const <String>{},
    this.bestPronunciationScores = const <String, int>{},
    this.completedVoiceSessions = 0,
    this.learningHistory = const <LearningHistoryEntry>[],
    this.quizzesCompleted = 0,
    this.bestQuizScore = 0,
    this.lastLessonId = '',
  });

  final String learnerName;
  final String bio;
  final String nativeLanguage;
  final String learningGoal;
  final String userEmail;
  final bool isAuthenticated;
  final bool isGuest;
  final String targetLevel;
  final int dailyXpGoal;
  final ThemeMode themeMode;
  final int totalXp;
  final int todayXp;
  final int streakDays;
  final int longestStreakDays;
  final int activeDaysCount;
  final bool streakFreezeAvailable;
  final bool reminderEnabled;
  final int reminderHour;
  final int reminderMinute;
  final String lastActiveDate;
  final Map<String, int> weeklyXp;
  final Set<String> completedLessonIds;
  final Set<String> savedWordIds;
  final Set<String> bookmarkedCallIds;
  final Set<String> bookmarkedSpeakingIds;
  final Set<String> masteredWordIds;
  final Set<String> completedSentenceIds;
  final Set<String> completedCallIds;
  final Set<String> completedSpeakingIds;
  final Set<String> completedPronunciationIds;
  final Map<String, int> bestPronunciationScores;
  final int completedVoiceSessions;
  final List<LearningHistoryEntry> learningHistory;
  final int quizzesCompleted;
  final int bestQuizScore;
  final String lastLessonId;

  LearnerProgress copyWith({
    String? learnerName,
    String? bio,
    String? nativeLanguage,
    String? learningGoal,
    String? userEmail,
    bool? isAuthenticated,
    bool? isGuest,
    String? targetLevel,
    int? dailyXpGoal,
    ThemeMode? themeMode,
    int? totalXp,
    int? todayXp,
    int? streakDays,
    int? longestStreakDays,
    int? activeDaysCount,
    bool? streakFreezeAvailable,
    bool? reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    String? lastActiveDate,
    Map<String, int>? weeklyXp,
    Set<String>? completedLessonIds,
    Set<String>? savedWordIds,
    Set<String>? bookmarkedCallIds,
    Set<String>? bookmarkedSpeakingIds,
    Set<String>? masteredWordIds,
    Set<String>? completedSentenceIds,
    Set<String>? completedCallIds,
    Set<String>? completedSpeakingIds,
    Set<String>? completedPronunciationIds,
    Map<String, int>? bestPronunciationScores,
    int? completedVoiceSessions,
    List<LearningHistoryEntry>? learningHistory,
    int? quizzesCompleted,
    int? bestQuizScore,
    String? lastLessonId,
  }) {
    final rawPronScores = json['bestPronunciationScores'];
    final parsedPronScores = <String, int>{};
    if (rawPronScores is Map) {
      rawPronScores.forEach((key, value) {
        if (key is String && value is num) {
          parsedPronScores[key] = value.toInt();
        }
      });
    }

    final rawHistory = json['learningHistory'];
    final parsedHistory = <LearningHistoryEntry>[];
    if (rawHistory is List) {
      for (final item in rawHistory) {
        if (item is Map<String, dynamic>) {
          parsedHistory.add(LearningHistoryEntry.fromJson(item));
        }
      }
    }

    return LearnerProgress(
      learnerName: learnerName ?? this.learnerName,
      bio: bio ?? this.bio,
      nativeLanguage: nativeLanguage ?? this.nativeLanguage,
      learningGoal: learningGoal ?? this.learningGoal,
      userEmail: userEmail ?? this.userEmail,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isGuest: isGuest ?? this.isGuest,
      targetLevel: targetLevel ?? this.targetLevel,
      dailyXpGoal: dailyXpGoal ?? this.dailyXpGoal,
      themeMode: themeMode ?? this.themeMode,
      totalXp: totalXp ?? this.totalXp,
      todayXp: todayXp ?? this.todayXp,
      streakDays: streakDays ?? this.streakDays,
      longestStreakDays: longestStreakDays ?? this.longestStreakDays,
      activeDaysCount: activeDaysCount ?? this.activeDaysCount,
      streakFreezeAvailable:
          streakFreezeAvailable ?? this.streakFreezeAvailable,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      weeklyXp: weeklyXp ?? this.weeklyXp,
      completedLessonIds: completedLessonIds ?? this.completedLessonIds,
      savedWordIds: savedWordIds ?? this.savedWordIds,
      bookmarkedCallIds: bookmarkedCallIds ?? this.bookmarkedCallIds,
      bookmarkedSpeakingIds:
          bookmarkedSpeakingIds ?? this.bookmarkedSpeakingIds,
      masteredWordIds: masteredWordIds ?? this.masteredWordIds,
      completedSentenceIds: completedSentenceIds ?? this.completedSentenceIds,
      completedCallIds: completedCallIds ?? this.completedCallIds,
      completedSpeakingIds: completedSpeakingIds ?? this.completedSpeakingIds,
      completedPronunciationIds:
          completedPronunciationIds ?? this.completedPronunciationIds,
      bestPronunciationScores:
          bestPronunciationScores ?? this.bestPronunciationScores,
      completedVoiceSessions: completedVoiceSessions ?? this.completedVoiceSessions,
      learningHistory: learningHistory ?? this.learningHistory,
      quizzesCompleted: quizzesCompleted ?? this.quizzesCompleted,
      bestQuizScore: bestQuizScore ?? this.bestQuizScore,
      lastLessonId: lastLessonId ?? this.lastLessonId,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'learnerName': learnerName,
        'bio': bio,
        'nativeLanguage': nativeLanguage,
        'learningGoal': learningGoal,
        'userEmail': userEmail,
        'isAuthenticated': isAuthenticated,
        'isGuest': isGuest,
        'targetLevel': targetLevel,
        'dailyXpGoal': dailyXpGoal,
        'themeMode': themeMode.name,
        'totalXp': totalXp,
        'todayXp': todayXp,
        'streakDays': streakDays,
        'longestStreakDays': longestStreakDays,
        'activeDaysCount': activeDaysCount,
        'streakFreezeAvailable': streakFreezeAvailable,
        'reminderEnabled': reminderEnabled,
        'reminderHour': reminderHour,
        'reminderMinute': reminderMinute,
        'lastActiveDate': lastActiveDate,
        'weeklyXp': weeklyXp,
        'completedLessonIds': completedLessonIds.toList(),
        'savedWordIds': savedWordIds.toList(),
        'bookmarkedCallIds': bookmarkedCallIds.toList(),
        'bookmarkedSpeakingIds': bookmarkedSpeakingIds.toList(),
        'masteredWordIds': masteredWordIds.toList(),
        'completedSentenceIds': completedSentenceIds.toList(),
        'completedCallIds': completedCallIds.toList(),
        'completedSpeakingIds': completedSpeakingIds.toList(),
        'completedPronunciationIds': completedPronunciationIds.toList(),
        'bestPronunciationScores': bestPronunciationScores,
        'completedVoiceSessions': completedVoiceSessions,
        'learningHistory': learningHistory.map((e) => e.toJson()).toList(),
        'quizzesCompleted': quizzesCompleted,
        'bestQuizScore': bestQuizScore,
        'lastLessonId': lastLessonId,
      };

  factory LearnerProgress.fromJson(Map<String, dynamic> json) {
    final modeName = json['themeMode'] as String? ?? 'system';
    final mode = ThemeMode.values.firstWhere(
      (m) => m.name == modeName,
      orElse: () => ThemeMode.system,
    );

    final rawWeekly = json['weeklyXp'];
    final parsedWeekly = <String, int>{};
    if (rawWeekly is Map) {
      rawWeekly.forEach((key, value) {
        if (key is String && value is num) {
          parsedWeekly[key] = value.toInt();
        }
      });
    }

    Set<String> readSet(String key) {
      final raw = json[key];
      if (raw is List) {
        return raw.whereType<String>().toSet();
      }
      return <String>{};
    }

    final rawPronScores = json['bestPronunciationScores'];
    final parsedPronScores = <String, int>{};
    if (rawPronScores is Map) {
      rawPronScores.forEach((key, value) {
        if (key is String && value is num) {
          parsedPronScores[key] = value.toInt();
        }
      });
    }

    final rawHistory = json['learningHistory'];
    final parsedHistory = <LearningHistoryEntry>[];
    if (rawHistory is List) {
      for (final item in rawHistory) {
        if (item is Map<String, dynamic>) {
          parsedHistory.add(LearningHistoryEntry.fromJson(item));
        }
      }
    }

    return LearnerProgress(
      learnerName: (json['learnerName'] as String?)?.trim().isNotEmpty == true
          ? json['learnerName'] as String
          : 'Alex Rivera',
      bio: json['bio'] as String? ?? '',
      nativeLanguage: json['nativeLanguage'] as String? ?? 'English',
      learningGoal: json['learningGoal'] as String? ?? 'Fluent Speaking',
      userEmail: json['userEmail'] as String? ?? '',
      isAuthenticated: json['isAuthenticated'] as bool? ?? false,
      isGuest: json['isGuest'] as bool? ?? false,
      targetLevel: json['targetLevel'] as String? ?? 'B1',
      dailyXpGoal: (json['dailyXpGoal'] as num?)?.toInt() ?? 60,
      themeMode: mode,
      totalXp: (json['totalXp'] as num?)?.toInt() ?? 0,
      todayXp: (json['todayXp'] as num?)?.toInt() ?? 0,
      streakDays: (json['streakDays'] as num?)?.toInt() ?? 0,
      longestStreakDays: (json['longestStreakDays'] as num?)?.toInt() ?? 0,
      activeDaysCount: (json['activeDaysCount'] as num?)?.toInt() ?? 0,
      streakFreezeAvailable: json['streakFreezeAvailable'] as bool? ?? true,
      reminderEnabled: json['reminderEnabled'] as bool? ?? true,
      reminderHour: (json['reminderHour'] as num?)?.toInt() ?? 19,
      reminderMinute: (json['reminderMinute'] as num?)?.toInt() ?? 0,
      lastActiveDate: json['lastActiveDate'] as String? ?? '',
      weeklyXp: parsedWeekly,
      completedLessonIds: readSet('completedLessonIds'),
      savedWordIds: readSet('savedWordIds'),
      bookmarkedCallIds: readSet('bookmarkedCallIds'),
      bookmarkedSpeakingIds: readSet('bookmarkedSpeakingIds'),
      masteredWordIds: readSet('masteredWordIds'),
      completedSentenceIds: readSet('completedSentenceIds'),
      completedCallIds: readSet('completedCallIds'),
      completedSpeakingIds: readSet('completedSpeakingIds'),
      completedPronunciationIds: readSet('completedPronunciationIds'),
      bestPronunciationScores: parsedPronScores,
      completedVoiceSessions: (json['completedVoiceSessions'] as num?)?.toInt() ?? 0,
      learningHistory: parsedHistory,
      quizzesCompleted: (json['quizzesCompleted'] as num?)?.toInt() ?? 0,
      bestQuizScore: (json['bestQuizScore'] as num?)?.toInt() ?? 0,
      lastLessonId: json['lastLessonId'] as String? ?? '',
    );
  }
}

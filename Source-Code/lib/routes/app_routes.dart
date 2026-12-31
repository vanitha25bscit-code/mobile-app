import 'package:material_ui/material_ui.dart';

import '../models/learning_models.dart';
import '../providers/app_state.dart';
import '../screens/ai_phone_roleplay_screen.dart';
import '../screens/auth_screen.dart';
import '../screens/bookmarks_screen.dart';
import '../screens/daily_vocab_screen.dart';
import '../screens/edit_profile_screen.dart';
import '../screens/flashcards_screen.dart';
import '../screens/lesson_detail_screen.dart';
import '../screens/phone_call_screen.dart';
import '../screens/phone_practice_screen.dart';
import '../screens/progress_dashboard_screen.dart';
import '../screens/pronunciation_screen.dart';
import '../screens/quiz_screen.dart';
import '../screens/sentence_builder_screen.dart';
import '../screens/speaking_practice_screen.dart';
import '../screens/speaking_session_screen.dart';
import '../screens/voice_chat_screen.dart';

/// Centralized named route definitions and route generator for CalloraLang.
abstract final class AppRoutes {
  static const String auth = '/auth';
  static const String quiz = '/quiz';
  static const String flashcards = '/flashcards';
  static const String sentenceBuilder = '/sentence-builder';
  static const String phonePractice = '/phone-practice';
  static const String phoneCall = '/phone-call';
  static const String aiPhoneRoleplay = '/ai-phone-roleplay';
  static const String speakingPractice = '/speaking-practice';
  static const String speakingSession = '/speaking-session';
  static const String voiceChat = '/voice-chat';
  static const String pronunciation = '/pronunciation';
  static const String dailyVocab = '/daily-vocab';
  static const String progressDashboard = '/progress-dashboard';
  static const String bookmarks = '/bookmarks';
  static const String editProfile = '/edit-profile';
  static const String lessonDetail = '/lesson-detail';

  static const List<String> all = <String>[
    auth,
    quiz,
    flashcards,
    sentenceBuilder,
    phonePractice,
    phoneCall,
    aiPhoneRoleplay,
    speakingPractice,
    speakingSession,
    voiceChat,
    pronunciation,
    dailyVocab,
    progressDashboard,
    bookmarks,
    editProfile,
    lessonDetail,
  ];

  static Route<dynamic> generateRoute(
    RouteSettings settings,
    AppState appState,
  ) {
    final args = settings.arguments;

    switch (settings.name) {
      case auth:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => AuthScreen(appState: appState),
        );
      case quiz:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => QuizScreen(appState: appState),
        );
      case flashcards:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => FlashcardsScreen(appState: appState),
        );
      case sentenceBuilder:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => SentenceBuilderScreen(appState: appState),
        );
      case phonePractice:
        final map = args is Map<String, String> ? args : const <String, String>{};
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => PhonePracticeScreen(
            appState: appState,
            initialDifficulty: map['difficulty'] ?? 'All',
            initialCategory: map['category'] ?? 'All',
          ),
        );
      case phoneCall:
        if (args is PhoneScenario) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => PhoneCallScreen(
              scenario: args,
              appState: appState,
            ),
          );
        }
        return _missingArgsRoute(settings, 'Missing phone scenario');
      case aiPhoneRoleplay:
        if (args is PhoneScenario) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => AiPhoneRoleplayScreen(
              scenario: args,
              appState: appState,
            ),
          );
        }
        return _missingArgsRoute(settings, 'Missing role-play scenario');
      case speakingPractice:
        final difficulty = args is String ? args : 'All';
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => SpeakingPracticeScreen(
            appState: appState,
            initialDifficulty: difficulty,
          ),
        );
      case speakingSession:
        if (args is SpeakingTopic) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => SpeakingSessionScreen(
              topic: args,
              appState: appState,
            ),
          );
        }
        return _missingArgsRoute(settings, 'Missing speaking topic');
      case voiceChat:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => VoiceChatScreen(appState: appState),
        );
      case pronunciation:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => PronunciationScreen(appState: appState),
        );
      case dailyVocab:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => DailyVocabScreen(appState: appState),
        );
      case progressDashboard:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ProgressDashboardScreen(appState: appState),
        );
      case bookmarks:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => BookmarksScreen(appState: appState),
        );
      case editProfile:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => EditProfileScreen(appState: appState),
        );
      case lessonDetail:
        if (args is Lesson) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => LessonDetailScreen(
              lesson: args,
              appState: appState,
            ),
          );
        }
        return _missingArgsRoute(settings, 'Missing lesson');
      default:
        return _missingArgsRoute(
          settings,
          'Page not found: ${settings.name ?? "unknown"}',
        );
    }
  }

  static Route<void> _missingArgsRoute(RouteSettings settings, String message) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (context) => Scaffold(
        appBar: AppBar(title: const Text('Navigation')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Go Back'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

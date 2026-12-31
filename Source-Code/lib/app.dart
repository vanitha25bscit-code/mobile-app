import 'package:material_ui/material_ui.dart';

import 'providers/app_state.dart';
import 'screens/auth_screen.dart';
import 'screens/bookmarks_screen.dart';
import 'screens/daily_vocab_screen.dart';
import 'screens/flashcards_screen.dart';
import 'screens/home_screen.dart';
import 'screens/learn_screen.dart';
import 'screens/phone_practice_screen.dart';
import 'screens/practice_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/progress_dashboard_screen.dart';
import 'screens/pronunciation_screen.dart';
import 'screens/quiz_screen.dart';
import 'screens/sentence_builder_screen.dart';
import 'screens/speaking_practice_screen.dart';
import 'screens/vocabulary_screen.dart';
import 'screens/voice_chat_screen.dart';
import 'theme/app_theme.dart';

class CalloraLangApp extends StatefulWidget {
  const CalloraLangApp({super.key, this.appState});

  final AppState? appState;

  @override
  State<CalloraLangApp> createState() => _CalloraLangAppState();
}

class _CalloraLangAppState extends State<CalloraLangApp> {
  late final AppState _appState;
  late final bool _ownsState;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _ownsState = widget.appState == null;
    _appState = widget.appState ?? AppState();
    if (!_appState.isLoaded) {
      _appState.init();
    }
  }

  @override
  void dispose() {
    if (_ownsState) {
      _appState.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _appState,
      builder: (context, _) {
        return MaterialApp(
          title: 'CalloraLang',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _appState.themeMode,
          home: !_appState.isLoaded
              ? const _SplashView()
              : (!_appState.isAuthenticated
                  ? AuthScreen(appState: _appState)
                  : Builder(
                      builder: (navContext) {
                        final destinations = <Widget>[
                          HomeScreen(
                            appState: _appState,
                            onNavigateTab: (index) =>
                                setState(() => _selectedIndex = index),
                            onOpenCategory: (category) {
                              _appState.setLearnCategory(category);
                              setState(() => _selectedIndex = 1);
                            },
                            onOpenQuiz: () => Navigator.of(navContext).push(
                              MaterialPageRoute<void>(
                                builder: (_) => QuizScreen(appState: _appState),
                              ),
                            ),
                            onOpenFlashcards: () =>
                                Navigator.of(navContext).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    FlashcardsScreen(appState: _appState),
                              ),
                            ),
                            onOpenSentenceBuilder: () =>
                                Navigator.of(navContext).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    SentenceBuilderScreen(appState: _appState),
                              ),
                            ),
                            onOpenPhonePractice: (filter) {
                              final isCat = filter.startsWith('cat:');
                              Navigator.of(navContext).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => PhonePracticeScreen(
                                    appState: _appState,
                                    initialDifficulty: isCat ? 'All' : filter,
                                    initialCategory:
                                        isCat ? filter.substring(4) : 'All',
                                  ),
                                ),
                              );
                            },
                            onOpenSpeakingPractice: (difficulty) =>
                                Navigator.of(navContext).push(
                              MaterialPageRoute<void>(
                                builder: (_) => SpeakingPracticeScreen(
                                  appState: _appState,
                                  initialDifficulty: difficulty,
                                ),
                              ),
                            ),
                            onOpenVoiceChat: () => Navigator.of(navContext).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    VoiceChatScreen(appState: _appState),
                              ),
                            ),
                            onOpenPronunciation: () =>
                                Navigator.of(navContext).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    PronunciationScreen(appState: _appState),
                              ),
                            ),
                            onOpenDailyVocab: () =>
                                Navigator.of(navContext).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    DailyVocabScreen(appState: _appState),
                              ),
                            ),
                            onOpenProgressDashboard: () =>
                                Navigator.of(navContext).push(
                              MaterialPageRoute<void>(
                                builder: (_) => ProgressDashboardScreen(
                                    appState: _appState),
                              ),
                            ),
                            onOpenBookmarks: () =>
                                Navigator.of(navContext).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    BookmarksScreen(appState: _appState),
                              ),
                            ),
                          ),
                          LearnScreen(appState: _appState),
                          PracticeScreen(appState: _appState),
                          VocabularyScreen(appState: _appState),
                          ProfileScreen(appState: _appState),
                        ];

                        return Scaffold(
                          body: IndexedStack(
                              index: _selectedIndex, children: destinations),
                          bottomNavigationBar: NavigationBar(
                            selectedIndex: _selectedIndex,
                            onDestinationSelected: (index) =>
                                setState(() => _selectedIndex = index),
                            destinations: const <NavigationDestination>[
                              NavigationDestination(
                                icon: Icon(Icons.home_outlined),
                                selectedIcon: Icon(Icons.home_rounded),
                                label: 'Home',
                              ),
                              NavigationDestination(
                                icon: Icon(Icons.school_outlined),
                                selectedIcon: Icon(Icons.school_rounded),
                                label: 'Learn',
                              ),
                              NavigationDestination(
                                icon: Icon(Icons.bolt_outlined),
                                selectedIcon: Icon(Icons.bolt_rounded),
                                label: 'Practice',
                              ),
                              NavigationDestination(
                                icon: Icon(Icons.menu_book_outlined),
                                selectedIcon: Icon(Icons.menu_book_rounded),
                                label: 'Dictionary',
                              ),
                              NavigationDestination(
                                icon: Icon(Icons.person_outline_rounded),
                                selectedIcon: Icon(Icons.person_rounded),
                                label: 'Profile',
                              ),
                            ],
                          ),
                        );
                      },
                    )),
        );
      },
    );
  }
}

class _SplashView extends StatelessWidget {
  const _SplashView();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: scheme.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.auto_stories_rounded,
                color: Colors.white,
                size: 34,
              ),
            ),
            const SizedBox(height: 16),
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.6),
            ),
          ],
        ),
      ),
    );
  }
}

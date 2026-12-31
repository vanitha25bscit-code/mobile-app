import 'package:material_ui/material_ui.dart';

import 'providers/app_state.dart';
import 'routes/app_routes.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'screens/learn_screen.dart';
import 'screens/practice_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/vocabulary_screen.dart';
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
          onGenerateRoute: (settings) =>
              AppRoutes.generateRoute(settings, _appState),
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
                            onOpenQuiz: () => Navigator.of(navContext)
                                .pushNamed(AppRoutes.quiz),
                            onOpenFlashcards: () => Navigator.of(navContext)
                                .pushNamed(AppRoutes.flashcards),
                            onOpenSentenceBuilder: () =>
                                Navigator.of(navContext)
                                    .pushNamed(AppRoutes.sentenceBuilder),
                            onOpenPhonePractice: (filter) {
                              final isCat = filter.startsWith('cat:');
                              Navigator.of(navContext).pushNamed(
                                AppRoutes.phonePractice,
                                arguments: <String, String>{
                                  'difficulty': isCat ? 'All' : filter,
                                  'category':
                                      isCat ? filter.substring(4) : 'All',
                                },
                              );
                            },
                            onOpenSpeakingPractice: (difficulty) =>
                                Navigator.of(navContext).pushNamed(
                              AppRoutes.speakingPractice,
                              arguments: difficulty,
                            ),
                            onOpenVoiceChat: () => Navigator.of(navContext)
                                .pushNamed(AppRoutes.voiceChat),
                            onOpenPronunciation: () => Navigator.of(navContext)
                                .pushNamed(AppRoutes.pronunciation),
                            onOpenDailyVocab: () => Navigator.of(navContext)
                                .pushNamed(AppRoutes.dailyVocab),
                            onOpenProgressDashboard: () =>
                                Navigator.of(navContext)
                                    .pushNamed(AppRoutes.progressDashboard),
                            onOpenBookmarks: () => Navigator.of(navContext)
                                .pushNamed(AppRoutes.bookmarks),
                          ),
                          LearnScreen(appState: _appState),
                          PracticeScreen(appState: _appState),
                          VocabularyScreen(appState: _appState),
                          ProfileScreen(appState: _appState),
                        ];

                        return PopScope(
                          canPop: _selectedIndex == 0,
                          onPopInvokedWithResult: (didPop, _) {
                            if (!didPop && _selectedIndex != 0) {
                              setState(() => _selectedIndex = 0);
                            }
                          },
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final isWide = constraints.maxWidth >= 720;
                              final bodyContent = Center(
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: isWide ? 960 : double.infinity,
                                  ),
                                  child: IndexedStack(
                                    index: _selectedIndex,
                                    children: destinations,
                                  ),
                                ),
                              );

                              if (isWide) {
                                return Scaffold(
                                  body: Row(
                                    children: [
                                      NavigationRail(
                                        selectedIndex: _selectedIndex,
                                        onDestinationSelected: (index) =>
                                            setState(() => _selectedIndex = index),
                                        labelType: NavigationRailLabelType.all,
                                        destinations: const <NavigationRailDestination>[
                                          NavigationRailDestination(
                                            icon: Icon(Icons.home_outlined),
                                            selectedIcon: Icon(Icons.home_rounded),
                                            label: Text('Home'),
                                          ),
                                          NavigationRailDestination(
                                            icon: Icon(Icons.school_outlined),
                                            selectedIcon: Icon(Icons.school_rounded),
                                            label: Text('Learn'),
                                          ),
                                          NavigationRailDestination(
                                            icon: Icon(Icons.bolt_outlined),
                                            selectedIcon: Icon(Icons.bolt_rounded),
                                            label: Text('Practice'),
                                          ),
                                          NavigationRailDestination(
                                            icon: Icon(Icons.menu_book_outlined),
                                            selectedIcon: Icon(Icons.menu_book_rounded),
                                            label: Text('Dictionary'),
                                          ),
                                          NavigationRailDestination(
                                            icon: Icon(Icons.person_outline_rounded),
                                            selectedIcon: Icon(Icons.person_rounded),
                                            label: Text('Profile'),
                                          ),
                                        ],
                                      ),
                                      const VerticalDivider(width: 1),
                                      Expanded(child: bodyContent),
                                    ],
                                  ),
                                );
                              }

                              return Scaffold(
                                body: bodyContent,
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

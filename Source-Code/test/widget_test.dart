import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:calloralang/app.dart';
import 'package:calloralang/data/learning_content.dart';
import 'package:calloralang/models/learning_models.dart';
import 'package:calloralang/providers/app_state.dart';
import 'package:calloralang/routes/app_routes.dart';
import 'package:calloralang/screens/ai_phone_roleplay_screen.dart';
import 'package:calloralang/screens/bookmarks_screen.dart';
import 'package:calloralang/screens/daily_vocab_screen.dart';
import 'package:calloralang/screens/edit_profile_screen.dart';
import 'package:calloralang/screens/progress_dashboard_screen.dart';
import 'package:calloralang/screens/voice_chat_screen.dart';
import 'package:calloralang/screens/quiz_screen.dart';
import 'package:calloralang/services/ai_voice_coach.dart';
import 'package:calloralang/services/audio_recording_service.dart';
import 'package:calloralang/services/speech_service.dart';
import 'package:calloralang/services/tts_service.dart';
import 'package:calloralang/widgets/audio_recorder_card.dart';
import 'package:calloralang/widgets/streak_reminder_card.dart';
import 'package:calloralang/widgets/tts_control_bar.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('App launches on CalloraLang Login screen and switches to Sign Up', (tester) async {
    final appState = AppState();
    await appState.init();

    await tester.pumpWidget(CalloraLangApp(appState: appState));
    await tester.pumpAndSettle();

    expect(find.text('CalloraLang'), findsOneWidget);
    expect(find.text('Welcome back, learner'), findsOneWidget);
    expect(find.text('Sign In'), findsWidgets);
    expect(find.text('Continue as Guest'), findsOneWidget);

    await tester.tap(find.text('Create Account').first);
    await tester.pumpAndSettle();

    expect(find.text('Start your English fluency journey'), findsOneWidget);
    expect(find.text('Full name'), findsOneWidget);
    expect(find.text('Confirm password'), findsOneWidget);
  });

  testWidgets('Guest entry opens main 5-tab navigation shell', (tester) async {
    final appState = AppState();
    await appState.init();

    await tester.pumpWidget(CalloraLangApp(appState: appState));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Learn'), findsOneWidget);
    expect(find.text('Practice'), findsOneWidget);
    expect(find.text('Dictionary'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Learning Categories'), findsOneWidget);
    expect(find.text('Speaking & Daily'), findsOneWidget);
    expect(find.text('Business English'), findsOneWidget);
    expect(find.text("Today's Goals"), findsOneWidget);

    await tester.ensureVisible(find.text('Business English'));
    await tester.tap(find.text('Business English'));
    await tester.pumpAndSettle();
    expect(find.text('Learning Path'), findsOneWidget);
    expect(appState.selectedLearnCategory, equals('Business'));

    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();
    expect(find.text('Practice Lab'), findsOneWidget);

    await tester.tap(find.text('Dictionary'));
    await tester.pumpAndSettle();
    expect(find.text('Dictionary'), findsWidgets);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Weekly Activity'), findsOneWidget);
  });

  test('AppState supports local sign-up, sign-out, sign-in, and password reset', () async {
    final appState = AppState();
    await appState.init();

    final created = await appState.signUp(
      name: 'Priya Sharma',
      email: 'priya@example.com',
      password: 'Password123',
    );
    expect(created.success, isTrue);
    expect(appState.isAuthenticated, isTrue);
    expect(appState.progress.learnerName, equals('Priya Sharma'));
    expect(appState.userEmail, equals('priya@example.com'));

    final dup = await appState.signUp(
      name: 'Priya Again',
      email: 'PRIYA@example.com',
      password: 'Password123',
    );
    expect(dup.success, isFalse);

    await appState.signOut();
    expect(appState.isAuthenticated, isFalse);

    final wrongPw = await appState.signIn(
      email: 'priya@example.com',
      password: 'WrongPassword',
    );
    expect(wrongPw.success, isFalse);

    final ok = await appState.signIn(
      email: 'priya@example.com',
      password: 'Password123',
    );
    expect(ok.success, isTrue);
    expect(appState.isAuthenticated, isTrue);

    final reset = await appState.resetPassword(
      email: 'priya@example.com',
      newPassword: 'NewPassword456',
    );
    expect(reset.success, isTrue);

    await appState.signOut();
    final oldLogin = await appState.signIn(
      email: 'priya@example.com',
      password: 'Password123',
    );
    expect(oldLogin.success, isFalse);

    final newLogin = await appState.signIn(
      email: 'priya@example.com',
      password: 'NewPassword456',
    );
    expect(newLogin.success, isTrue);
  });

  test('AppState awards XP, tracks streak, and completes lessons', () async {
    final appState = AppState();
    await appState.init();

    final firstLesson = LearningContent.lessons.first;
    final awarded = await appState.completeLesson(firstLesson);

    expect(awarded, isTrue);
    expect(appState.progress.totalXp, equals(firstLesson.xpReward));
    expect(appState.progress.streakDays, equals(1));
    expect(appState.progress.completedLessonIds.contains(firstLesson.id), isTrue);

    final awardedAgain = await appState.completeLesson(firstLesson);
    expect(awardedAgain, isFalse);
    expect(appState.progress.totalXp, equals(firstLesson.xpReward));
  });

  test('Every sentence challenge tokens list matches its answer', () {
    for (final challenge in LearningContent.sentenceChallenges) {
      final sortedTokens = List<String>.from(challenge.tokens)..sort();
      final sortedAnswer = List<String>.from(challenge.answer)..sort();
      expect(sortedTokens, equals(sortedAnswer), reason: 'Mismatch in ${challenge.id}');
    }
  });

  test('AppState completes telephone scenarios and unlocks Phone Pro badge', () async {
    final appState = AppState();
    await appState.init();

    final beg = LearningContent.phoneScenarios
        .where((s) => s.difficulty == CallDifficulty.beginner)
        .first;
    final adv = LearningContent.phoneScenarios
        .where((s) => s.difficulty == CallDifficulty.advanced)
        .first;

    final firstAward = await appState.completePhoneCall(beg);
    expect(firstAward, isTrue);
    expect(appState.progress.totalXp, equals(beg.xpReward));

    final repeatAward = await appState.completePhoneCall(beg);
    expect(repeatAward, isFalse);

    await appState.completePhoneCall(adv);
    expect(appState.progress.completedCallIds.length, equals(2));
    final phoneBadge =
        appState.achievements.firstWhere((a) => a.id == 'phone_pro');
    expect(phoneBadge.unlocked, isTrue);
  });

  test('Phone scenarios cover Beginner/Intermediate/Advanced and Personal/Educational/Professional', () {
    for (final diff in CallDifficulty.all) {
      expect(
        LearningContent.phoneScenarios.any((s) => s.difficulty == diff),
        isTrue,
        reason: 'Missing difficulty $diff',
      );
    }
    for (final cat in CallCategory.all) {
      expect(
        LearningContent.phoneScenarios.any((s) => s.category == cat),
        isTrue,
        reason: 'Missing category $cat',
      );
    }
    for (final scenario in LearningContent.phoneScenarios) {
      expect(scenario.exchanges, isNotEmpty);
      for (final ex in scenario.exchanges) {
        expect(ex.bestOptionIndex, inInclusiveRange(0, ex.options.length - 1));
      }
    }
  });

  test('AppState completes daily speaking topics and unlocks Daily Speaker badge', () async {
    final appState = AppState();
    await appState.init();

    final beg = LearningContent.speakingTopics
        .where((t) => t.difficulty == CallDifficulty.beginner)
        .first;
    final adv = LearningContent.speakingTopics
        .where((t) => t.difficulty == CallDifficulty.advanced)
        .first;

    final firstAward = await appState.completeSpeakingTopic(beg);
    expect(firstAward, isTrue);
    expect(appState.progress.totalXp, equals(beg.xpReward));

    final repeatAward = await appState.completeSpeakingTopic(beg);
    expect(repeatAward, isFalse);

    await appState.completeSpeakingTopic(adv);
    expect(appState.progress.completedSpeakingIds.length, equals(2));
    final badge =
        appState.achievements.firstWhere((a) => a.id == 'daily_speaker');
    expect(badge.unlocked, isTrue);
  });

  test('Speaking topics cover Beginner, Intermediate, and Advanced with phrases & checks', () {
    for (final diff in CallDifficulty.all) {
      expect(
        LearningContent.speakingTopics.any((t) => t.difficulty == diff),
        isTrue,
        reason: 'Missing speaking difficulty $diff',
      );
    }
    for (final topic in LearningContent.speakingTopics) {
      expect(topic.keyPhrases, isNotEmpty);
      expect(topic.selfCheckPoints, isNotEmpty);
      expect(topic.sampleResponse.trim(), isNotEmpty);
    }
  });

  test('SpeechService.evaluateSpeech scores exact, contraction-normalized, and partial English', () {
    final exact = SpeechService.evaluateSpeech(
      expected: "I'd like to book an appointment, please.",
      recognized: 'I would like to book an appointment please',
    );
    expect(exact.accuracyPercent, equals(100));
    expect(exact.matchedCount, equals(exact.expectedCount));
    expect(exact.wordMatches.every((w) => w.matched), isTrue);

    final partial = SpeechService.evaluateSpeech(
      expected: 'Usually I wake up around seven',
      recognized: 'I wake up',
    );
    expect(partial.accuracyPercent, inInclusiveRange(35, 85));
    expect(partial.matchedCount, equals(3));

    final empty = SpeechService.evaluateSpeech(
      expected: 'Good morning',
      recognized: '',
    );
    expect(empty.accuracyPercent, equals(0));
  });

  test('SpeechService.matchBestOption picks the closest spoken phone reply', () {
    final options = <String>[
      'No, Thursday is never.',
      'Yes, Thursday at 10:30 AM works great for me. Thank you!',
      'Maybe I come when I want.',
    ];
    final match = SpeechService.matchBestOption(
      recognized: 'Yes Thursday at 10:30 works great for me thank you',
      options: options,
    );
    expect(match.optionIndex, equals(1));
    expect(match.similarityPercent, greaterThanOrEqualTo(75));
  });

  test('AiVoiceCoach generates contextual replies, grammar tips, and vocab boosts', () {
    final persona = VoicePersona.all.first;
    final reply = AiVoiceCoach.generateReply(
      userText: 'I am agree that my software project is very good',
      persona: persona,
      turnCount: 0,
    );
    expect(reply.spokenReply.trim(), isNotEmpty);
    expect(reply.grammarTip, contains('"I agree"'));
    expect(reply.vocabularyBoost, contains('outstanding'));
  });

  test('AppState records AI voice sessions and unlocks AI Conversationalist badge', () async {
    final appState = AppState();
    await appState.init();

    await appState.recordVoiceSession(userTurns: 3);
    expect(appState.progress.completedVoiceSessions, equals(1));
    expect(appState.progress.totalXp, equals(30));

    final badge =
        appState.achievements.firstWhere((a) => a.id == 'voice_chat');
    expect(badge.unlocked, isTrue);
  });

  test('TtsService manages Play, Pause, Resume, Stop, and speed cycling', () async {
    final tts = TtsService();
    expect(tts.state, equals(TtsPlaybackState.idle));
    expect(tts.speedLabel, equals('1.0x'));

    await tts.play('Hello CalloraLang', id: 'test_1');
    expect(tts.isPlaying, isTrue);
    expect(tts.activeId, equals('test_1'));

    await tts.pause();
    expect(tts.isPaused, isTrue);

    await tts.resume();
    expect(tts.isPlaying, isTrue);

    await tts.stop();
    expect(tts.state, equals(TtsPlaybackState.idle));
    expect(tts.isActive, isFalse);

    await tts.cycleSpeed();
    expect(tts.speedLabel, equals('1.2x'));
    await tts.cycleSpeed();
    expect(tts.speedLabel, equals('0.8x'));
  });

  testWidgets('TtsControlBar displays Play, Pause, Stop, and speed controls', (tester) async {
    final tts = TtsService();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TtsControlBar(
            ttsService: tts,
            text: 'Practice English every day.',
            playbackId: 'bar_1',
          ),
        ),
      ),
    );

    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
    expect(find.byIcon(Icons.stop_rounded), findsOneWidget);
    expect(find.text('1.0x'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.play_arrow_rounded));
    await tester.pump();
    expect(find.byIcon(Icons.pause_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.stop_rounded));
    await tester.pump();
    expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
  });

  test('SpeechService detects complete sentences, avoids premature cutoffs, and formats punctuation', () {
    expect(SpeechService.isCompleteSentence(''), isFalse);
    expect(SpeechService.isCompleteSentence('hello there'), isFalse);
    expect(SpeechService.isCompleteSentence('I went to the store and'), isFalse);
    expect(SpeechService.isCompleteSentence('I went to the store because'), isFalse);
    expect(SpeechService.isCompleteSentence('I went to the store yesterday'), isTrue);
    expect(SpeechService.isCompleteSentence('Yes.'), isTrue);

    expect(
      SpeechService.formatSentence('  i   live in chennai  '),
      equals('I live in chennai.'),
    );
    expect(
      SpeechService.formatSentence('could you repeat that please'),
      equals('Could you repeat that please?'),
    );
    expect(
      SpeechService.formatSentence('Great job!'),
      equals('Great job!'),
    );
  });

  test('SpeechService.analyzePronunciation produces instant corrections & AppState records mastery', () async {
    final drill = LearningContent.pronunciationDrills.first;
    final imperfect = SpeechService.analyzePronunciation(
      expected: drill.targetText,
      recognized: 'I sink this tuesday is the best day',
      focusHint: drill.focusSound,
    );
    expect(imperfect.evaluation.accuracyPercent, lessThan(100));
    expect(imperfect.corrections, isNotEmpty);
    expect(imperfect.corrections.any((c) => c.targetWord.toLowerCase() == 'think'), isTrue);

    final perfect = SpeechService.analyzePronunciation(
      expected: drill.targetText,
      recognized: drill.targetText,
      focusHint: drill.focusSound,
    );
    expect(perfect.evaluation.accuracyPercent, equals(100));
    expect(perfect.corrections, isEmpty);
    expect(perfect.verdict, equals('Excellent Clarity'));

    final appState = AppState();
    await appState.init();
    final awarded = await appState.recordPronunciationAttempt(
      drill: drill,
      accuracyPercent: 85,
    );
    expect(awarded, isTrue);
    expect(appState.progress.completedPronunciationIds.contains(drill.id), isTrue);
    expect(appState.progress.bestPronunciationScores[drill.id], equals(85));
  });

  testWidgets('DailyVocabScreen displays daily vocabulary set, meanings, and voice playback', (tester) async {
    final daily = LearningContent.dailyVocabularySet(count: 5);
    expect(daily.length, equals(5));
    expect(daily.map((w) => w.id).toSet().length, equals(5));

    final appState = AppState();
    await appState.init();

    await tester.pumpWidget(
      MaterialApp(
        home: DailyVocabScreen(appState: appState),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Daily Vocabulary'), findsOneWidget);
    expect(find.text("Today's English Words"), findsOneWidget);
    expect(find.text('Play all (5 words & meanings)'), findsOneWidget);
    expect(find.text(daily.first.word), findsOneWidget);
    expect(find.text(daily.first.definition), findsOneWidget);
  });

  testWidgets('QuizScreen supports multiple-choice answering and voice playback controls', (tester) async {
    final appState = AppState();
    await appState.init();

    await tester.pumpWidget(
      MaterialApp(
        home: QuizScreen(appState: appState),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Interactive Quiz'), findsOneWidget);
    expect(find.text('Auto-read questions & feedback'), findsOneWidget);

    await tester.tap(find.text('Begin Quiz'));
    await tester.pumpAndSettle();

    final firstQ = LearningContent.quizQuestions.first;
    expect(find.text(firstQ.prompt), findsOneWidget);
    expect(find.text('Listen to question & choices'), findsOneWidget);

    await tester.tap(find.text(firstQ.options[firstQ.correctIndex]));
    await tester.pumpAndSettle();

    expect(find.text('Correct!'), findsOneWidget);
    expect(find.text('Hear explanation'), findsOneWidget);
  });

  test('AiPhoneResponder adapts caller replies and detects natural call closing', () {
    final opener = AiPhoneResponder.openingLine(
      scenarioId: 'call_beg_clinic',
      callerName: 'Claire',
      callerRole: 'Clinic Receptionist',
    );
    expect(opener, contains('Claire'));

    final turn1 = AiPhoneResponder.generateCallerReply(
      scenarioId: 'call_beg_clinic',
      category: 'Personal',
      callerName: 'Claire',
      userText: 'Hi Claire, I would like to book an appointment please.',
      turnIndex: 0,
    );
    expect(turn1.callerReply, isNotEmpty);
    expect(turn1.callResolved, isFalse);

    final closing = AiPhoneResponder.generateCallerReply(
      scenarioId: 'call_beg_clinic',
      category: 'Personal',
      callerName: 'Claire',
      userText: 'Thank you so much, goodbye!',
      turnIndex: 2,
    );
    expect(closing.callResolved, isTrue);
  });

  testWidgets('AiPhoneRoleplayScreen renders live call UI and processes spoken/typed replies', (tester) async {
    final appState = AppState();
    await appState.init();
    final scenario = LearningContent.phoneScenarios.first;

    await tester.pumpWidget(
      MaterialApp(
        home: AiPhoneRoleplayScreen(
          scenario: scenario,
          appState: appState,
        ),
      ),
    );
    await tester.pump();

    expect(find.text('${scenario.category} AI Call'), findsOneWidget);
    expect(find.text('Caller voice playback'), findsOneWidget);

    await tester.enterText(
      find.byType(TextField),
      'Hi Claire, I would like to book an appointment.',
    );
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump();

    expect(
      find.text('Hi Claire, I would like to book an appointment.'),
      findsOneWidget,
    );

    await tester.tap(find.text('End'));
    await tester.pump();
    expect(find.text('Call Completed!'), findsOneWidget);
  });

  testWidgets('AudioRecorderCard renders Record, Stop, Playback, and Delete controls', (tester) async {
    final recorder = AudioRecordingService();
    addTearDown(recorder.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AudioRecorderCard(recordingService: recorder),
        ),
      ),
    );

    expect(find.text('Voice Recorder'), findsOneWidget);
    expect(find.text('Ready to record'), findsOneWidget);
    expect(find.text('Record'), findsOneWidget);
    expect(find.text('Playback'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);

    recorder.addClipForTest(
      RecordedClip(
        id: 'clip_1',
        path: 'sample.m4a',
        durationSeconds: 7,
        createdAt: DateTime(2026, 12, 31),
      ),
    );
    await tester.pump();

    expect(find.text('Recorded (00:07)'), findsOneWidget);
    expect(find.text('00:07'), findsOneWidget);

    await tester.tap(find.text('Delete'));
    await tester.pump();
    expect(find.text('Ready to record'), findsOneWidget);
    expect(recorder.hasRecording, isFalse);
  });

  testWidgets('ProgressDashboardScreen displays performance metrics and learning history', (tester) async {
    final appState = AppState();
    await appState.init();

    await appState.completeLesson(LearningContent.lessons.first);
    await appState.recordQuizResult(score: 4, total: 5);

    expect(appState.progress.learningHistory.length, equals(2));
    expect(appState.overallMasteryRatio, greaterThan(0));

    await tester.pumpWidget(
      MaterialApp(
        home: ProgressDashboardScreen(appState: appState),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Progress Dashboard'), findsOneWidget);
    expect(find.text('Skill Breakdown'), findsOneWidget);
    expect(find.text('7-Day XP Performance'), findsOneWidget);
    expect(find.text('Learning History (2)'), findsOneWidget);
    expect(find.text('Fluency Quiz (4/5)'), findsOneWidget);
  });

  testWidgets('BookmarksScreen displays saved phone calls, speaking topics, and vocabulary', (tester) async {
    final appState = AppState();
    await appState.init();

    final call = LearningContent.phoneScenarios.first;
    final topic = LearningContent.speakingTopics.first;
    final word = LearningContent.vocabulary.first;

    await appState.toggleBookmarkedCall(call.id);
    await appState.toggleBookmarkedSpeaking(topic.id);
    await appState.toggleSavedWord(word.id);

    expect(appState.totalBookmarksCount, equals(3));

    await tester.pumpWidget(
      MaterialApp(
        home: BookmarksScreen(appState: appState),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bookmarks'), findsOneWidget);
    expect(find.text('Favorite Phone Calls'), findsOneWidget);
    expect(find.text('Favorite Speaking Topics'), findsOneWidget);
    expect(find.text('Saved Vocabulary'), findsOneWidget);
    expect(find.text(call.title), findsOneWidget);
    expect(find.text(topic.title), findsOneWidget);
    expect(find.text(word.word), findsOneWidget);
  });

  testWidgets('Daily practice reminder and learning streaks track settings and state', (tester) async {
    final appState = AppState();
    await appState.init();

    expect(appState.progress.reminderEnabled, isTrue);
    expect(appState.formattedReminderTime, equals('7:00 PM'));
    expect(appState.progress.streakFreezeAvailable, isTrue);

    await appState.setReminderTime(8, 30);
    expect(appState.formattedReminderTime, equals('8:30 AM'));

    await appState.completeLesson(LearningContent.lessons.first);
    expect(appState.progress.streakDays, equals(1));
    expect(appState.progress.longestStreakDays, equals(1));
    expect(appState.progress.activeDaysCount, equals(1));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StreakReminderCard(appState: appState),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Freeze'), findsOneWidget);
  });

  testWidgets('EditProfileScreen updates learner profile and account settings', (tester) async {
    final appState = AppState();
    await appState.init();

    await appState.signUp(
      name: 'Priya Sharma',
      email: 'priya@example.com',
      password: 'Password123',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: EditProfileScreen(appState: appState),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Edit Profile & Settings'), findsOneWidget);
    expect(find.text('Personal Details'), findsOneWidget);
    expect(find.text('Learning Preferences'), findsOneWidget);
    expect(find.text('Account Settings'), findsOneWidget);
    expect(find.text('priya@example.com'), findsWidgets);

    await appState.updateProfileDetails(
      name: 'Priya S.',
      bio: 'Preparing for global product interviews.',
      nativeLanguage: 'Tamil',
      learningGoal: 'Career & Interviews',
    );
    expect(appState.progress.learnerName, equals('Priya S.'));
    expect(appState.progress.bio, contains('interviews'));
    expect(appState.progress.nativeLanguage, equals('Tamil'));
    expect(appState.progress.learningGoal, equals('Career & Interviews'));
  });

  testWidgets('AppRoutes generates valid routes for all application pages', (tester) async {
    final appState = AppState();
    await appState.init();

    final routeArgs = <String, Object?>{
      AppRoutes.phoneCall: LearningContent.phoneScenarios.first,
      AppRoutes.aiPhoneRoleplay: LearningContent.phoneScenarios.first,
      AppRoutes.speakingSession: LearningContent.speakingTopics.first,
      AppRoutes.lessonDetail: LearningContent.lessons.first,
    };

    for (final routeName in AppRoutes.all) {
      final route = AppRoutes.generateRoute(
        RouteSettings(name: routeName, arguments: routeArgs[routeName]),
        appState,
      );
      expect(route, isA<MaterialPageRoute<void>>(),
          reason: 'Failed generating route $routeName');
    }

    final unknown = AppRoutes.generateRoute(
      const RouteSettings(name: '/does-not-exist'),
      appState,
    );
    expect(unknown, isA<MaterialPageRoute<void>>());
  });

  testWidgets('Bottom navigation tabs, theme toggle, and Profile menus respond cleanly', (tester) async {
    final appState = AppState();
    await appState.init();
    await appState.continueAsGuest();

    await tester.pumpWidget(CalloraLangApp(appState: appState));
    await tester.pumpAndSettle();

    // Switch through all 5 bottom navigation destinations
    for (final label in <String>['Learn', 'Practice', 'Dictionary', 'Profile', 'Home']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    // Open Profile and verify interactive menu controls exist
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Auto'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
    expect(find.text('Edit Profile & Account Settings'), findsOneWidget);
    expect(find.text('Saved Bookmarks (0)'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(appState.themeMode, equals(ThemeMode.dark));
  });

  test('SpeechService handles microphone lifecycle, pause state, and AI recognition', () async {
    final speech = SpeechService();
    expect(speech.isListening, isFalse);
    expect(speech.listenState, equals(SpeechListenState.idle));

    final stopped = await speech.stopListening();
    expect(stopped, isEmpty);
    await speech.cancel();
    expect(speech.listenState, equals(SpeechListenState.idle));

    // Verify AI voice recognition & sentence completion together
    expect(SpeechService.isCompleteSentence('I want to practice English'), isTrue);
    expect(SpeechService.isCompleteSentence('I want to'), isFalse);
    expect(
      SpeechService.formatSentence('how can i improve my pronunciation'),
      equals('How can i improve my pronunciation?'),
    );
  });

  test('AiVoiceCoach & AiPhoneResponder generate intelligent responses across intents', () {
    for (final persona in VoicePersona.all) {
      final workReply = AiVoiceCoach.generateReply(
        userText: 'I have a job interview tomorrow and I am very tired',
        persona: persona,
        turnCount: 0,
      );
      expect(workReply.spokenReply.trim(), isNotEmpty);
      expect(workReply.vocabularyBoost, isNotNull);

      final byeReply = AiVoiceCoach.generateReply(
        userText: 'Goodbye, talk later!',
        persona: persona,
        turnCount: 1,
      );
      expect(byeReply.spokenReply.toLowerCase(), contains('day'));
    }

    final eduTurn = AiPhoneResponder.generateCallerReply(
      scenarioId: 'call_edu_advisor',
      category: 'Educational',
      callerName: 'Prof. Patel',
      userText: 'I have a question about registering for Data Visualization.',
      turnIndex: 0,
    );
    expect(eduTurn.callerReply, isNotEmpty);
    expect(eduTurn.callResolved, isFalse);
  });

  testWidgets('VoiceChatScreen supports persona switching, AI responses, and TTS controls', (tester) async {
    final appState = AppState();
    await appState.init();

    await tester.pumpWidget(
      MaterialApp(
        home: VoiceChatScreen(appState: appState),
      ),
    );
    await tester.pump();

    expect(find.text('AI Voice Conversation'), findsOneWidget);
    expect(find.text('AI Voice Playback'), findsOneWidget);
    expect(find.text('Aria'), findsOneWidget);
    expect(find.text('Marcus'), findsOneWidget);

    await tester.tap(find.text('Marcus'));
    await tester.pump();
    expect(find.textContaining('Marcus'), findsWidgets);

    await tester.enterText(
      find.byType(TextField),
      'I am preparing for a software developer job interview.',
    );
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump();

    expect(
      find.text('I am preparing for a software developer job interview.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Done'));
    await tester.pump();
    expect(appState.progress.completedVoiceSessions, equals(1));
  });
}

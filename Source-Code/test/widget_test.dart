import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:calloralang/app.dart';
import 'package:calloralang/data/learning_content.dart';
import 'package:calloralang/providers/app_state.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('CalloraLang renders bottom navigation and Home overview', (tester) async {
    final appState = AppState();
    await appState.init();

    await tester.pumpWidget(CalloraLangApp(appState: appState));
    await tester.pumpAndSettle();

    expect(find.text('CalloraLang'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Learn'), findsOneWidget);
    expect(find.text('Practice'), findsOneWidget);
    expect(find.text('Dictionary'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Quick Practice'), findsOneWidget);
    expect(find.text('Word of the Day'), findsOneWidget);
  });

  testWidgets('Navigating across tabs displays expected screens', (tester) async {
    final appState = AppState();
    await appState.init();

    await tester.pumpWidget(CalloraLangApp(appState: appState));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Learn'));
    await tester.pumpAndSettle();
    expect(find.text('Learning Path'), findsOneWidget);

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
}

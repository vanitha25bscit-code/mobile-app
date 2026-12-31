/// Core domain models for CalloraLang English learning content.
class CefrLevel {
  const CefrLevel._();

  static const String a1 = 'A1';
  static const String a2 = 'A2';
  static const String b1 = 'B1';
  static const String b2 = 'B2';
  static const String c1 = 'C1';

  static const List<String> all = <String>[a1, a2, b1, b2, c1];

  static String label(String code) {
    switch (code) {
      case a1:
        return 'Beginner';
      case a2:
        return 'Elementary';
      case b1:
        return 'Intermediate';
      case b2:
        return 'Upper Intermediate';
      case c1:
        return 'Advanced';
      default:
        return 'All Levels';
    }
  }
}

class LessonVocab {
  const LessonVocab({
    required this.term,
    required this.phonetic,
    required this.meaning,
    required this.example,
  });

  final String term;
  final String phonetic;
  final String meaning;
  final String example;
}

class DialogueLine {
  const DialogueLine({required this.speaker, required this.line});

  final String speaker;
  final String line;
}

class LessonCheck {
  const LessonCheck({
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

class Lesson {
  const Lesson({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.level,
    required this.category,
    required this.durationMinutes,
    required this.xpReward,
    required this.summary,
    required this.objectives,
    required this.grammarTitle,
    required this.grammarExplanation,
    required this.vocabulary,
    required this.dialogue,
    required this.check,
  });

  final String id;
  final String title;
  final String subtitle;
  final String level;
  final String category;
  final int durationMinutes;
  final int xpReward;
  final String summary;
  final List<String> objectives;
  final String grammarTitle;
  final String grammarExplanation;
  final List<LessonVocab> vocabulary;
  final List<DialogueLine> dialogue;
  final LessonCheck check;
}

class VocabWord {
  const VocabWord({
    required this.id,
    required this.word,
    required this.phonetic,
    required this.partOfSpeech,
    required this.level,
    required this.category,
    required this.definition,
    required this.example,
    required this.synonyms,
  });

  final String id;
  final String word;
  final String phonetic;
  final String partOfSpeech;
  final String level;
  final String category;
  final String definition;
  final String example;
  final List<String> synonyms;
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.category,
    required this.level,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String category;
  final String level;
  final String prompt;
  final List<String> options;
  final int correctIndex;
  final String explanation;
}

class SentenceChallenge {
  const SentenceChallenge({
    required this.id,
    required this.level,
    required this.prompt,
    required this.tokens,
    required this.answer,
    required this.hint,
    required this.grammarNote,
  });

  final String id;
  final String level;
  final String prompt;
  final List<String> tokens;
  final List<String> answer;
  final String hint;
  final String grammarNote;
}

class Achievement {
  const Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.iconName,
    required this.unlocked,
  });

  final String id;
  final String title;
  final String description;
  final String iconName;
  final bool unlocked;
}

class CallDifficulty {
  const CallDifficulty._();

  static const String beginner = 'Beginner';
  static const String intermediate = 'Intermediate';
  static const String advanced = 'Advanced';

  static const List<String> all = <String>[beginner, intermediate, advanced];
}

class CallCategory {
  const CallCategory._();

  static const String personal = 'Personal';
  static const String educational = 'Educational';
  static const String professional = 'Professional';

  static const List<String> all = <String>[
    personal,
    educational,
    professional,
  ];
}

class CallExchange {
  const CallExchange({
    required this.callerLine,
    required this.callerContext,
    required this.options,
    required this.bestOptionIndex,
    required this.feedback,
  });

  final String callerLine;
  final String callerContext;
  final List<String> options;
  final int bestOptionIndex;
  final String feedback;
}

class PhoneScenario {
  const PhoneScenario({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.difficulty,
    required this.cefr,
    required this.callerName,
    required this.callerRole,
    required this.durationMinutes,
    required this.xpReward,
    required this.usefulPhrases,
    required this.exchanges,
  });

  final String id;
  final String title;
  final String subtitle;
  final String category;
  final String difficulty;
  final String cefr;
  final String callerName;
  final String callerRole;
  final int durationMinutes;
  final int xpReward;
  final List<String> usefulPhrases;
  final List<CallExchange> exchanges;
}

class SpeakingPhrase {
  const SpeakingPhrase({
    required this.phrase,
    required this.phonetic,
    required this.focusTip,
  });

  final String phrase;
  final String phonetic;
  final String focusTip;
}

class SpeakingTopic {
  const SpeakingTopic({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.difficulty,
    required this.cefr,
    required this.situation,
    required this.durationMinutes,
    required this.xpReward,
    required this.warmUpQuestion,
    required this.keyPhrases,
    required this.guidedPrompt,
    required this.sampleResponse,
    required this.selfCheckPoints,
  });

  final String id;
  final String title;
  final String subtitle;
  final String difficulty;
  final String cefr;
  final String situation;
  final int durationMinutes;
  final int xpReward;
  final String warmUpQuestion;
  final List<SpeakingPhrase> keyPhrases;
  final String guidedPrompt;
  final String sampleResponse;
  final List<String> selfCheckPoints;
}

class PronunciationDrill {
  const PronunciationDrill({
    required this.id,
    required this.title,
    required this.targetText,
    required this.phonetic,
    required this.difficulty,
    required this.focusSound,
    required this.syllableBreakdown,
    required this.mouthTip,
    required this.commonMistake,
    required this.xpReward,
  });

  final String id;
  final String title;
  final String targetText;
  final String phonetic;
  final String difficulty;
  final String focusSound;
  final String syllableBreakdown;
  final String mouthTip;
  final String commonMistake;
  final int xpReward;
}

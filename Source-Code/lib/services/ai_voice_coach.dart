class VoicePersona {
  const VoicePersona({
    required this.id,
    required this.name,
    required this.role,
    required this.opener,
  });

  final String id;
  final String name;
  final String role;
  final String opener;

  static const List<VoicePersona> all = <VoicePersona>[
    VoicePersona(
      id: 'casual',
      name: 'Aria',
      role: 'Everyday English Partner',
      opener:
          "Hi! I'm Aria, your English speaking partner. How is your day going so far?",
    ),
    VoicePersona(
      id: 'career',
      name: 'Marcus',
      role: 'Career & Interview Coach',
      opener:
          "Hello! I'm Marcus. Let's practice workplace English. Tell me a bit about what you do or what role you're aiming for.",
    ),
    VoicePersona(
      id: 'travel',
      name: 'Elena',
      role: 'Travel & Café Companion',
      opener:
          "Welcome! I'm Elena. Imagine you just arrived in a new city. Where would you like to go first?",
    ),
    VoicePersona(
      id: 'academic',
      name: 'Dr. Reed',
      role: 'Academic & Debate Mentor',
      opener:
          "Good to speak with you! I'm Dr. Reed. Share an idea or topic you've been thinking about lately.",
    ),
  ];
}

class AiVoiceReply {
  const AiVoiceReply({
    required this.spokenReply,
    this.grammarTip,
    this.vocabularyBoost,
  });

  final String spokenReply;
  final String? grammarTip;
  final String? vocabularyBoost;
}

/// Intelligent offline-first conversational English AI coach.
///
/// Analyzes the user's spoken utterance for intent, topic, and common English
/// learner grammar slips, then crafts a natural, context-aware spoken reply
/// with a follow-up question to keep real-time voice dialogue flowing.
class AiVoiceCoach {
  const AiVoiceCoach._();

  static AiVoiceReply generateReply({
    required String userText,
    required VoicePersona persona,
    required int turnCount,
  }) {
    final raw = userText.trim();
    if (raw.isEmpty) {
      return const AiVoiceReply(
        spokenReply:
            "I didn't quite catch that. Could you say it one more time?",
      );
    }

    final lower = raw.toLowerCase();
    final grammarTip = _detectGrammarTip(lower);
    final vocabBoost = _detectVocabBoost(lower, persona.id);

    // 1. Clarification / repetition requests
    if (_matchesAny(lower, <String>[
      'repeat',
      'say that again',
      'pardon',
      'did not understand',
      "didn't understand",
      'slower',
    ])) {
      return AiVoiceReply(
        spokenReply:
            "Of course! Let me put that more simply: tell me about one thing you enjoy doing in your free time, and why you like it.",
        grammarTip: grammarTip,
        vocabularyBoost: 'Try saying: "Could you rephrase that, please?"',
      );
    }

    // 2. Farewell
    if (_matchesAny(lower, <String>[
      'bye',
      'goodbye',
      'see you',
      'talk later',
      'call it a day',
      'have to go',
    ])) {
      return AiVoiceReply(
        spokenReply:
            "It was wonderful speaking with you! Keep practicing a few minutes every day, and have a great rest of your day.",
        grammarTip: grammarTip,
        vocabularyBoost: vocabBoost,
      );
    }

    // 3. Greetings & how-are-you
    if (_matchesAny(lower, <String>[
      'hello',
      'hi ',
      'hey',
      'good morning',
      'good afternoon',
      'good evening',
      'how are you',
    ]) &&
        raw.split(RegExp(r'\s+')).length <= 8) {
      return AiVoiceReply(
        spokenReply:
            "I'm doing great, thank you for asking! What's one goal you're focusing on this week?",
        grammarTip: grammarTip,
        vocabularyBoost: vocabBoost,
      );
    }

    // 4. Work, career, interviews, meetings
    if (_matchesAny(lower, <String>[
      'work',
      'job',
      'office',
      'meeting',
      'project',
      'interview',
      'manager',
      'client',
      'company',
      'career',
      'software',
      'developer',
      'design',
    ])) {
      final replies = <String>[
        "That sounds like meaningful work! What part of your current project excites you the most?",
        "Great explanation. If you had to summarize your main responsibility in one sentence, how would you pitch it?",
        "Collaboration makes such a big difference at work. How do you usually align with your team before a deadline?",
      ];
      return AiVoiceReply(
        spokenReply: replies[turnCount % replies.length],
        grammarTip: grammarTip,
        vocabularyBoost: vocabBoost ?? 'Power phrase: "My top priority right now is..."',
      );
    }

    // 5. Study, university, learning English
    if (_matchesAny(lower, <String>[
      'study',
      'college',
      'university',
      'school',
      'exam',
      'class',
      'english',
      'learn',
      'practice',
      'course',
      'teacher',
      'research',
    ])) {
      final replies = <String>[
        "Practicing out loud like this is one of the fastest ways to build fluency! Which skill feels easier for you: speaking or listening?",
        "That's a smart focus. What motivates you to keep improving your English this year?",
        "Consistency beats intensity every time. How many minutes a day do you like to study?",
      ];
      return AiVoiceReply(
        spokenReply: replies[turnCount % replies.length],
        grammarTip: grammarTip,
        vocabularyBoost:
            vocabBoost ?? 'Natural phrase: "I\'m working on sharpening my fluency."',
      );
    }

    // 6. Travel, food, cafés, cities
    if (_matchesAny(lower, <String>[
      'travel',
      'trip',
      'city',
      'airport',
      'hotel',
      'coffee',
      'cafe',
      'food',
      'restaurant',
      'train',
      'flight',
      'visit',
    ])) {
      final replies = <String>[
        "I love that! When you visit a new place, do you prefer exploring famous landmarks or quiet local neighborhoods?",
        "Sounds delicious! If you were ordering right now in a busy café, how would you ask for a recommendation?",
        "Traveling teaches so many practical phrases. What's the next destination on your wish list?",
      ];
      return AiVoiceReply(
        spokenReply: replies[turnCount % replies.length],
        grammarTip: grammarTip,
        vocabularyBoost: vocabBoost ?? 'Useful phrase: "What do you recommend here?"',
      );
    }

    // 7. Feelings, busy day, tired, happy
    if (_matchesAny(lower, <String>[
      'tired',
      'busy',
      'stress',
      'happy',
      'excited',
      'good',
      'great',
      'fine',
      'okay',
      'wonderful',
      'tough',
    ])) {
      final isPositive = _matchesAny(lower, <String>[
        'happy',
        'excited',
        'good',
        'great',
        'wonderful',
      ]);
      return AiVoiceReply(
        spokenReply: isPositive
            ? "I'm glad to hear that! What happened today that put you in such a good mood?"
            : "I hear you — days can get intense. What helps you recharge when things feel busy?",
        grammarTip: grammarTip,
        vocabularyBoost: vocabBoost,
      );
    }

    // 8. User asked a question
    if (raw.endsWith('?') ||
        RegExp(r'^(what|why|how|when|where|who|can|could|would|do|does|is|are)\b')
            .hasMatch(lower)) {
      return AiVoiceReply(
        spokenReply:
            "That's a thoughtful question! In everyday English, keeping your point clear and specific works best. How would you answer that yourself?",
        grammarTip: grammarTip,
        vocabularyBoost: vocabBoost,
      );
    }

    // 9. Persona-tailored natural continuation
    switch (persona.id) {
      case 'career':
        return AiVoiceReply(
          spokenReply:
              "Clear and concise! Could you share one specific example or result that backs that up?",
          grammarTip: grammarTip,
          vocabularyBoost:
              vocabBoost ?? 'Try framing impact with: "As a result, we achieved..."',
        );
      case 'travel':
        return AiVoiceReply(
          spokenReply:
              "Got it! Now imagine the staff asks if you need anything else — how would you reply politely?",
          grammarTip: grammarTip,
          vocabularyBoost:
              vocabBoost ?? 'Polite closer: "That will be all, thank you so much."',
        );
      case 'academic':
        return AiVoiceReply(
          spokenReply:
              "Interesting perspective. What is the strongest counter-argument someone might raise, and how would you respond?",
          grammarTip: grammarTip,
          vocabularyBoost:
              vocabBoost ?? 'Academic linker: "While that is true, we must also consider..."',
        );
      default:
        final general = <String>[
          "That makes a lot of sense! Tell me a little more about what happened next.",
          "I really like how you expressed that. What made you decide to try it?",
          "Great flow! If you could change one thing about that experience, what would it be?",
        ];
        return AiVoiceReply(
          spokenReply: general[turnCount % general.length],
          grammarTip: grammarTip,
          vocabularyBoost: vocabBoost,
        );
    }
  }

  static bool _matchesAny(String text, List<String> keywords) {
    for (final kw in keywords) {
      if (text.contains(kw)) return true;
    }
    return false;
  }

  static String? _detectGrammarTip(String lower) {
    if (RegExp(r'\bi am agree\b').hasMatch(lower)) {
      return 'Tip: Say "I agree" instead of "I am agree".';
    }
    if (RegExp(r'\bi am live\b').hasMatch(lower)) {
      return 'Tip: Say "I live in..." rather than "I am live in...".';
    }
    if (RegExp(r'\bmore better\b').hasMatch(lower)) {
      return 'Tip: Use "much better" instead of "more better".';
    }
    if (RegExp(r'\bdiscuss about\b').hasMatch(lower)) {
      return 'Tip: "Discuss" needs no preposition — say "discuss the plan".';
    }
    if (RegExp(r'\binformations\b').hasMatch(lower)) {
      return 'Tip: "Information" is uncountable in English (no "-s").';
    }
    if (RegExp(r'\bsuggest me\b').hasMatch(lower)) {
      return 'Tip: Say "suggest that I..." or "recommend to me".';
    }
    if (RegExp(r'\byesterday i go\b').hasMatch(lower)) {
      return 'Tip: Use past tense with "yesterday" — "Yesterday I went...".';
    }
    return null;
  }

  static String? _detectVocabBoost(String lower, String personaId) {
    if (lower.contains('very good')) {
      return 'Upgrade "very good" → "outstanding" or "impressive".';
    }
    if (lower.contains('very tired')) {
      return 'Upgrade "very tired" → "exhausted" or "worn out".';
    }
    if (lower.contains('very happy')) {
      return 'Upgrade "very happy" → "thrilled" or "delighted".';
    }
    if (lower.contains('very important') && personaId == 'career') {
      return 'Upgrade "very important" → "critical" or "high-priority".';
    }
    return null;
  }
}

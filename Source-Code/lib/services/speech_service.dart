import 'dart:math' as math;

import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

class WordMatchResult {
  const WordMatchResult({required this.word, required this.matched});

  final String word;
  final bool matched;
}

class SpeechEvaluation {
  const SpeechEvaluation({
    required this.accuracyPercent,
    required this.matchedCount,
    required this.expectedCount,
    required this.wordMatches,
    required this.feedback,
  });

  final int accuracyPercent;
  final int matchedCount;
  final int expectedCount;
  final List<WordMatchResult> wordMatches;
  final String feedback;
}

class OptionMatchResult {
  const OptionMatchResult({
    required this.optionIndex,
    required this.similarityPercent,
  });

  final int optionIndex;
  final int similarityPercent;
}

/// AI-assisted English Speech-to-Text service & pronunciation accuracy scorer.
///
/// Uses `speech_to_text` (device/Google speech recognition on Android & Web
/// Speech API on Chrome) with English locale selection, partial results,
/// sound-level streaming, contraction-aware normalization, and word-level
/// alignment scoring.
class SpeechService {
  SpeechService({SpeechToText? engine}) : _engine = engine ?? SpeechToText();

  final SpeechToText _engine;
  bool _initialized = false;
  bool _available = false;
  String _activeLocaleId = 'en_US';
  String? _lastError;

  bool get isInitialized => _initialized;
  bool get isAvailable => _available;
  bool get isListening => _engine.isListening;
  String get activeLocaleId => _activeLocaleId;
  String? get lastError => _lastError;

  Future<bool> initialize({
    void Function(String status)? onStatus,
    void Function(String error)? onError,
  }) async {
    if (_initialized) return _available;
    try {
      _available = await _engine.initialize(
        onStatus: (status) => onStatus?.call(status),
        onError: (err) {
          _lastError = err.errorMsg;
          onError?.call(err.errorMsg);
        },
      );
      _initialized = true;
      if (_available) {
        final locales = await _engine.locales();
        final enUs = locales.where(
          (l) => l.localeId.toLowerCase() == 'en_us' || l.localeId.toLowerCase() == 'en-us',
        );
        if (enUs.isNotEmpty) {
          _activeLocaleId = enUs.first.localeId;
        } else {
          final anyEn = locales.where(
            (l) => l.localeId.toLowerCase().startsWith('en'),
          );
          if (anyEn.isNotEmpty) {
            _activeLocaleId = anyEn.first.localeId;
          }
        }
      }
    } catch (e) {
      _initialized = true;
      _available = false;
      _lastError = e.toString();
    }
    return _available;
  }

  Future<bool> startListening({
    required void Function(String words, bool isFinal, double confidence) onResult,
    void Function(double level)? onSoundLevel,
    void Function(String status)? onStatus,
    void Function(String error)? onError,
  }) async {
    final ready = await initialize(onStatus: onStatus, onError: onError);
    if (!ready) return false;

    try {
      await _engine.listen(
        onResult: (SpeechRecognitionResult result) {
          onResult(
            result.recognizedWords,
            result.finalResult,
            result.confidence,
          );
        },
        localeId: _activeLocaleId,
        listenFor: const Duration(seconds: 45),
        pauseFor: const Duration(seconds: 4),
        onSoundLevelChange: (level) => onSoundLevel?.call(level),
        listenOptions: SpeechListenOptions(
          listenMode: ListenMode.dictation,
          partialResults: true,
          cancelOnError: false,
        ),
      );
      return true;
    } catch (e) {
      _lastError = e.toString();
      onError?.call(_lastError!);
      return false;
    }
  }

  Future<void> stopListening() async {
    try {
      if (_engine.isListening) {
        await _engine.stop();
      }
    } catch (_) {
      // Ignore stop failures on platforms without active mic session.
    }
  }

  Future<void> cancel() async {
    try {
      await _engine.cancel();
    } catch (_) {
      // Ignore cancel failures safely.
    }
  }

  static const Map<String, String> _contractionMap = <String, String>{
    "i'm": 'i am',
    "you're": 'you are',
    "we're": 'we are',
    "they're": 'they are',
    "it's": 'it is',
    "that's": 'that is',
    "there's": 'there is',
    "i'd": 'i would',
    "you'd": 'you would',
    "i'll": 'i will',
    "you'll": 'you will',
    "we'll": 'we will',
    "i've": 'i have',
    "don't": 'do not',
    "doesn't": 'does not',
    "didn't": 'did not',
    "can't": 'cannot',
    "won't": 'will not',
    "wouldn't": 'would not',
    "couldn't": 'could not',
    "shouldn't": 'should not',
    "isn't": 'is not',
    "aren't": 'are not',
    "let's": 'let us',
  };

  /// Normalizes English text for fair spoken-to-written comparison.
  static List<String> tokenizeNormalized(String text) {
    var lower = text.toLowerCase().replaceAll('’', "'");
    _contractionMap.forEach((shortForm, expanded) {
      lower = lower.replaceAll(RegExp('\\b${RegExp.escape(shortForm)}\\b'), expanded);
    });
    final cleaned = lower.replaceAll(RegExp(r"[^a-z0-9\s]"), ' ');
    return cleaned
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
  }

  /// Evaluates spoken English accuracy against a target phrase or sentence.
  static SpeechEvaluation evaluateSpeech({
    required String expected,
    required String recognized,
  }) {
    final expectedRaw = expected
        .split(RegExp(r'\s+'))
        .where((w) => w.trim().isNotEmpty)
        .toList();
    final expectedNorm = tokenizeNormalized(expected);
    final spokenNorm = tokenizeNormalized(recognized);

    if (expectedNorm.isEmpty) {
      return const SpeechEvaluation(
        accuracyPercent: 0,
        matchedCount: 0,
        expectedCount: 0,
        wordMatches: <WordMatchResult>[],
        feedback: 'No target phrase provided.',
      );
    }

    if (spokenNorm.isEmpty) {
      return SpeechEvaluation(
        accuracyPercent: 0,
        matchedCount: 0,
        expectedCount: expectedNorm.length,
        wordMatches: expectedRaw
            .map((w) => WordMatchResult(word: w, matched: false))
            .toList(),
        feedback: 'Tap the microphone and speak clearly in English.',
      );
    }

    // Order-aware word matching (allows small skips or insertions).
    final matchedNormFlags = List<bool>.filled(expectedNorm.length, false);
    var searchStart = 0;
    for (var i = 0; i < expectedNorm.length; i++) {
      final target = expectedNorm[i];
      for (var j = searchStart; j < spokenNorm.length; j++) {
        if (_wordsClose(target, spokenNorm[j])) {
          matchedNormFlags[i] = true;
          searchStart = j + 1;
          break;
        }
      }
      // Also allow out-of-order fallback if not found ahead.
      if (!matchedNormFlags[i]) {
        for (var j = 0; j < spokenNorm.length; j++) {
          if (_wordsClose(target, spokenNorm[j])) {
            matchedNormFlags[i] = true;
            break;
          }
        }
      }
    }

    final matchedCount = matchedNormFlags.where((m) => m).length;
    final wordScore = matchedCount / expectedNorm.length;
    final charScore = _stringSimilarity(
      expectedNorm.join(' '),
      spokenNorm.join(' '),
    );
    final combined = ((wordScore * 0.65) + (charScore * 0.35)) * 100;
    final accuracy = combined.round().clamp(0, 100);

    // Map normalized matches back onto original display words.
    final displayMatches = <WordMatchResult>[];
    for (var i = 0; i < expectedRaw.length; i++) {
      final tokenNorm = tokenizeNormalized(expectedRaw[i]);
      final isMatched = tokenNorm.isEmpty
          ? true
          : tokenNorm.every((t) {
              for (var k = 0; k < expectedNorm.length; k++) {
                if (expectedNorm[k] == t && matchedNormFlags[k]) return true;
              }
              return false;
            });
      displayMatches.add(WordMatchResult(word: expectedRaw[i], matched: isMatched));
    }

    String feedback;
    if (accuracy >= 90) {
      feedback = 'Excellent clarity and pronunciation! Almost every word matched.';
    } else if (accuracy >= 70) {
      feedback = 'Great job! Slow down slightly on missed words for 90%+ accuracy.';
    } else if (accuracy >= 45) {
      feedback = 'Good attempt — try articulating each keyword clearly.';
    } else {
      feedback = 'Keep practicing! Read the highlighted words aloud and try again.';
    }

    return SpeechEvaluation(
      accuracyPercent: accuracy,
      matchedCount: matchedCount,
      expectedCount: expectedNorm.length,
      wordMatches: displayMatches,
      feedback: feedback,
    );
  }

  /// Finds which reply option best matches what the user spoke on a phone call.
  static OptionMatchResult matchBestOption({
    required String recognized,
    required List<String> options,
  }) {
    if (options.isEmpty) {
      return const OptionMatchResult(optionIndex: 0, similarityPercent: 0);
    }
    var bestIdx = 0;
    var bestScore = -1;
    for (var i = 0; i < options.length; i++) {
      final eval = evaluateSpeech(expected: options[i], recognized: recognized);
      if (eval.accuracyPercent > bestScore) {
        bestScore = eval.accuracyPercent;
        bestIdx = i;
      }
    }
    return OptionMatchResult(
      optionIndex: bestIdx,
      similarityPercent: bestScore.clamp(0, 100),
    );
  }

  static bool _wordsClose(String a, String b) {
    if (a == b) return true;
    if (a.length >= 4 && b.length >= 4) {
      return _levenshtein(a, b) <= 1;
    }
    return false;
  }

  static double _stringSimilarity(String a, String b) {
    if (a.isEmpty && b.isEmpty) return 1.0;
    if (a.isEmpty || b.isEmpty) return 0.0;
    final maxLen = math.max(a.length, b.length);
    final dist = _levenshtein(a, b);
    return (1.0 - (dist / maxLen)).clamp(0.0, 1.0);
  }

  static int _levenshtein(String s, String t) {
    final m = s.length;
    final n = t.length;
    if (m == 0) return n;
    if (n == 0) return m;

    var prev = List<int>.generate(n + 1, (j) => j);
    var curr = List<int>.filled(n + 1, 0);

    for (var i = 1; i <= m; i++) {
      curr[0] = i;
      for (var j = 1; j <= n; j++) {
        final cost = s.codeUnitAt(i - 1) == t.codeUnitAt(j - 1) ? 0 : 1;
        curr[j] = math.min(
          math.min(curr[j - 1] + 1, prev[j] + 1),
          prev[j - 1] + cost,
        );
      }
      final tmp = prev;
      prev = curr;
      curr = tmp;
    }
    return prev[n];
  }
}

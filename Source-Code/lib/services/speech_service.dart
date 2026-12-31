import 'dart:async';
import 'dart:math' as math;

import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

enum SpeechListenState { idle, listening, paused }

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

class PronunciationCorrection {
  const PronunciationCorrection({
    required this.targetWord,
    required this.heardWord,
    required this.tip,
  });

  final String targetWord;
  final String? heardWord;
  final String tip;
}

class PronunciationAnalysis {
  const PronunciationAnalysis({
    required this.evaluation,
    required this.verdict,
    required this.corrections,
  });

  final SpeechEvaluation evaluation;
  final String verdict;
  final List<PronunciationCorrection> corrections;
}

/// AI-assisted English Speech-to-Text service & pronunciation accuracy scorer.
///
/// Handles microphone permissions, English locale selection, partial/final
/// dictation streaming, natural mid-sentence pauses, and complete-sentence
/// detection with clean punctuation formatting.
class SpeechService {
  SpeechService({SpeechToText? engine}) : _engine = engine ?? SpeechToText();

  final SpeechToText _engine;
  bool _initialized = false;
  bool _available = false;
  String _activeLocaleId = 'en_US';
  String? _lastError;

  SpeechListenState _listenState = SpeechListenState.idle;
  Timer? _pauseTimer;
  Timer? _sentenceTimer;
  String _latestWords = '';
  double _latestConfidence = 0;
  bool _sessionFinished = false;

  bool get isInitialized => _initialized;
  bool get isAvailable => _available;
  bool get isListening => _listenState != SpeechListenState.idle || _engine.isListening;
  SpeechListenState get listenState => _listenState;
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
          _lastError = _friendlyError(err.errorMsg);
          onError?.call(_lastError!);
        },
      );
      _initialized = true;
      if (_available) {
        final locales = await _engine.locales();
        final enUs = locales.where(
          (l) =>
              l.localeId.toLowerCase() == 'en_us' ||
              l.localeId.toLowerCase() == 'en-us',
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
      _lastError = _friendlyError(e.toString());
    }
    return _available;
  }

  String _friendlyError(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains('permission') || lower.contains('not-allowed')) {
      return 'Microphone permission is required. Please allow microphone access and try again.';
    }
    if (lower.contains('no_match') || lower.contains('no-speech')) {
      return 'No speech detected. Speak a little closer to the microphone.';
    }
    if (lower.contains('network')) {
      return 'Speech service network issue. Check your connection or offline speech pack.';
    }
    return raw;
  }

  void _clearTimers() {
    _pauseTimer?.cancel();
    _pauseTimer = null;
    _sentenceTimer?.cancel();
    _sentenceTimer = null;
  }

  /// Starts microphone listening with generous pause tolerance and automatic
  /// complete-sentence detection.
  ///
  /// - [pauseTolerance] controls how long the user can pause mid-thought before
  ///   the speech engine times out (default 5 seconds).
  /// - [sentenceSilenceDelay] waits briefly after the user stops speaking
  ///   before finalizing a complete sentence (default 1.8 seconds).
  /// - [onStateChanged] reports `listening` vs `paused` vs `idle` so the UI
  ///   can show clear feedback during natural breathing pauses.
  Future<bool> startListening({
    required void Function(String words, bool isFinal, double confidence) onResult,
    void Function(double level)? onSoundLevel,
    void Function(SpeechListenState state)? onStateChanged,
    void Function(String status)? onStatus,
    void Function(String error)? onError,
    Duration listenFor = const Duration(seconds: 60),
    Duration pauseTolerance = const Duration(seconds: 5),
    Duration sentenceSilenceDelay = const Duration(milliseconds: 1800),
    bool autoFinalizeCompleteSentence = true,
  }) async {
    await stopListening();

    void setState(SpeechListenState next) {
      if (_listenState == next) return;
      _listenState = next;
      onStateChanged?.call(next);
    }

    final ready = await initialize(
      onStatus: (status) {
        onStatus?.call(status);
        if ((status == 'done' || status == 'notListening') && !_sessionFinished) {
          _sessionFinished = true;
          _clearTimers();
          final buffered = _latestWords.trim();
          setState(SpeechListenState.idle);
          if (buffered.isNotEmpty) {
            onResult(formatSentence(buffered), true, _latestConfidence);
          }
        }
      },
      onError: (err) {
        _clearTimers();
        _sessionFinished = true;
        setState(SpeechListenState.idle);
        onError?.call(err);
      },
    );

    if (!ready) {
      setState(SpeechListenState.idle);
      return false;
    }

    final hasPerm = await _engine.hasPermission;
    if (!hasPerm) {
      _lastError =
          'Microphone permission denied. Enable microphone access in settings.';
      onError?.call(_lastError!);
      setState(SpeechListenState.idle);
      return false;
    }

    _latestWords = '';
    _latestConfidence = 0;
    _sessionFinished = false;
    setState(SpeechListenState.listening);

    try {
      await _engine.listen(
        onResult: (SpeechRecognitionResult result) {
          if (_sessionFinished) return;
          final words = result.recognizedWords.trim();
          if (words.isNotEmpty) {
            _latestWords = words;
          }
          if (result.confidence > 0) {
            _latestConfidence = result.confidence;
          }

          if (result.finalResult) {
            _sessionFinished = true;
            _clearTimers();
            setState(SpeechListenState.idle);
            final finalized = _latestWords.isNotEmpty
                ? formatSentence(_latestWords)
                : '';
            onResult(finalized, true, _latestConfidence);
            return;
          }

          // Active speech arrived: mark listening and reset pause/sentence timers.
          setState(SpeechListenState.listening);
          onResult(_latestWords, false, _latestConfidence);

          _clearTimers();
          if (_latestWords.isNotEmpty) {
            _pauseTimer = Timer(const Duration(milliseconds: 900), () {
              if (!_sessionFinished) {
                setState(SpeechListenState.paused);
              }
            });

            if (autoFinalizeCompleteSentence &&
                isCompleteSentence(_latestWords)) {
              _sentenceTimer = Timer(sentenceSilenceDelay, () async {
                if (_sessionFinished) return;
                _sessionFinished = true;
                _clearTimers();
                final finalized = formatSentence(_latestWords);
                setState(SpeechListenState.idle);
                try {
                  if (_engine.isListening) {
                    await _engine.stop();
                  }
                } catch (_) {}
                onResult(finalized, true, _latestConfidence);
              });
            }
          }
        },
        localeId: _activeLocaleId,
        listenFor: listenFor,
        pauseFor: pauseTolerance,
        onSoundLevelChange: (level) => onSoundLevel?.call(level),
        listenOptions: SpeechListenOptions(
          listenMode: ListenMode.dictation,
          partialResults: true,
          cancelOnError: false,
        ),
      );
      return true;
    } catch (e) {
      _clearTimers();
      _sessionFinished = true;
      _lastError = _friendlyError(e.toString());
      setState(SpeechListenState.idle);
      onError?.call(_lastError!);
      return false;
    }
  }

  /// Stops listening cleanly and returns any buffered formatted sentence.
  Future<String> stopListening() async {
    _clearTimers();
    _sessionFinished = true;
    _listenState = SpeechListenState.idle;
    final buffered = _latestWords.trim();
    try {
      if (_engine.isListening) {
        await _engine.stop();
      }
    } catch (_) {
      // Ignore stop failures on platforms without active mic session.
    }
    return buffered.isEmpty ? '' : formatSentence(buffered);
  }

  Future<void> cancel() async {
    _clearTimers();
    _sessionFinished = true;
    _listenState = SpeechListenState.idle;
    _latestWords = '';
    try {
      await _engine.cancel();
    } catch (_) {
      // Ignore cancel failures safely.
    }
  }

  /// Detects whether a spoken transcript represents a complete English sentence
  /// or natural standalone utterance (avoiding premature cutoffs on fragments).
  static bool isCompleteSentence(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return false;
    if (RegExp(r'[.?!]$').hasMatch(trimmed)) return true;

    final words = trimmed.split(RegExp(r'\s+'));
    if (words.length < 3) return false;

    final last = words.last.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
    // Avoid finalizing while the speaker paused right after a dangling connector.
    const danglingEndings = <String>{
      'and',
      'or',
      'but',
      'so',
      'because',
      'if',
      'when',
      'while',
      'that',
      'which',
      'who',
      'to',
      'for',
      'with',
      'in',
      'on',
      'at',
      'of',
      'the',
      'a',
      'an',
      'my',
      'your',
      'our',
      'their',
      'is',
      'are',
      'was',
      'were',
      'will',
      'would',
      'could',
      'should',
      'can',
    };
    if (danglingEndings.contains(last)) return false;

    return true;
  }

  /// Formats a recognized spoken sentence with clean capitalization and
  /// terminal punctuation (`.` or `?`).
  static String formatSentence(String text) {
    final collapsed = text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (collapsed.isEmpty) return '';

    final capitalized =
        '${collapsed[0].toUpperCase()}${collapsed.substring(1)}';
    if (RegExp(r'[.?!]$').hasMatch(capitalized)) {
      return capitalized;
    }

    final lower = capitalized.toLowerCase();
    final startsAsQuestion = RegExp(
      r'^(what|why|how|when|where|who|whose|whom|which|can|could|would|will|should|do|does|did|is|are|am|was|were|have|has|had|may)\b',
    ).hasMatch(lower);

    return startsAsQuestion ? '$capitalized?' : '$capitalized.';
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
      lower = lower.replaceAll(
        RegExp('\\b${RegExp.escape(shortForm)}\\b'),
        expanded,
      );
    });
    final cleaned = lower.replaceAll(RegExp(r'[^a-z0-9\s]'), ' ');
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
      displayMatches.add(
        WordMatchResult(word: expectedRaw[i], matched: isMatched),
      );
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

  /// Generates instant word-level pronunciation feedback & specific corrections.
  static PronunciationAnalysis analyzePronunciation({
    required String expected,
    required String recognized,
    String? focusHint,
  }) {
    final evaluation = evaluateSpeech(
      expected: expected,
      recognized: recognized,
    );
    final spokenTokens = tokenizeNormalized(recognized);

    String verdict;
    if (evaluation.accuracyPercent >= 90) {
      verdict = 'Excellent Clarity';
    } else if (evaluation.accuracyPercent >= 70) {
      verdict = 'Good — Passed!';
    } else if (evaluation.accuracyPercent >= 45) {
      verdict = 'Almost There';
    } else {
      verdict = 'Needs Practice';
    }

    final corrections = <PronunciationCorrection>[];
    final seenTargets = <String>{};

    for (final wm in evaluation.wordMatches) {
      if (wm.matched) continue;
      final cleanTarget = wm.word.replaceAll(RegExp(r'[^a-zA-Z]'), '');
      if (cleanTarget.isEmpty) continue;
      final lower = cleanTarget.toLowerCase();
      if (seenTargets.contains(lower)) continue;
      seenTargets.add(lower);

      // Find closest spoken word (if any) to highlight what was heard instead.
      String? closestHeard;
      var bestSim = 0.0;
      for (final st in spokenTokens) {
        final sim = _stringSimilarity(lower, st);
        if (sim > bestSim && sim >= 0.4) {
          bestSim = sim;
          closestHeard = st;
        }
      }

      corrections.add(
        PronunciationCorrection(
          targetWord: cleanTarget,
          heardWord: closestHeard,
          tip: _wordCorrectionTip(lower, focusHint),
        ),
      );
    }

    return PronunciationAnalysis(
      evaluation: evaluation,
      verdict: verdict,
      corrections: corrections,
    );
  }

  static String _wordCorrectionTip(String word, String? focusHint) {
    if (word.contains('th')) {
      return 'Place your tongue lightly between your teeth for "th" in "$word".';
    }
    if (word.startsWith('v') || word.contains('v')) {
      return 'Gently touch top teeth to bottom lip for the /v/ in "$word".';
    }
    if (word.startsWith('w')) {
      return 'Round both lips forward (no teeth) for the /w/ in "$word".';
    }
    if (word.endsWith('ed')) {
      return 'Keep the "-ed" ending crisp and avoid adding an extra syllable unless it ends in t/d.';
    }
    if (word == 'wednesday') {
      return 'Pronounce as 2 syllables: "WENZ-day" (silent d).';
    }
    if (word == 'calm') {
      return 'Keep the "l" silent: say "kahm".';
    }
    if (word == 'scheduled') {
      return 'Start with "SKED-" (or "SHED-") and end with a crisp /d/.';
    }
    if (focusHint != null && focusHint.trim().isNotEmpty) {
      return 'Articulate "$word" slowly and clearly. Focus: $focusHint.';
    }
    return 'Break "$word" into syllables and pronounce each sound clearly.';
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

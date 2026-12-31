import 'package:material_ui/material_ui.dart';

import '../data/learning_content.dart';
import '../models/learning_models.dart';
import '../providers/app_state.dart';
import '../services/audio_recording_service.dart';
import '../services/speech_service.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import '../widgets/audio_recorder_card.dart';
import '../widgets/gradient_card.dart';
import '../widgets/icon_badge.dart';
import '../widgets/tts_control_bar.dart';

class PronunciationScreen extends StatefulWidget {
  const PronunciationScreen({
    super.key,
    required this.appState,
    this.speechService,
    this.ttsService,
  });

  final AppState appState;
  final SpeechService? speechService;
  final TtsService? ttsService;

  @override
  State<PronunciationScreen> createState() => _PronunciationScreenState();
}

class _PronunciationScreenState extends State<PronunciationScreen> {
  late final SpeechService _speechService;
  late final TtsService _ttsService;
  late final AudioRecordingService _recordingService;
  late final bool _ownsSpeech;
  late final bool _ownsTts;

  String _difficultyFilter = 'All';
  int _selectedIndex = 0;

  bool _isListening = false;
  SpeechListenState _listenState = SpeechListenState.idle;
  double _soundLevel = 0;
  String _recognizedText = '';
  String? _speechNotice;
  PronunciationAnalysis? _analysis;

  static const List<String> _filters = <String>[
    'All',
    ...CallDifficulty.all,
  ];

  @override
  void initState() {
    super.initState();
    _ownsSpeech = widget.speechService == null;
    _ownsTts = widget.ttsService == null;
    _speechService = widget.speechService ?? SpeechService();
    _ttsService = widget.ttsService ?? TtsService();
    _recordingService = AudioRecordingService();
  }

  @override
  void dispose() {
    if (_ownsSpeech) _speechService.cancel();
    if (_ownsTts) _ttsService.stop();
    _recordingService.dispose();
    super.dispose();
  }

  List<PronunciationDrill> get _drills {
    if (_difficultyFilter == 'All') return LearningContent.pronunciationDrills;
    return LearningContent.pronunciationDrills
        .where((d) => d.difficulty == _difficultyFilter)
        .toList();
  }

  Color _difficultyColor(String difficulty) {
    switch (difficulty) {
      case CallDifficulty.beginner:
        return AppTheme.successGreen;
      case CallDifficulty.intermediate:
        return AppTheme.primarySeed;
      case CallDifficulty.advanced:
        return AppTheme.irisViolet;
      default:
        return AppTheme.primarySeed;
    }
  }

  Future<void> _toggleMic(PronunciationDrill drill) async {
    if (_isListening) {
      final finalized = await _speechService.stopListening();
      if (!mounted) return;
      final spoken = finalized.isNotEmpty ? finalized : _recognizedText.trim();
      setState(() {
        _isListening = false;
        _listenState = SpeechListenState.idle;
        _soundLevel = 0;
      });
      if (spoken.isNotEmpty) {
        await _evaluateAndRecord(drill, spoken);
      }
      return;
    }

    await _ttsService.stop();
    setState(() {
      _speechNotice = null;
      _recognizedText = '';
      _analysis = null;
    });

    final started = await _speechService.startListening(
      autoFinalizeCompleteSentence: true,
      pauseTolerance: const Duration(seconds: 5),
      sentenceSilenceDelay: const Duration(milliseconds: 1800),
      onStateChanged: (state) {
        if (!mounted) return;
        setState(() {
          _listenState = state;
          _isListening = state != SpeechListenState.idle;
          if (state == SpeechListenState.idle) _soundLevel = 0;
        });
      },
      onResult: (words, isFinal, _) {
        if (!mounted) return;
        final liveAnalysis = SpeechService.analyzePronunciation(
          expected: drill.targetText,
          recognized: words,
          focusHint: drill.focusSound,
        );
        setState(() {
          _recognizedText = words;
          _analysis = liveAnalysis;
          if (isFinal) {
            _isListening = false;
            _listenState = SpeechListenState.idle;
            _soundLevel = 0;
          }
        });
        if (isFinal && words.trim().isNotEmpty) {
          _evaluateAndRecord(drill, words);
        }
      },
      onSoundLevel: (level) {
        if (!mounted) return;
        setState(() => _soundLevel = ((level + 2) / 12).clamp(0.0, 1.0));
      },
      onError: (err) {
        if (!mounted) return;
        setState(() {
          _isListening = false;
          _listenState = SpeechListenState.idle;
          _soundLevel = 0;
          _speechNotice = 'Microphone notice: $err';
        });
      },
    );

    if (!mounted) return;
    if (started) {
      setState(() {
        _isListening = true;
        _listenState = SpeechListenState.listening;
      });
    } else {
      setState(() {
        _isListening = false;
        _listenState = SpeechListenState.idle;
        _speechNotice = _speechService.lastError ??
            'Microphone or speech recognition is unavailable on this device.';
      });
    }
  }

  Future<void> _evaluateAndRecord(
    PronunciationDrill drill,
    String spoken,
  ) async {
    final result = SpeechService.analyzePronunciation(
      expected: drill.targetText,
      recognized: spoken,
      focusHint: drill.focusSound,
    );
    setState(() {
      _recognizedText = spoken;
      _analysis = result;
    });
    final earnedNew = await widget.appState.recordPronunciationAttempt(
      drill: drill,
      accuracyPercent: result.evaluation.accuracyPercent,
    );
    if (earnedNew && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Pronunciation mastered! +${drill.xpReward} XP earned.',
          ),
        ),
      );
    }
  }

  void _selectDrill(int index) {
    _speechService.stopListening();
    _ttsService.stop();
    setState(() {
      _selectedIndex = index;
      _isListening = false;
      _listenState = SpeechListenState.idle;
      _soundLevel = 0;
      _recognizedText = '';
      _speechNotice = null;
      _analysis = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final drills = _drills;
    final safeIdx = drills.isEmpty ? 0 : _selectedIndex % drills.length;
    final drill = drills[safeIdx];
    final completedIds = widget.appState.progress.completedPronunciationIds;
    final bestScore = widget.appState.progress.bestPronunciationScores[drill.id] ?? 0;
    final accent = _difficultyColor(drill.difficulty);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Pronunciation Coach',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          GradientCard(
            gradient: AppTheme.oceanGradient,
            shadowColor: AppTheme.skyCyan,
            padding: const EdgeInsets.all(18),
            borderRadius: 24,
            child: Row(
              children: [
                const IconBadge(
                  icon: Icons.spatial_audio_off_rounded,
                  gradient: LinearGradient(
                    colors: <Color>[Color(0x44FFFFFF), Color(0x22FFFFFF)],
                  ),
                  size: 50,
                  iconSize: 25,
                  radius: 15,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Instant Feedback & Fixes',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${completedIds.length}/${LearningContent.pronunciationDrills.length} drills mastered (70%+ accuracy)',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final diff = _filters[index];
                return FilterChip(
                  label: Text(diff),
                  selected: _difficultyFilter == diff,
                  onSelected: (_) => setState(() {
                    _difficultyFilter = diff;
                    _selectDrill(0);
                  }),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: drills.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final d = drills[index];
                final isSelected = index == safeIdx;
                final mastered = completedIds.contains(d.id);
                return ChoiceChip(
                  avatar: mastered
                      ? const Icon(Icons.check_circle_rounded,
                          size: 16, color: AppTheme.successGreen)
                      : null,
                  label: Text(d.title),
                  selected: isSelected,
                  onSelected: (_) => _selectDrill(index),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${drill.difficulty} · ${drill.focusSound}',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: accent,
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (bestScore > 0)
                        Text(
                          'Best: $bestScore%',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                            color: bestScore >= 70
                                ? AppTheme.successGreen
                                : scheme.primary,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '"${drill.targetText}"',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          height: 1.32,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    drill.phonetic,
                    style: TextStyle(
                      color: scheme.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SYLLABLE RHYTHM',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                letterSpacing: 0.8,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          drill.syllableBreakdown,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  TtsControlBar(
                    ttsService: _ttsService,
                    text: drill.targetText,
                    playbackId: 'pron_${drill.id}',
                    label: 'Listen to model pronunciation',
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton.icon(
                      onPressed: () => _toggleMic(drill),
                      style: FilledButton.styleFrom(
                        backgroundColor:
                            _isListening ? AppTheme.accentCoral : scheme.primary,
                      ),
                      icon: Icon(
                        _isListening ? Icons.stop_rounded : Icons.mic_rounded,
                      ),
                      label: Text(
                        _listenState == SpeechListenState.paused
                            ? 'Pause detected — keep speaking or Stop'
                            : (_isListening
                                ? 'Listening... Tap to Stop'
                                : 'Speak & Check Pronunciation'),
                      ),
                    ),
                  ),
                  if (_isListening) ...[
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: _soundLevel > 0 ? _soundLevel : null,
                        minHeight: 6,
                        color: AppTheme.accentCoral,
                      ),
                    ),
                  ],
                  if (_speechNotice != null) ...[
                    const SizedBox(height: 10),
                    Text(
                      _speechNotice!,
                      style: TextStyle(
                        color: scheme.error,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (_analysis != null) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: (_analysis!.evaluation.accuracyPercent >= 70
                                    ? AppTheme.successGreen
                                    : AppTheme.accentCoral)
                                .withValues(alpha: 0.14),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${_analysis!.evaluation.accuracyPercent}% · ${_analysis!.verdict}',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: _analysis!.evaluation.accuracyPercent >= 70
                                  ? AppTheme.successGreen
                                  : AppTheme.accentCoral,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${_analysis!.evaluation.matchedCount}/${_analysis!.evaluation.expectedCount} words',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                    if (_recognizedText.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        'Heard: "$_recognizedText"',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: _analysis!.evaluation.wordMatches.map((wm) {
                        final color = wm.matched
                            ? AppTheme.successGreen
                            : AppTheme.accentCoral;
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: color.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Text(
                            wm.word,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                              color: color,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    if (_analysis!.corrections.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(
                        'Instant Corrections',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 8),
                      ..._analysis!.corrections.map((corr) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.accentCoral.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppTheme.accentCoral.withValues(alpha: 0.3),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  corr.heardWord != null
                                      ? 'Target: "${corr.targetWord}" (heard "${corr.heardWord}")'
                                      : 'Missed: "${corr.targetWord}"',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.accentCoral,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  corr.tip,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ] else ...[
                      const SizedBox(height: 10),
                      const Text(
                        'No corrections needed — every word was clear and accurate!',
                        style: TextStyle(
                          color: AppTheme.successGreen,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 16),
          AudioRecorderCard(
            recordingService: _recordingService,
            title: 'Record & Compare Take',
            subtitle: 'Record yourself saying the sentence, play it back, or delete and try again.',
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.record_voice_over_rounded,
                          size: 18, color: AppTheme.primarySeed),
                      const SizedBox(width: 8),
                      Text(
                        'Mouth & Tongue Tip',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(drill.mouthTip, style: const TextStyle(height: 1.4)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(Icons.warning_amber_rounded,
                          size: 18, color: AppTheme.warmAmber),
                      const SizedBox(width: 8),
                      Text(
                        'Common Mistake',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(drill.commonMistake, style: const TextStyle(height: 1.4)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

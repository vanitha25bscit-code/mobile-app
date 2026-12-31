import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/learning_models.dart';
import '../providers/app_state.dart';
import '../services/audio_recording_service.dart';
import '../services/speech_service.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import '../widgets/audio_recorder_card.dart';
import '../widgets/gradient_card.dart';
import '../widgets/tts_control_bar.dart';

class SpeakingSessionScreen extends StatefulWidget {
  const SpeakingSessionScreen({
    super.key,
    required this.topic,
    required this.appState,
    this.speechService,
    this.ttsService,
  });

  final SpeakingTopic topic;
  final AppState appState;
  final SpeechService? speechService;
  final TtsService? ttsService;

  @override
  State<SpeakingSessionScreen> createState() => _SpeakingSessionScreenState();
}

class _SpeakingSessionScreenState extends State<SpeakingSessionScreen> {
  final Set<int> _practicedPhraseIndices = <int>{};
  final Set<int> _checkedPoints = <int>{};
  final TextEditingController _notesController = TextEditingController();
  late final SpeechService _speechService;
  late final TtsService _ttsService;
  late final AudioRecordingService _recordingService;
  late final bool _ownsSpeechService;
  late final bool _ownsTtsService;

  bool _showSample = false;
  bool _isTimerRunning = false;
  int _elapsedSeconds = 0;
  Timer? _timer;

  int _selectedTargetIndex = 0; // 0..keyPhrases.length-1, or -1 for sampleResponse
  bool _isListening = false;
  SpeechListenState _listenState = SpeechListenState.idle;
  double _soundLevel = 0;
  String _recognizedText = '';
  double _confidence = 0;
  String? _speechNotice;
  SpeechEvaluation? _evaluation;

  @override
  void initState() {
    super.initState();
    _ownsSpeechService = widget.speechService == null;
    _ownsTtsService = widget.ttsService == null;
    _speechService = widget.speechService ?? SpeechService();
    _ttsService = widget.ttsService ?? TtsService();
    _recordingService = AudioRecordingService();
  }

  @override
  void dispose() {
    _timer?.cancel();
    if (_ownsSpeechService) {
      _speechService.cancel();
    }
    if (_ownsTtsService) {
      _ttsService.stop();
    }
    _recordingService.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String get _activeTargetText {
    if (_selectedTargetIndex == -1) {
      return widget.topic.sampleResponse;
    }
    return widget.topic.keyPhrases[_selectedTargetIndex].phrase;
  }

  Gradient _headerGradient(String difficulty) {
    switch (difficulty) {
      case CallDifficulty.beginner:
        return AppTheme.emeraldGradient;
      case CallDifficulty.intermediate:
        return AppTheme.indigoGradient;
      case CallDifficulty.advanced:
        return AppTheme.violetGradient;
      default:
        return AppTheme.sunsetGradient;
    }
  }

  void _toggleTimer() {
    if (_isTimerRunning) {
      _timer?.cancel();
      setState(() => _isTimerRunning = false);
      return;
    }
    setState(() => _isTimerRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _elapsedSeconds += 1);
    });
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isTimerRunning = false;
      _elapsedSeconds = 0;
    });
  }

  String _formatDuration(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _toggleSpeechRecognition() async {
    if (_isListening) {
      final finalized = await _speechService.stopListening();
      if (!mounted) return;
      final effective = finalized.isNotEmpty ? finalized : _recognizedText;
      setState(() {
        _isListening = false;
        _listenState = SpeechListenState.idle;
        _soundLevel = 0;
        if (effective.isNotEmpty) {
          _recognizedText = effective;
          _evaluation = SpeechService.evaluateSpeech(
            expected: _activeTargetText,
            recognized: effective,
          );
          if (_selectedTargetIndex >= 0 &&
              _evaluation!.accuracyPercent >= 75) {
            _practicedPhraseIndices.add(_selectedTargetIndex);
          }
        }
      });
      return;
    }

    await _ttsService.stop();
    setState(() {
      _speechNotice = null;
      _recognizedText = '';
      _evaluation = null;
      _confidence = 0;
    });

    final started = await _speechService.startListening(
      autoFinalizeCompleteSentence: true,
      pauseTolerance: const Duration(seconds: 5),
      sentenceSilenceDelay: const Duration(milliseconds: 2000),
      onStateChanged: (state) {
        if (!mounted) return;
        setState(() {
          _listenState = state;
          _isListening = state != SpeechListenState.idle;
          if (state == SpeechListenState.idle) _soundLevel = 0;
        });
      },
      onResult: (words, isFinal, confidence) {
        if (!mounted) return;
        final eval = SpeechService.evaluateSpeech(
          expected: _activeTargetText,
          recognized: words,
        );
        setState(() {
          _recognizedText = words;
          if (confidence > 0) _confidence = confidence;
          _evaluation = eval;
          if (isFinal) {
            _isListening = false;
            _listenState = SpeechListenState.idle;
            _soundLevel = 0;
          }
          if (_selectedTargetIndex >= 0 && eval.accuracyPercent >= 75) {
            _practicedPhraseIndices.add(_selectedTargetIndex);
          }
        });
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
          _speechNotice = 'Speech recognition notice: $err';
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

  Future<void> _completeSession() async {
    _timer?.cancel();
    await _speechService.stopListening();
    if (_isTimerRunning && mounted) {
      setState(() => _isTimerRunning = false);
    }
    final earnedNew = await widget.appState.completeSpeakingTopic(widget.topic);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          earnedNew
              ? 'Speaking session completed! +${widget.topic.xpReward} XP earned.'
              : 'Speaking session reviewed! Great daily habit.',
        ),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final topic = widget.topic;
    final isDone = widget.appState.progress.completedSpeakingIds.contains(topic.id);

    return Scaffold(
      appBar: AppBar(
        title: Text('${topic.difficulty} Speaking'),
        actions: [
          ListenableBuilder(
            listenable: widget.appState,
            builder: (context, _) {
              final isSaved = widget.appState.progress.bookmarkedSpeakingIds
                  .contains(topic.id);
              return IconButton(
                tooltip: isSaved ? 'Remove bookmark' : 'Bookmark topic',
                onPressed: () =>
                    widget.appState.toggleBookmarkedSpeaking(topic.id),
                icon: Icon(
                  isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_outline_rounded,
                  color: isSaved ? scheme.secondary : null,
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          GradientCard(
            gradient: _headerGradient(topic.difficulty),
            borderRadius: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${topic.cefr}  ·  ${topic.situation}  ·  +${topic.xpReward} XP',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  topic.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  topic.warmUpQuestion,
                  style: const TextStyle(
                    color: Colors.white,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            '1. AI Speech-to-Text Coach',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.graphic_eq_rounded, color: scheme.primary, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Select a phrase below & speak into your mic',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      ...List<Widget>.generate(topic.keyPhrases.length, (i) {
                        return ChoiceChip(
                          label: Text('Phrase ${i + 1}'),
                          selected: _selectedTargetIndex == i,
                          onSelected: (_) => setState(() {
                            _selectedTargetIndex = i;
                            if (_recognizedText.isNotEmpty) {
                              _evaluation = SpeechService.evaluateSpeech(
                                expected: _activeTargetText,
                                recognized: _recognizedText,
                              );
                            }
                          }),
                        );
                      }),
                      ChoiceChip(
                        label: const Text('Full Sample'),
                        selected: _selectedTargetIndex == -1,
                        onSelected: (_) => setState(() {
                          _selectedTargetIndex = -1;
                          if (_recognizedText.isNotEmpty) {
                            _evaluation = SpeechService.evaluateSpeech(
                              expected: _activeTargetText,
                              recognized: _recognizedText,
                            );
                          }
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '"$_activeTargetText"',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TtsControlBar(
                    ttsService: _ttsService,
                    text: _activeTargetText,
                    playbackId: 'speak_${topic.id}_$_selectedTargetIndex',
                    label: 'Listen to target pronunciation',
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton.icon(
                      onPressed: _toggleSpeechRecognition,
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
                                : 'Speak Now (AI STT)'),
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
                  if (_recognizedText.isNotEmpty) ...[
                    const SizedBox(height: 12),
                  TtsControlBar(
                    ttsService: _ttsService,
                    text: _activeTargetText,
                    playbackId: 'speak_${topic.id}_$_selectedTargetIndex',
                    label: 'Listen to target pronunciation',
                  ),
                  const SizedBox(height: 12),
                    Text(
                      'RECOGNIZED SPEECH',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _recognizedText,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    if (_evaluation != null) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: (_evaluation!.accuracyPercent >= 75
                                      ? AppTheme.successGreen
                                      : AppTheme.warmAmber)
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Accuracy: ${_evaluation!.accuracyPercent}% (${_evaluation!.matchedCount}/${_evaluation!.expectedCount} words)',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 12.5,
                                color: _evaluation!.accuracyPercent >= 75
                                    ? AppTheme.successGreen
                                    : AppTheme.warmAmber,
                              ),
                            ),
                          ),
                          if (_confidence > 0) ...[
                            const SizedBox(width: 8),
                            Text(
                              'Conf ${( _confidence * 100 ).round()}%',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: _evaluation!.wordMatches.map((wm) {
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
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: color,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _evaluation!.feedback,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            '2. Key Phrases & Pronunciation',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 10),
          ...List<Widget>.generate(topic.keyPhrases.length, (i) {
            final item = topic.keyPhrases[i];
            final practiced = _practicedPhraseIndices.contains(i);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                color: practiced
                    ? AppTheme.successGreen.withValues(alpha: 0.08)
                    : null,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => setState(() {
                    _selectedTargetIndex = i;
                    if (practiced) {
                      _practicedPhraseIndices.remove(i);
                    } else {
                      _practicedPhraseIndices.add(i);
                    }
                  }),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.phrase,
                                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                            ),
                            Icon(
                              practiced
                                  ? Icons.check_circle_rounded
                                  : Icons.volume_up_rounded,
                              color: practiced
                                  ? AppTheme.successGreen
                                  : scheme.primary,
                              size: 21,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.phonetic,
                          style: TextStyle(
                            fontSize: 12,
                            color: scheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Tip: ${item.focusTip}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                height: 1.38,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 14),
          Text(
            '3. Timed Speaking Prompt',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    topic.guidedPrompt,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: (_isTimerRunning
                                  ? AppTheme.accentCoral
                                  : scheme.primary)
                              .withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          _formatDuration(_elapsedSeconds),
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: _isTimerRunning
                                ? AppTheme.accentCoral
                                : scheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _toggleTimer,
                          icon: Icon(
                            _isTimerRunning
                                ? Icons.pause_rounded
                                : Icons.timer_outlined,
                          ),
                          label: Text(_isTimerRunning ? 'Pause' : 'Start Timer'),
                        ),
                      ),
                      if (_elapsedSeconds > 0) ...[
                        const SizedBox(width: 8),
                        IconButton(
                          tooltip: 'Reset timer',
                          onPressed: _resetTimer,
                          icon: const Icon(Icons.refresh_rounded),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  TtsControlBar(
                    ttsService: _ttsService,
                    text: _activeTargetText,
                    playbackId: 'speak_${topic.id}_$_selectedTargetIndex',
                    label: 'Listen to target pronunciation',
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _notesController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Optional speaking outline / notes',
                      hintText: 'Jot down keywords you want to say...',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton.icon(
                    onPressed: () => setState(() => _showSample = !_showSample),
                    icon: Icon(
                      _showSample
                          ? Icons.visibility_off_outlined
                          : Icons.auto_awesome_outlined,
                      size: 18,
                    ),
                    label: Text(
                      _showSample ? 'Hide sample answer' : 'View sample answer',
                    ),
                  ),
                  if (_showSample)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        '"${topic.sampleResponse}"',
                        style: const TextStyle(
                          fontStyle: FontStyle.italic,
                          height: 1.45,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          AudioRecorderCard(
            recordingService: _recordingService,
            title: 'Record Your Voice',
            subtitle: 'Record your speaking take, play it back to review fluency, or delete and retry.',
          ),
          const SizedBox(height: 18),
          Text(
            '4. Self-Check',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: List<Widget>.generate(topic.selfCheckPoints.length, (i) {
                  final checked = _checkedPoints.contains(i);
                  return CheckboxListTile(
                    value: checked,
                    onChanged: (_) => setState(() {
                      if (checked) {
                        _checkedPoints.remove(i);
                      } else {
                        _checkedPoints.add(i);
                      }
                    }),
                    title: Text(
                      topic.selfCheckPoints[i],
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: _completeSession,
              icon: Icon(
                isDone ? Icons.check_circle_rounded : Icons.task_alt_rounded,
              ),
              label: Text(
                isDone
                    ? 'Completed — Practice Again'
                    : 'Complete Speaking (+${topic.xpReward} XP)',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

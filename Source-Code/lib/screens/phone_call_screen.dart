import 'package:material_ui/material_ui.dart';

import '../models/learning_models.dart';
import '../providers/app_state.dart';
import '../services/speech_service.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_card.dart';
import '../widgets/tts_control_bar.dart';

class PhoneCallScreen extends StatefulWidget {
  const PhoneCallScreen({
    super.key,
    required this.scenario,
    required this.appState,
    this.speechService,
    this.ttsService,
  });

  final PhoneScenario scenario;
  final AppState appState;
  final SpeechService? speechService;
  final TtsService? ttsService;

  @override
  State<PhoneCallScreen> createState() => _PhoneCallScreenState();
}

class _PhoneCallScreenState extends State<PhoneCallScreen> {
  int _turnIndex = 0;
  int? _pickedOption;
  bool _answered = false;
  bool _finished = false;
  bool _showPhrases = false;
  int _bestCount = 0;
  final List<_TranscriptTurn> _transcript = <_TranscriptTurn>[];

  late final SpeechService _speechService;
  late final TtsService _ttsService;
  late final bool _ownsSpeechService;
  late final bool _ownsTtsService;
  bool _isListening = false;
  SpeechListenState _listenState = SpeechListenState.idle;
  String _spokenTranscript = '';
  int? _matchedSimilarity;
  String? _speechNotice;

  @override
  void initState() {
    super.initState();
    _ownsSpeechService = widget.speechService == null;
    _ownsTtsService = widget.ttsService == null;
    _speechService = widget.speechService ?? SpeechService();
    _ttsService = widget.ttsService ?? TtsService();
  }

  @override
  void dispose() {
    if (_ownsSpeechService) {
      _speechService.cancel();
    }
    if (_ownsTtsService) {
      _ttsService.stop();
    }
    super.dispose();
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
        return AppTheme.heroGradient;
    }
  }

  void _pickResponse(int optionIndex) {
    if (_answered) return;
    final exchange = widget.scenario.exchanges[_turnIndex];
    final isBest = optionIndex == exchange.bestOptionIndex;
    setState(() {
      _pickedOption = optionIndex;
      _answered = true;
      if (isBest) _bestCount += 1;
      _transcript.add(
        _TranscriptTurn(
          callerLine: exchange.callerLine,
          userReply: exchange.options[optionIndex],
          wasBest: isBest,
        ),
      );
    });
  }

  Future<void> _toggleSpeakReply() async {
    if (_answered) return;
    final exchange = widget.scenario.exchanges[_turnIndex];
    if (_isListening) {
      final finalized = await _speechService.stopListening();
      if (!mounted) return;
      final effective = finalized.isNotEmpty ? finalized : _spokenTranscript.trim();
      setState(() {
        _isListening = false;
        _listenState = SpeechListenState.idle;
      });
      if (effective.isNotEmpty) {
        final match = SpeechService.matchBestOption(
          recognized: effective,
          options: exchange.options,
        );
        setState(() {
          _spokenTranscript = effective;
          _matchedSimilarity = match.similarityPercent;
        });
        if (match.similarityPercent >= 45) {
          _pickResponse(match.optionIndex);
        }
      }
      return;
    }

    await _ttsService.stop();
    setState(() {
      _speechNotice = null;
      _spokenTranscript = '';
      _matchedSimilarity = null;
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
        });
      },
      onResult: (words, isFinal, _) {
        if (!mounted || _answered) return;
        final match = SpeechService.matchBestOption(
          recognized: words,
          options: exchange.options,
        );
        setState(() {
          _spokenTranscript = words;
          _matchedSimilarity = match.similarityPercent;
          if (isFinal) {
            _isListening = false;
            _listenState = SpeechListenState.idle;
          }
        });
        if (isFinal && words.trim().isNotEmpty && match.similarityPercent >= 45) {
          _pickResponse(match.optionIndex);
        }
      },
      onError: (err) {
        if (!mounted) return;
        setState(() {
          _isListening = false;
          _listenState = SpeechListenState.idle;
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

  Future<void> _advanceCall() async {
    await _speechService.stopListening();
    if (_turnIndex + 1 >= widget.scenario.exchanges.length) {
      await widget.appState.completePhoneCall(widget.scenario);
      if (!mounted) return;
      setState(() {
        _finished = true;
        _isListening = false;
      });
      return;
    }
    setState(() {
      _turnIndex += 1;
      _pickedOption = null;
      _answered = false;
      _isListening = false;
      _spokenTranscript = '';
      _matchedSimilarity = null;
      _speechNotice = null;
    });
  }

  void _restartCall() {
    setState(() {
      _turnIndex = 0;
      _pickedOption = null;
      _answered = false;
      _finished = false;
      _bestCount = 0;
      _isListening = false;
      _spokenTranscript = '';
      _matchedSimilarity = null;
      _speechNotice = null;
      _transcript.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final scenario = widget.scenario;

    if (_finished) {
      final totalTurns = scenario.exchanges.length;
      final pct = totalTurns == 0 ? 0 : ((_bestCount / totalTurns) * 100).round();

      return Scaffold(
        appBar: AppBar(title: const Text('Call Completed')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: AppTheme.successGreen.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.phone_callback_rounded,
                        color: AppTheme.successGreen,
                        size: 36,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      pct >= 80 ? 'Confident Call!' : 'Good Practice!',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$_bestCount / $totalTurns natural responses ($pct%)',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Chip(
                      avatar: const Icon(Icons.bolt_rounded,
                          color: AppTheme.warmAmber, size: 18),
                      label: Text(
                        '+${scenario.xpReward} XP scenario reward',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _restartCall,
                            child: const Text('Retry Call'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('All Calls'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final exchange = scenario.exchanges[_turnIndex];
    final isBest = _answered && _pickedOption == exchange.bestOptionIndex;

    return Scaffold(
      appBar: AppBar(
        title: Text('${scenario.difficulty} Call'),
        actions: [
          ListenableBuilder(
            listenable: widget.appState,
            builder: (context, _) {
              final isSaved = widget.appState.progress.bookmarkedCallIds
                  .contains(scenario.id);
              return IconButton(
                tooltip: isSaved ? 'Remove bookmark' : 'Bookmark call',
                onPressed: () =>
                    widget.appState.toggleBookmarkedCall(scenario.id),
                icon: Icon(
                  isSaved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_outline_rounded,
                  color: isSaved ? scheme.secondary : null,
                ),
              );
            },
          ),
          TextButton.icon(
            onPressed: () => setState(() => _showPhrases = !_showPhrases),
            icon: const Icon(Icons.lightbulb_outline_rounded, size: 18),
            label: Text(_showPhrases ? 'Hide tips' : 'Phrases'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          GradientCard(
            gradient: _headerGradient(scenario.difficulty),
            padding: const EdgeInsets.all(18),
            borderRadius: 24,
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.white.withValues(alpha: 0.22),
                  child: Text(
                    scenario.callerName[0].toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ACTIVE CALL · ${scenario.cefr}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.9,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        scenario.callerName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        scenario.callerRole,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Turn ${_turnIndex + 1}/${scenario.exchanges.length}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_showPhrases) ...[
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Useful Phone Phrases',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: scenario.usefulPhrases
                          .map((p) => Chip(
                                label: Text(p, style: const TextStyle(fontSize: 12)),
                                visualDensity: VisualDensity.compact,
                              ))
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (_transcript.isNotEmpty) ...[
            const SizedBox(height: 14),
            ...(_answered ? _transcript.take(_transcript.length - 1) : _transcript)
                .map((turn) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          turn.callerLine,
                          style: const TextStyle(fontSize: 13.5),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          turn.userReply,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exchange.callerContext.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.9,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '"${exchange.callerLine}"',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                        ),
                  ),
                  const SizedBox(height: 12),
                  TtsControlBar(
                    ttsService: _ttsService,
                    text: exchange.callerLine,
                    playbackId: 'call_${scenario.id}_$_turnIndex',
                    label: 'Play caller audio',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Speak or tap your reply:',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
              ),
              if (!_answered)
                FilledButton.tonalIcon(
                  onPressed: _toggleSpeakReply,
                  icon: Icon(
                    _isListening ? Icons.stop_rounded : Icons.mic_rounded,
                    size: 18,
                  ),
                  label: Text(
                    _listenState == SpeechListenState.paused
                        ? 'Pause...'
                        : (_isListening ? 'Stop' : 'Speak Reply'),
                  ),
                ),
            ],
          ),
          if (_spokenTranscript.isNotEmpty) ...[
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'You said: "$_spokenTranscript"',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    if (_matchedSimilarity != null)
                      Text(
                        'Best reply match: $_matchedSimilarity%',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: _matchedSimilarity! >= 45
                              ? AppTheme.successGreen
                              : AppTheme.warmAmber,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
          if (_speechNotice != null) ...[
            const SizedBox(height: 6),
            Text(
              _speechNotice!,
              style: TextStyle(
                fontSize: 12,
                color: scheme.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 10),
          ...List<Widget>.generate(exchange.options.length, (i) {
            final isPicked = _pickedOption == i;
            final isRight = i == exchange.bestOptionIndex;
            Color borderColor = scheme.outlineVariant.withValues(alpha: 0.7);
            Color? bgColor;

            if (_answered && isRight) {
              borderColor = AppTheme.successGreen;
              bgColor = AppTheme.successGreen.withValues(alpha: 0.13);
            } else if (_answered && isPicked && !isRight) {
              borderColor = scheme.error;
              bgColor = scheme.error.withValues(alpha: 0.11);
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                color: bgColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(
                    color: borderColor,
                    width: _answered && (isRight || isPicked) ? 1.8 : 1.0,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: _answered ? null : () => _pickResponse(i),
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Row(
                      children: [
                        Icon(
                          _answered && isRight
                              ? Icons.check_circle_rounded
                              : (_answered && isPicked
                                  ? Icons.cancel_rounded
                                  : Icons.mic_none_rounded),
                          color: _answered && isRight
                              ? AppTheme.successGreen
                              : (_answered && isPicked
                                  ? scheme.error
                                  : scheme.primary),
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            exchange.options[i],
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
          if (_answered) ...[
            const SizedBox(height: 6),
            Card(
              color: (isBest ? AppTheme.successGreen : scheme.error)
                  .withValues(alpha: 0.10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: (isBest ? AppTheme.successGreen : scheme.error)
                      .withValues(alpha: 0.4),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isBest ? 'Natural phone reply!' : 'Try a more polite, clear tone',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: isBest ? AppTheme.successGreen : scheme.error,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      exchange.feedback,
                      style: const TextStyle(height: 1.4),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 50,
              child: FilledButton(
                onPressed: _advanceCall,
                child: Text(
                  _turnIndex + 1 >= scenario.exchanges.length
                      ? 'Finish Call'
                      : 'Next Exchange',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TranscriptTurn {
  const _TranscriptTurn({
    required this.callerLine,
    required this.userReply,
    required this.wasBest,
  });

  final String callerLine;
  final String userReply;
  final bool wasBest;
}

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/learning_models.dart';
import '../providers/app_state.dart';
import '../services/ai_voice_coach.dart';
import '../services/speech_service.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_card.dart';
import '../widgets/tts_control_bar.dart';

class AiPhoneRoleplayScreen extends StatefulWidget {
  const AiPhoneRoleplayScreen({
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
  State<AiPhoneRoleplayScreen> createState() => _AiPhoneRoleplayScreenState();
}

class _AiPhoneRoleplayScreenState extends State<AiPhoneRoleplayScreen> {
  late final SpeechService _speechService;
  late final TtsService _ttsService;
  late final bool _ownsSpeech;
  late final bool _ownsTts;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _textController = TextEditingController();
  final List<_RoleplayTurn> _turns = <_RoleplayTurn>[];

  Timer? _callTimer;
  int _callSeconds = 0;
  int _userTurnCount = 0;
  bool _autoSpeak = true;
  bool _isListening = false;
  SpeechListenState _listenState = SpeechListenState.idle;
  double _soundLevel = 0;
  String _liveTranscript = '';
  String? _activeHint;
  String? _notice;
  bool _callEnded = false;

  @override
  void initState() {
    super.initState();
    _ownsSpeech = widget.speechService == null;
    _ownsTts = widget.ttsService == null;
    _speechService = widget.speechService ?? SpeechService();
    _ttsService = widget.ttsService ?? TtsService();

    final opener = AiPhoneResponder.openingLine(
      scenarioId: widget.scenario.id,
      callerName: widget.scenario.callerName,
      callerRole: widget.scenario.callerRole,
    );
    _turns.add(_RoleplayTurn(fromCaller: true, text: opener));
    _activeHint = widget.scenario.usefulPhrases.isNotEmpty
        ? widget.scenario.usefulPhrases.first
        : null;

    _callTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _callEnded) return;
      setState(() => _callSeconds += 1);
    });

    _initTtsAndSpeak(opener);
  }

  Future<void> _initTtsAndSpeak(String opener) async {
    await _ttsService.initialize();
    if (_autoSpeak && mounted) {
      await _ttsService.play(opener, id: 'roleplay_opener');
    }
  }

  @override
  void dispose() {
    _callTimer?.cancel();
    if (_ownsSpeech) _speechService.cancel();
    if (_ownsTts) _ttsService.stop();
    _scrollController.dispose();
    _textController.dispose();
    super.dispose();
  }

  String _formatCallDuration(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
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

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _toggleMic() async {
    if (_callEnded) return;
    if (_isListening) {
      final finalized = await _speechService.stopListening();
      if (!mounted) return;
      final spoken = finalized.isNotEmpty ? finalized : _liveTranscript.trim();
      setState(() {
        _isListening = false;
        _listenState = SpeechListenState.idle;
        _soundLevel = 0;
        _liveTranscript = '';
      });
      if (spoken.isNotEmpty) {
        await _handleUserReply(spoken);
      }
      return;
    }

    await _ttsService.stop();
    setState(() {
      _notice = null;
      _liveTranscript = '';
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
        setState(() => _liveTranscript = words);
        if (isFinal) {
          final spoken = words.trim();
          setState(() {
            _isListening = false;
            _listenState = SpeechListenState.idle;
            _soundLevel = 0;
            _liveTranscript = '';
          });
          if (spoken.isNotEmpty) {
            _handleUserReply(spoken);
          }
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
          _notice = 'Microphone notice: $err (you can also type below).';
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
        _notice = _speechService.lastError ??
            'Microphone unavailable — type your spoken reply below.';
      });
    }
  }

  Future<void> _handleUserReply(String text) async {
    final clean = text.trim();
    if (clean.isEmpty || _callEnded) return;

    final reply = AiPhoneResponder.generateCallerReply(
      scenarioId: widget.scenario.id,
      category: widget.scenario.category,
      callerName: widget.scenario.callerName,
      userText: clean,
      turnIndex: _userTurnCount,
    );

    setState(() {
      _userTurnCount += 1;
      _turns.add(_RoleplayTurn(fromCaller: false, text: clean));
      _turns.add(
        _RoleplayTurn(
          fromCaller: true,
          text: reply.callerReply,
          toneTip: reply.toneTip,
        ),
      );
      if (reply.suggestedHint != null) {
        _activeHint = reply.suggestedHint;
      }
    });
    _scrollToBottom();

    if (_autoSpeak) {
      await _ttsService.play(
        reply.callerReply,
        id: 'roleplay_turn_${_turns.length}',
      );
    }

    if (reply.callResolved) {
      await _finishCall(autoClosed: true);
    }
  }

  Future<void> _submitTyped() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    _textController.clear();
    await _handleUserReply(text);
  }

  Future<void> _finishCall({bool autoClosed = false}) async {
    _callTimer?.cancel();
    await _speechService.stopListening();
    if (!autoClosed) {
      await _ttsService.stop();
    }
    if (_userTurnCount > 0) {
      await widget.appState.completePhoneCall(widget.scenario);
    }
    if (!mounted) return;
    setState(() {
      _callEnded = true;
      _isListening = false;
      _listenState = SpeechListenState.idle;
    });
  }

  String get _latestCallerLine {
    for (var i = _turns.length - 1; i >= 0; i--) {
      if (_turns[i].fromCaller) return _turns[i].text;
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final scenario = widget.scenario;

    if (_callEnded) {
      return Scaffold(
        appBar: AppBar(title: const Text('Role-Play Summary')),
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
                        Icons.call_end_rounded,
                        color: AppTheme.successGreen,
                        size: 36,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Call Completed!',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${scenario.callerName} · $_userTurnCount spoken turns · ${_formatCallDuration(_callSeconds)}',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Chip(
                      avatar: const Icon(Icons.bolt_rounded,
                          color: AppTheme.warmAmber, size: 18),
                      label: Text(
                        _userTurnCount > 0
                            ? '+${scenario.xpReward} XP scenario credit'
                            : 'Speak at least 1 turn for XP',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Back to Scenarios'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('${scenario.category} AI Call'),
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
          IconButton(
            tooltip: _autoSpeak ? 'Mute caller voice' : 'Unmute caller voice',
            onPressed: () async {
              setState(() => _autoSpeak = !_autoSpeak);
              if (!_autoSpeak) await _ttsService.stop();
            },
            icon: Icon(
              _autoSpeak ? Icons.volume_up_rounded : Icons.volume_off_rounded,
            ),
          ),
          TextButton.icon(
            onPressed: () => _finishCall(),
            icon: Icon(Icons.call_end_rounded, color: scheme.error, size: 18),
            label: Text('End', style: TextStyle(color: scheme.error)),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: GradientCard(
              gradient: _headerGradient(scenario.difficulty),
              borderRadius: 22,
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 23,
                    backgroundColor: Colors.white.withValues(alpha: 0.22),
                    child: Text(
                      scenario.callerName[0].toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'LIVE AI ROLE-PLAY · ${_formatCallDuration(_callSeconds)}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                        Text(
                          '${scenario.callerName} (${scenario.callerRole})',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${scenario.difficulty} · ${scenario.cefr}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TtsControlBar(
              ttsService: _ttsService,
              text: _latestCallerLine,
              playbackId: 'roleplay_latest_${_turns.length}',
              label: 'Caller voice playback',
            ),
          ),
          Expanded(
            child: ListView.separated(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              itemCount: _turns.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final turn = _turns[index];
                if (!turn.fromCaller) {
                  return Align(
                    alignment: Alignment.centerRight,
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 300),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppTheme.indigoGradient,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        turn.text,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          height: 1.38,
                        ),
                      ),
                    ),
                  );
                }

                return Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 320),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardTheme.color,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: scheme.outlineVariant.withValues(alpha: 0.55),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          turn.text,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            height: 1.4,
                          ),
                        ),
                        if (turn.toneTip != null) ...[
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.successGreen.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              turn.toneTip!,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.successGreen,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (_activeHint != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Hint: $_activeHint',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
            ),
          if (_liveTranscript.isNotEmpty || _isListening)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
              child: Card(
                color: AppTheme.accentCoral.withValues(alpha: 0.08),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _listenState == SpeechListenState.paused
                            ? '${_liveTranscript.isEmpty ? "Listening" : _liveTranscript} (pause detected...)'
                            : (_liveTranscript.isEmpty
                                ? 'Listening... speak naturally into the phone'
                                : _liveTranscript),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: _soundLevel > 0 ? _soundLevel : null,
                          minHeight: 5,
                          color: AppTheme.accentCoral,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (_notice != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
              child: Text(
                _notice!,
                style: TextStyle(
                  fontSize: 12,
                  color: scheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _textController,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _submitTyped(),
                      decoration: InputDecoration(
                        hintText: 'Speak with mic or type reply...',
                        suffixIcon: IconButton(
                          tooltip: 'Send reply',
                          onPressed: _submitTyped,
                          icon: const Icon(Icons.send_rounded),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 56,
                    height: 56,
                    child: FilledButton(
                      onPressed: _toggleMic,
                      style: FilledButton.styleFrom(
                        padding: EdgeInsets.zero,
                        shape: const CircleBorder(),
                        backgroundColor:
                            _isListening ? AppTheme.accentCoral : scheme.primary,
                      ),
                      child: Icon(
                        _isListening ? Icons.stop_rounded : Icons.mic_rounded,
                        size: 26,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoleplayTurn {
  const _RoleplayTurn({
    required this.fromCaller,
    required this.text,
    this.toneTip,
  });

  final bool fromCaller;
  final String text;
  final String? toneTip;
}

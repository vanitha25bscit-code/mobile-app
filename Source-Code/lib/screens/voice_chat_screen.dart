import 'package:material_ui/material_ui.dart';

import '../providers/app_state.dart';
import '../services/ai_voice_coach.dart';
import '../services/speech_service.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_card.dart';
import '../widgets/tts_control_bar.dart';

class VoiceChatScreen extends StatefulWidget {
  const VoiceChatScreen({
    super.key,
    required this.appState,
    this.speechService,
    this.ttsService,
  });

  final AppState appState;
  final SpeechService? speechService;
  final TtsService? ttsService;

  @override
  State<VoiceChatScreen> createState() => _VoiceChatScreenState();
}

class _VoiceChatScreenState extends State<VoiceChatScreen> {
  late final SpeechService _speechService;
  late final TtsService _ttsService;
  late final bool _ownsSpeech;
  late final bool _ownsTts;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _textController = TextEditingController();

  VoicePersona _persona = VoicePersona.all.first;
  final List<_VoiceMessage> _messages = <_VoiceMessage>[];

  bool _autoSpeak = true;
  bool _isListening = false;
  SpeechListenState _listenState = SpeechListenState.idle;
  bool _isAiSpeaking = false;
  double _speechRate = 0.5;
  double _soundLevel = 0;
  String _liveTranscript = '';
  String? _notice;
  int _userTurnCount = 0;

  @override
  void initState() {
    super.initState();
    _ownsSpeech = widget.speechService == null;
    _ownsTts = widget.ttsService == null;
    _speechService = widget.speechService ?? SpeechService();
    _ttsService = widget.ttsService ?? TtsService();

    _messages.add(
      _VoiceMessage(
        fromUser: false,
        text: _persona.opener,
      ),
    );
    _initTtsAndGreet();
  }

  Future<void> _initTtsAndGreet() async {
    await _ttsService.initialize(
      onStart: () {
        if (mounted) setState(() => _isAiSpeaking = true);
      },
      onComplete: () {
        if (mounted) setState(() => _isAiSpeaking = false);
      },
      onError: (_) {
        if (mounted) setState(() => _isAiSpeaking = false);
      },
    );
    if (_autoSpeak && mounted) {
      await _ttsService.speak(_persona.opener);
    }
  }

  @override
  void dispose() {
    if (_ownsSpeech) _speechService.cancel();
    if (_ownsTts) _ttsService.stop();
    _scrollController.dispose();
    _textController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _switchPersona(VoicePersona next) async {
    if (_persona.id == next.id) return;
    await _speechService.stopListening();
    await _ttsService.stop();
    setState(() {
      _persona = next;
      _isListening = false;
      _isAiSpeaking = false;
      _liveTranscript = '';
      _notice = null;
      _messages.clear();
      _messages.add(_VoiceMessage(fromUser: false, text: next.opener));
      _userTurnCount = 0;
    });
    if (_autoSpeak) {
      await _ttsService.speak(next.opener);
    }
  }

  Future<void> _toggleMic() async {
    if (_isListening) {
      final finalized = await _speechService.stopListening();
      if (!mounted) return;
      final buffered = finalized.isNotEmpty ? finalized : _liveTranscript.trim();
      setState(() {
        _isListening = false;
        _listenState = SpeechListenState.idle;
        _soundLevel = 0;
        _liveTranscript = '';
      });
      if (buffered.isNotEmpty) {
        await _handleUserUtterance(buffered);
      }
      return;
    }

    await _ttsService.stop();
    setState(() {
      _notice = null;
      _liveTranscript = '';
      _isAiSpeaking = false;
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
            _handleUserUtterance(spoken);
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
            'Microphone is unavailable here — type a message below to chat with voice.';
      });
    }
  }

  Future<void> _handleUserUtterance(String spokenText) async {
    final clean = spokenText.trim();
    if (clean.isEmpty) return;

    final reply = AiVoiceCoach.generateReply(
      userText: clean,
      persona: _persona,
      turnCount: _userTurnCount,
    );

    setState(() {
      _userTurnCount += 1;
      _messages.add(_VoiceMessage(fromUser: true, text: clean));
      _messages.add(
        _VoiceMessage(
          fromUser: false,
          text: reply.spokenReply,
          grammarTip: reply.grammarTip,
          vocabularyBoost: reply.vocabularyBoost,
        ),
      );
    });
    _scrollToBottom();

    if (_autoSpeak) {
      await _ttsService.speak(reply.spokenReply);
    }
  }

  Future<void> _submitTypedText() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    _textController.clear();
    await _handleUserUtterance(text);
  }

  Future<void> _finishSession() async {
    await _speechService.stopListening();
    await _ttsService.stop();
    if (_userTurnCount > 0) {
      await widget.appState.recordVoiceSession(userTurns: _userTurnCount);
      if (!mounted) return;
      final xp = (_userTurnCount * 10).clamp(15, 50);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Voice session saved! +$xp XP earned.'),
        ),
      );
    }
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  String get _latestAiText {
    for (var i = _messages.length - 1; i >= 0; i--) {
      if (!_messages[i].fromUser) return _messages[i].text;
    }
    return _persona.opener;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Voice Conversation'),
        actions: [
          IconButton(
            tooltip: _autoSpeak ? 'Mute AI voice' : 'Enable AI voice',
            onPressed: () async {
              setState(() => _autoSpeak = !_autoSpeak);
              if (!_autoSpeak) {
                await _ttsService.stop();
              }
            },
            icon: Icon(
              _autoSpeak ? Icons.volume_up_rounded : Icons.volume_off_rounded,
            ),
          ),
          TextButton(
            onPressed: _finishSession,
            child: const Text('Done'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: GradientCard(
              gradient: AppTheme.heroGradient,
              borderRadius: 22,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.white.withValues(alpha: 0.22),
                        child: Icon(
                          _isAiSpeaking
                              ? Icons.graphic_eq_rounded
                              : Icons.record_voice_over_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_persona.name} · ${_persona.role}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 14.5,
                              ),
                            ),
                            Text(
                              _listenState == SpeechListenState.paused
                                  ? 'Pause detected — keep speaking or tap Stop...'
                                  : (_isListening
                                      ? 'Listening to your English...'
                                      : (_isAiSpeaking
                                          ? '${_persona.name} is speaking...'
                                          : 'Tap the mic and speak naturally')),
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuButton<double>(
                        tooltip: 'AI speech speed',
                        initialValue: _speechRate,
                        onSelected: (rate) async {
                          setState(() => _speechRate = rate);
                          await _ttsService.setRate(rate);
                        },
                        itemBuilder: (_) => const <PopupMenuEntry<double>>[
                          PopupMenuItem<double>(value: 0.4, child: Text('0.8x Slow')),
                          PopupMenuItem<double>(value: 0.5, child: Text('1.0x Normal')),
                          PopupMenuItem<double>(value: 0.6, child: Text('1.2x Natural')),
                        ],
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _speechRate <= 0.42
                                ? '0.8x'
                                : (_speechRate >= 0.58 ? '1.2x' : '1.0x'),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 11.5,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 32,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: VoicePersona.all.length,
                      separatorBuilder: (context, index) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final p = VoicePersona.all[index];
                        final selected = p.id == _persona.id;
                        return InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => _switchPersona(p),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? Colors.white
                                  : Colors.white.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              p.name,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: selected ? scheme.primary : Colors.white,
                              ),
                            ),
                          ),
                        );
                      },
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
              text: _latestAiText,
              playbackId: 'voice_latest_${_messages.length}',
              label: 'AI Voice Playback',
            ),
          ),
          Expanded(
            child: ListView.separated(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
              itemCount: _messages.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final msg = _messages[index];
                if (msg.fromUser) {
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
                        msg.text,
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
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                msg.text,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  height: 1.4,
                                ),
                              ),
                            ),
                            ListenableBuilder(
                              listenable: _ttsService,
                              builder: (context, _) {
                                final msgId = 'voice_msg_$index';
                                final isMine = _ttsService.activeId == msgId;
                                final isPlaying = isMine && _ttsService.isPlaying;
                                final isPaused = isMine && _ttsService.isPaused;
                                return Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: isPlaying
                                          ? 'Pause'
                                          : (isPaused ? 'Resume' : 'Play'),
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () => _ttsService.togglePlayPause(
                                        msg.text,
                                        id: msgId,
                                      ),
                                      icon: Icon(
                                        isPlaying
                                            ? Icons.pause_circle_filled_rounded
                                            : Icons.play_circle_filled_rounded,
                                        size: 22,
                                        color: scheme.primary,
                                      ),
                                    ),
                                    if (isPlaying || isPaused)
                                      IconButton(
                                        tooltip: 'Stop',
                                        visualDensity: VisualDensity.compact,
                                        onPressed: () => _ttsService.stop(),
                                        icon: Icon(
                                          Icons.stop_circle_outlined,
                                          size: 21,
                                          color: scheme.error,
                                        ),
                                      ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                        if (msg.grammarTip != null) ...[
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.warmAmber.withValues(alpha: 0.13),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              msg.grammarTip!,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.warmAmber,
                              ),
                            ),
                          ),
                        ],
                        if (msg.vocabularyBoost != null) ...[
                          const SizedBox(height: 6),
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
                              msg.vocabularyBoost!,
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
          if (_liveTranscript.isNotEmpty || _isListening)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Card(
                color: AppTheme.accentCoral.withValues(alpha: 0.08),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _liveTranscript.isEmpty
                            ? 'Listening... speak a complete sentence in English'
                            : (_listenState == SpeechListenState.paused
                                ? '$_liveTranscript  (waiting for pause or completion...)'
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
                      onSubmitted: (_) => _submitTypedText(),
                      decoration: InputDecoration(
                        hintText: 'Speak with mic or type in English...',
                        suffixIcon: IconButton(
                          tooltip: 'Send message',
                          onPressed: _submitTypedText,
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

class _VoiceMessage {
  const _VoiceMessage({
    required this.fromUser,
    required this.text,
    this.grammarTip,
    this.vocabularyBoost,
  });

  final bool fromUser;
  final String text;
  final String? grammarTip;
  final String? vocabularyBoost;
}

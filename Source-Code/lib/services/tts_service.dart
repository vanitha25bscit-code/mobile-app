import 'package:flutter_tts/flutter_tts.dart';

/// Text-to-Speech service for speaking AI responses aloud in natural English.
class TtsService {
  TtsService({FlutterTts? engine}) : _engine = engine ?? FlutterTts();

  final FlutterTts _engine;
  bool _initialized = false;
  bool _isSpeaking = false;
  double _speechRate = 0.5;

  bool get isSpeaking => _isSpeaking;
  double get speechRate => _speechRate;

  Future<void> initialize({
    void Function()? onStart,
    void Function()? onComplete,
    void Function(String error)? onError,
  }) async {
    if (_initialized) return;
    try {
      await _engine.setLanguage('en-US');
      await _engine.setSpeechRate(_speechRate);
      await _engine.setPitch(1.0);
      await _engine.setVolume(1.0);

      _engine.setStartHandler(() {
        _isSpeaking = true;
        onStart?.call();
      });
      _engine.setCompletionHandler(() {
        _isSpeaking = false;
        onComplete?.call();
      });
      _engine.setCancelHandler(() {
        _isSpeaking = false;
        onComplete?.call();
      });
      _engine.setErrorHandler((msg) {
        _isSpeaking = false;
        onError?.call(msg.toString());
      });
      _initialized = true;
    } catch (_) {
      _initialized = true;
    }
  }

  Future<void> setRate(double rate) async {
    _speechRate = rate.clamp(0.3, 0.75);
    try {
      await _engine.setSpeechRate(_speechRate);
    } catch (_) {
      // Ignore on unsupported/test platforms.
    }
  }

  Future<void> speak(String text) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    try {
      await stop();
      _isSpeaking = true;
      await _engine.speak(clean);
    } catch (_) {
      _isSpeaking = false;
    }
  }

  Future<void> stop() async {
    try {
      _isSpeaking = false;
      await _engine.stop();
    } catch (_) {
      _isSpeaking = false;
    }
  }
}

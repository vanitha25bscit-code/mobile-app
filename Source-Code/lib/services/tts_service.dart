import 'package:flutter_tts/flutter_tts.dart';
import 'package:material_ui/material_ui.dart';

enum TtsPlaybackState { idle, playing, paused }

/// Clear, natural AI Text-to-Speech controller with Play, Pause, Resume, and Stop.
class TtsService extends ChangeNotifier {
  TtsService({FlutterTts? engine}) : _engine = engine ?? FlutterTts();

  final FlutterTts _engine;
  bool _initialized = false;
  TtsPlaybackState _state = TtsPlaybackState.idle;
  double _speechRate = 0.5;
  String? _activeId;
  String _activeText = '';
  String? _lastError;

  TtsPlaybackState get state => _state;
  bool get isPlaying => _state == TtsPlaybackState.playing;
  bool get isPaused => _state == TtsPlaybackState.paused;
  bool get isSpeaking => _state == TtsPlaybackState.playing;
  bool get isActive => _state != TtsPlaybackState.idle;
  double get speechRate => _speechRate;
  String? get activeId => _activeId;
  String get activeText => _activeText;
  String? get lastError => _lastError;

  String get speedLabel {
    if (_speechRate <= 0.42) return '0.8x';
    if (_speechRate >= 0.58) return '1.2x';
    return '1.0x';
  }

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
      await _selectNaturalVoice();

      _engine.setStartHandler(() {
        _state = TtsPlaybackState.playing;
        notifyListeners();
        onStart?.call();
      });
      _engine.setCompletionHandler(() {
        _state = TtsPlaybackState.idle;
        _activeId = null;
        notifyListeners();
        onComplete?.call();
      });
      _engine.setCancelHandler(() {
        _state = TtsPlaybackState.idle;
        _activeId = null;
        notifyListeners();
        onComplete?.call();
      });
      _engine.setPauseHandler(() {
        _state = TtsPlaybackState.paused;
        notifyListeners();
      });
      _engine.setContinueHandler(() {
        _state = TtsPlaybackState.playing;
        notifyListeners();
      });
      _engine.setErrorHandler((msg) {
        _state = TtsPlaybackState.idle;
        _activeId = null;
        _lastError = msg.toString();
        notifyListeners();
        onError?.call(_lastError!);
      });
      _initialized = true;
    } catch (_) {
      _initialized = true;
    }
  }

  Future<void> _selectNaturalVoice() async {
    try {
      final voices = await _engine.getVoices;
      if (voices is List) {
        for (final entry in voices) {
          if (entry is Map) {
            final locale = (entry['locale'] ?? '').toString().toLowerCase();
            final name = (entry['name'] ?? '').toString().toLowerCase();
            if (locale.startsWith('en-us') &&
                (name.contains('natural') ||
                    name.contains('neural') ||
                    name.contains('network') ||
                    name.contains('samantha'))) {
              await _engine.setVoice(<String, String>{
                'name': entry['name'].toString(),
                'locale': entry['locale'].toString(),
              });
              return;
            }
          }
        }
      }
    } catch (_) {
      // Fall back to default en-US engine voice silently.
    }
  }

  Future<void> setRate(double rate) async {
    _speechRate = rate.clamp(0.3, 0.75);
    notifyListeners();
    try {
      await _engine.setSpeechRate(_speechRate);
    } catch (_) {
      // Ignore on unsupported/test platforms.
    }
  }

  Future<void> cycleSpeed() async {
    if (_speechRate <= 0.42) {
      await setRate(0.5);
    } else if (_speechRate < 0.58) {
      await setRate(0.6);
    } else {
      await setRate(0.4);
    }
  }

  Future<void> play(String text, {String? id}) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    await initialize();
    await stop();
    _activeId = id ?? clean;
    _activeText = clean;
    _lastError = null;
    _state = TtsPlaybackState.playing;
    notifyListeners();
    try {
      await _engine.speak(clean);
    } catch (e) {
      _state = TtsPlaybackState.idle;
      _activeId = null;
      _lastError = e.toString();
      notifyListeners();
    }
  }

  /// Alias kept for callers that call `speak(...)`.
  Future<void> speak(String text, {String? id}) => play(text, id: id);

  Future<void> pause() async {
    if (_state != TtsPlaybackState.playing) return;
    try {
      final result = await _engine.pause();
      if (result == 1 || result == true) {
        _state = TtsPlaybackState.paused;
      } else {
        // Fallback when platform pause is unsupported.
        await _engine.stop();
        _state = TtsPlaybackState.paused;
      }
    } catch (_) {
      _state = TtsPlaybackState.paused;
    }
    notifyListeners();
  }

  Future<void> resume() async {
    if (_state != TtsPlaybackState.paused || _activeText.isEmpty) return;
    await play(_activeText, id: _activeId);
  }

  Future<void> togglePlayPause(String text, {String? id}) async {
    final targetId = id ?? text.trim();
    if (_activeId == targetId && _state == TtsPlaybackState.playing) {
      await pause();
    } else if (_activeId == targetId && _state == TtsPlaybackState.paused) {
      await resume();
    } else {
      await play(text, id: targetId);
    }
  }

  Future<void> stop() async {
    _state = TtsPlaybackState.idle;
    _activeId = null;
    notifyListeners();
    try {
      await _engine.stop();
    } catch (_) {
      // Ignore stop failures safely.
    }
  }
}

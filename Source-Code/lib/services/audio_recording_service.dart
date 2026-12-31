import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:record/record.dart';

import 'temp_path.dart';

enum AudioRecorderStatus {
  idle,
  recording,
  ready,
  playing,
  paused,
}

class RecordedClip {
  const RecordedClip({
    required this.id,
    required this.path,
    required this.durationSeconds,
    required this.createdAt,
  });

  final String id;
  final String path;
  final int durationSeconds;
  final DateTime createdAt;
}

/// Cross-platform audio recording & playback controller with Record, Stop,
/// Playback (Play/Pause/Stop), and Delete support.
class AudioRecordingService extends ChangeNotifier {
  AudioRecordingService({
    AudioRecorder? recorder,
    AudioPlayer? player,
  })  : _recorder = recorder ?? AudioRecorder(),
        _player = player ?? AudioPlayer() {
    _playerCompleteSub = _player.onPlayerComplete.listen((_) {
      if (_status == AudioRecorderStatus.playing) {
        _status = _clips.isNotEmpty
            ? AudioRecorderStatus.ready
            : AudioRecorderStatus.idle;
        notifyListeners();
      }
    });
  }

  final AudioRecorder _recorder;
  final AudioPlayer _player;
  StreamSubscription<void>? _playerCompleteSub;

  AudioRecorderStatus _status = AudioRecorderStatus.idle;
  int _recordSeconds = 0;
  Timer? _recordTimer;
  final List<RecordedClip> _clips = <RecordedClip>[];
  String? _activeClipId;
  String? _errorMessage;

  AudioRecorderStatus get status => _status;
  bool get isRecording => _status == AudioRecorderStatus.recording;
  bool get isPlaying => _status == AudioRecorderStatus.playing;
  bool get isPaused => _status == AudioRecorderStatus.paused;
  bool get hasRecording => _clips.isNotEmpty;
  int get recordSeconds => _recordSeconds;
  List<RecordedClip> get clips => List<RecordedClip>.unmodifiable(_clips);
  String? get activeClipId => _activeClipId;
  String? get errorMessage => _errorMessage;

  RecordedClip? get activeClip {
    if (_clips.isEmpty) return null;
    if (_activeClipId != null) {
      final match = _clips.where((c) => c.id == _activeClipId);
      if (match.isNotEmpty) return match.first;
    }
    return _clips.first;
  }

  Future<bool> startRecording() async {
    if (_status == AudioRecorderStatus.recording) return true;
    await stopPlayback();
    _errorMessage = null;

    try {
      final hasPermission = await _recorder.hasPermission();
      if (!hasPermission) {
        _errorMessage =
            'Microphone permission is required to record your voice.';
        notifyListeners();
        return false;
      }

      final id = 'rec_${DateTime.now().millisecondsSinceEpoch}';
      final path = await buildRecordingPath('$id.m4a');

      await _recorder.start(
        const RecordConfig(),
        path: path,
      );

      _recordSeconds = 0;
      _status = AudioRecorderStatus.recording;
      _recordTimer?.cancel();
      _recordTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        _recordSeconds += 1;
        notifyListeners();
      });
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Could not start recording: $e';
      _status = _clips.isNotEmpty
          ? AudioRecorderStatus.ready
          : AudioRecorderStatus.idle;
      notifyListeners();
      return false;
    }
  }

  Future<RecordedClip?> stopRecording() async {
    if (_status != AudioRecorderStatus.recording) return null;
    _recordTimer?.cancel();
    _recordTimer = null;

    try {
      final path = await _recorder.stop();
      if (path == null || path.trim().isEmpty) {
        _status = _clips.isNotEmpty
            ? AudioRecorderStatus.ready
            : AudioRecorderStatus.idle;
        notifyListeners();
        return null;
      }

      final clip = RecordedClip(
        id: 'clip_${DateTime.now().millisecondsSinceEpoch}',
        path: path,
        durationSeconds: _recordSeconds < 1 ? 1 : _recordSeconds,
        createdAt: DateTime.now(),
      );
      _clips.insert(0, clip);
      _activeClipId = clip.id;
      _status = AudioRecorderStatus.ready;
      notifyListeners();
      return clip;
    } catch (e) {
      _errorMessage = 'Could not save recording: $e';
      _status = _clips.isNotEmpty
          ? AudioRecorderStatus.ready
          : AudioRecorderStatus.idle;
      notifyListeners();
      return null;
    }
  }

  Future<void> playClip([RecordedClip? clip]) async {
    final target = clip ?? activeClip;
    if (target == null) return;
    _errorMessage = null;

    try {
      if (_status == AudioRecorderStatus.paused && _activeClipId == target.id) {
        await _player.resume();
        _status = AudioRecorderStatus.playing;
        notifyListeners();
        return;
      }

      await _player.stop();
      _activeClipId = target.id;
      final source = kIsWeb || target.path.startsWith('http') || target.path.startsWith('blob:')
          ? UrlSource(target.path)
          : DeviceFileSource(target.path);
      await _player.play(source);
      _status = AudioRecorderStatus.playing;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Playback error: $e';
      _status = AudioRecorderStatus.ready;
      notifyListeners();
    }
  }

  Future<void> pausePlayback() async {
    if (_status != AudioRecorderStatus.playing) return;
    try {
      await _player.pause();
      _status = AudioRecorderStatus.paused;
      notifyListeners();
    } catch (_) {
      _status = AudioRecorderStatus.paused;
      notifyListeners();
    }
  }

  Future<void> stopPlayback() async {
    if (_status != AudioRecorderStatus.playing &&
        _status != AudioRecorderStatus.paused) {
      return;
    }
    try {
      await _player.stop();
    } catch (_) {
      // Ignore stop failures safely.
    }
    _status = _clips.isNotEmpty
        ? AudioRecorderStatus.ready
        : AudioRecorderStatus.idle;
    notifyListeners();
  }

  Future<void> deleteClip([RecordedClip? clip]) async {
    final target = clip ?? activeClip;
    if (target == null) return;

    if (_activeClipId == target.id) {
      await stopPlayback();
    }
    _clips.removeWhere((c) => c.id == target.id);
    await deleteRecordingFile(target.path);

    if (_clips.isEmpty) {
      _activeClipId = null;
      _recordSeconds = 0;
      _status = AudioRecorderStatus.idle;
    } else {
      _activeClipId = _clips.first.id;
      _status = AudioRecorderStatus.ready;
    }
    notifyListeners();
  }

  /// Adds a clip directly (useful for testing and restoring clips).
  @visibleForTesting
  void addClipForTest(RecordedClip clip) {
    _clips.insert(0, clip);
    _activeClipId = clip.id;
    _status = AudioRecorderStatus.ready;
    notifyListeners();
  }

  @override
  void dispose() {
    _recordTimer?.cancel();
    _playerCompleteSub?.cancel();
    _recorder.dispose();
    _player.dispose();
    super.dispose();
  }
}

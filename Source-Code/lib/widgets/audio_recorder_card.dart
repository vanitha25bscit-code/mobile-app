import 'package:material_ui/material_ui.dart';

import '../services/audio_recording_service.dart';
import '../theme/app_theme.dart';
import 'icon_badge.dart';

/// Self-contained audio recorder card with Record, Stop, Playback, and Delete.
class AudioRecorderCard extends StatelessWidget {
  const AudioRecorderCard({
    super.key,
    required this.recordingService,
    this.title = 'Voice Recorder',
    this.subtitle = 'Record yourself, play it back, or delete and retry.',
  });

  final AudioRecordingService recordingService;
  final String title;
  final String subtitle;

  String _formatSeconds(int total) {
    final m = (total ~/ 60).toString().padLeft(2, '0');
    final s = (total % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: recordingService,
      builder: (context, _) {
        final isRecording = recordingService.isRecording;
        final isPlaying = recordingService.isPlaying;
        final isPaused = recordingService.isPaused;
        final hasClip = recordingService.hasRecording;
        final activeClip = recordingService.activeClip;

        String statusLabel;
        if (isRecording) {
          statusLabel =
              'Recording... ${_formatSeconds(recordingService.recordSeconds)}';
        } else if (isPlaying && activeClip != null) {
          statusLabel =
              'Playing (${_formatSeconds(activeClip.durationSeconds)})';
        } else if (isPaused && activeClip != null) {
          statusLabel =
              'Paused (${_formatSeconds(activeClip.durationSeconds)})';
        } else if (activeClip != null) {
          statusLabel =
              'Recorded (${_formatSeconds(activeClip.durationSeconds)})';
        } else {
          statusLabel = 'Ready to record';
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconBadge(
                      icon: isRecording
                          ? Icons.fiber_manual_record_rounded
                          : Icons.mic_rounded,
                      color: isRecording
                          ? AppTheme.accentCoral
                          : scheme.primary,
                      size: 42,
                      iconSize: 21,
                      radius: 13,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            statusLabel,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: isRecording
                                  ? AppTheme.accentCoral
                                  : (isPlaying
                                      ? AppTheme.successGreen
                                      : scheme.onSurfaceVariant),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: (isRecording
                                ? AppTheme.accentCoral
                                : scheme.primary)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _formatSeconds(
                          isRecording
                              ? recordingService.recordSeconds
                              : (activeClip?.durationSeconds ?? 0),
                        ),
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: isRecording
                              ? AppTheme.accentCoral
                              : scheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: isRecording
                          ? () => recordingService.stopRecording()
                          : () => recordingService.startRecording(),
                      style: FilledButton.styleFrom(
                        backgroundColor: isRecording
                            ? AppTheme.accentCoral
                            : scheme.primary,
                      ),
                      icon: Icon(
                        isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                        size: 19,
                      ),
                      label: Text(isRecording ? 'Stop' : 'Record'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: (!isRecording && hasClip)
                          ? () {
                              if (isPlaying) {
                                recordingService.pausePlayback();
                              } else {
                                recordingService.playClip();
                              }
                            }
                          : null,
                      icon: Icon(
                        isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        size: 20,
                      ),
                      label: Text(
                        isPlaying
                            ? 'Pause'
                            : (isPaused ? 'Resume' : 'Playback'),
                      ),
                    ),
                    if (isPlaying || isPaused)
                      OutlinedButton.icon(
                        onPressed: () => recordingService.stopPlayback(),
                        icon: const Icon(Icons.stop_circle_outlined, size: 18),
                        label: const Text('Stop Audio'),
                      ),
                    OutlinedButton.icon(
                      onPressed: (!isRecording && hasClip)
                          ? () => recordingService.deleteClip()
                          : null,
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        size: 19,
                        color: (!isRecording && hasClip)
                            ? scheme.error
                            : null,
                      ),
                      label: Text(
                        'Delete',
                        style: TextStyle(
                          color: (!isRecording && hasClip)
                              ? scheme.error
                              : null,
                        ),
                      ),
                    ),
                  ],
                ),
                if (recordingService.clips.length > 1) ...[
                  const SizedBox(height: 14),
                  Text(
                    'Saved Takes (${recordingService.clips.length})',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 6),
                  ...List<Widget>.generate(recordingService.clips.length, (i) {
                    final clip = recordingService.clips[i];
                    final isCurrent = clip.id == activeClip?.id;
                    return ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        isCurrent && isPlaying
                            ? Icons.graphic_eq_rounded
                            : Icons.audiotrack_rounded,
                        color: isCurrent ? scheme.primary : scheme.onSurfaceVariant,
                      ),
                      title: Text(
                        'Take ${recordingService.clips.length - i} · ${_formatSeconds(clip.durationSeconds)}',
                        style: TextStyle(
                          fontWeight:
                              isCurrent ? FontWeight.w800 : FontWeight.w600,
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Play take',
                            onPressed: () => recordingService.playClip(clip),
                            icon: const Icon(Icons.play_arrow_rounded, size: 20),
                          ),
                          IconButton(
                            tooltip: 'Delete take',
                            onPressed: () => recordingService.deleteClip(clip),
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              size: 19,
                              color: scheme.error,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
                if (recordingService.errorMessage != null) ...[
                  const SizedBox(height: 10),
                  Text(
                    recordingService.errorMessage!,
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
        );
      },
    );
  }
}

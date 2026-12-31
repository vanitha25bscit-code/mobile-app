import 'package:material_ui/material_ui.dart';

import '../services/tts_service.dart';
import '../theme/app_theme.dart';

/// Compact, accessible AI Text-to-Speech player bar with Play, Pause, and Stop.
class TtsControlBar extends StatelessWidget {
  const TtsControlBar({
    super.key,
    required this.ttsService,
    required this.text,
    this.playbackId,
    this.label = 'Listen (AI Voice)',
    this.showSpeedToggle = true,
  });

  final TtsService ttsService;
  final String text;
  final String? playbackId;
  final String label;
  final bool showSpeedToggle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final targetId = playbackId ?? text.trim();

    return ListenableBuilder(
      listenable: ttsService,
      builder: (context, _) {
        final isMine = ttsService.activeId == targetId;
        final isPlaying = isMine && ttsService.isPlaying;
        final isPaused = isMine && ttsService.isPaused;
        final isActive = isPlaying || isPaused;

        final statusText = isPlaying
            ? 'Speaking clearly...'
            : (isPaused ? 'Paused' : label);

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isActive
                ? scheme.primaryContainer.withValues(alpha: 0.45)
                : scheme.surfaceContainerHighest.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isActive
                  ? scheme.primary.withValues(alpha: 0.4)
                  : scheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            children: [
              IconButton.filled(
                tooltip: isPlaying
                    ? 'Pause'
                    : (isPaused ? 'Resume' : 'Play'),
                onPressed: () => ttsService.togglePlayPause(text, id: targetId),
                style: IconButton.styleFrom(
                  backgroundColor:
                      isPlaying ? AppTheme.warmAmber : scheme.primary,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(38, 38),
                ),
                icon: Icon(
                  isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  size: 20,
                ),
              ),
              const SizedBox(width: 6),
              IconButton.outlined(
                tooltip: 'Stop',
                onPressed: isActive ? () => ttsService.stop() : null,
                style: IconButton.styleFrom(
                  minimumSize: const Size(36, 36),
                ),
                icon: const Icon(Icons.stop_rounded, size: 19),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  statusText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: isActive ? scheme.primary : scheme.onSurfaceVariant,
                      ),
                ),
              ),
              if (showSpeedToggle)
                TextButton(
                  onPressed: () => ttsService.cycleSpeed(),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(44, 34),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: Text(
                    ttsService.speedLabel,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

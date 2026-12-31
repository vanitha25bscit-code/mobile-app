import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/learning_models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_card.dart';

class SpeakingSessionScreen extends StatefulWidget {
  const SpeakingSessionScreen({
    super.key,
    required this.topic,
    required this.appState,
  });

  final SpeakingTopic topic;
  final AppState appState;

  @override
  State<SpeakingSessionScreen> createState() => _SpeakingSessionScreenState();
}

class _SpeakingSessionScreenState extends State<SpeakingSessionScreen> {
  final Set<int> _practicedPhraseIndices = <int>{};
  final Set<int> _checkedPoints = <int>{};
  final TextEditingController _notesController = TextEditingController();
  bool _showSample = false;
  bool _isRecording = false;
  int _elapsedSeconds = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _notesController.dispose();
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
        return AppTheme.sunsetGradient;
    }
  }

  void _toggleTimer() {
    if (_isRecording) {
      _timer?.cancel();
      setState(() => _isRecording = false);
      return;
    }
    setState(() => _isRecording = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _elapsedSeconds += 1);
    });
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRecording = false;
      _elapsedSeconds = 0;
    });
  }

  String _formatDuration(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Future<void> _completeSession() async {
    _timer?.cancel();
    if (_isRecording) {
      setState(() => _isRecording = false);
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
            '1. Read Key Phrases Aloud',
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
            '2. Timed Speaking Prompt',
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
                          color: (_isRecording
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
                            color: _isRecording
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
                            _isRecording
                                ? Icons.pause_rounded
                                : Icons.mic_rounded,
                          ),
                          label: Text(_isRecording ? 'Pause' : 'Start Speaking'),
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
                  const SizedBox(height: 14),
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
          Text(
            '3. Self-Check',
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

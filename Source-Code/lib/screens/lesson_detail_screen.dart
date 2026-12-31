import 'package:material_ui/material_ui.dart';

import '../models/learning_models.dart';
import '../providers/app_state.dart';

class LessonDetailScreen extends StatefulWidget {
  const LessonDetailScreen({
    super.key,
    required this.lesson,
    required this.appState,
  });

  final Lesson lesson;
  final AppState appState;

  @override
  State<LessonDetailScreen> createState() => _LessonDetailScreenState();
}

class _LessonDetailScreenState extends State<LessonDetailScreen> {
  int? _selectedOption;
  bool _checkSubmitted = false;

  @override
  void initState() {
    super.initState();
    widget.appState.markLessonOpened(widget.lesson.id);
  }

  Future<void> _completeLesson() async {
    final earnedNew = await widget.appState.completeLesson(widget.lesson);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          earnedNew
              ? 'Lesson completed! +${widget.lesson.xpReward} XP earned.'
              : 'Lesson reviewed! Great consistency.',
        ),
      ),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final lesson = widget.lesson;
    final isDone = widget.appState.progress.completedLessonIds.contains(lesson.id);
    final isCorrect = _checkSubmitted && _selectedOption == lesson.check.correctIndex;

    return Scaffold(
      appBar: AppBar(
        title: Text('${lesson.level} · ${lesson.category}'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [scheme.primary, scheme.tertiary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${lesson.durationMinutes} min  ·  +${lesson.xpReward} XP',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  lesson.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  lesson.summary,
                  style: const TextStyle(color: Colors.white, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Learning Objectives',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 10),
                  ...lesson.objectives.map(
                    (obj) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.check_circle_outline_rounded,
                              size: 18, color: scheme.tertiary),
                          const SizedBox(width: 8),
                          Expanded(child: Text(obj, style: const TextStyle(height: 1.35))),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.lightbulb_rounded, color: scheme.secondary, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          lesson.grammarTitle,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    lesson.grammarExplanation,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.45),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Key Vocabulary',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 10),
          ...lesson.vocabulary.map(
            (v) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        v.term,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        v.phonetic,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(v.meaning, style: const TextStyle(height: 1.35)),
                      const SizedBox(height: 6),
                      Text(
                        '"${v.example}"',
                        style: TextStyle(
                          fontStyle: FontStyle.italic,
                          color: scheme.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Natural Dialogue',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: lesson.dialogue.map((line) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 72,
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text(
                            line.speaker,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: scheme.primary,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(line.line, style: const TextStyle(height: 1.4)),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Quick Comprehension Check',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    lesson.check.prompt,
                    style: const TextStyle(fontWeight: FontWeight.w600, height: 1.35),
                  ),
                  const SizedBox(height: 12),
                  ...List<Widget>.generate(lesson.check.options.length, (i) {
                    final selected = _selectedOption == i;
                    final correctOption = i == lesson.check.correctIndex;
                    Color borderColor = scheme.outlineVariant;
                    Color? bgColor;
                    if (_checkSubmitted && correctOption) {
                      borderColor = scheme.tertiary;
                      bgColor = scheme.tertiary.withValues(alpha: 0.12);
                    } else if (_checkSubmitted && selected && !correctOption) {
                      borderColor = scheme.error;
                      bgColor = scheme.error.withValues(alpha: 0.10);
                    } else if (selected) {
                      borderColor = scheme.primary;
                      bgColor = scheme.primary.withValues(alpha: 0.10);
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: _checkSubmitted
                            ? null
                            : () => setState(() => _selectedOption = i),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: borderColor, width: selected ? 1.6 : 1),
                          ),
                          child: Text(lesson.check.options[i]),
                        ),
                      ),
                    );
                  }),
                  if (!_checkSubmitted) ...[
                    const SizedBox(height: 4),
                    FilledButton.tonal(
                      onPressed: _selectedOption == null
                          ? null
                          : () => setState(() => _checkSubmitted = true),
                      child: const Text('Check answer'),
                    ),
                  ] else ...[
                    const SizedBox(height: 6),
                    Text(
                      isCorrect
                          ? 'Spot on! ${lesson.check.explanation}'
                          : 'Not quite. ${lesson.check.explanation}',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: isCorrect ? scheme.tertiary : scheme.error,
                        height: 1.35,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              onPressed: _completeLesson,
              icon: Icon(isDone ? Icons.check_circle_rounded : Icons.task_alt_rounded),
              label: Text(
                isDone
                    ? 'Completed — Mark Reviewed'
                    : 'Complete Lesson (+${lesson.xpReward} XP)',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

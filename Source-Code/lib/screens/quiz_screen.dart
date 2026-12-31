import 'package:material_ui/material_ui.dart';

import '../data/learning_content.dart';
import '../models/learning_models.dart';
import '../providers/app_state.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  String _selectedCategory = 'All';
  int _index = 0;
  int _score = 0;
  int? _pickedOption;
  bool _answered = false;
  bool _finished = false;
  bool _started = false;
  List<QuizQuestion> _questions = LearningContent.quizQuestions;

  void _startQuiz() {
    final pool = _selectedCategory == 'All'
        ? List<QuizQuestion>.from(LearningContent.quizQuestions)
        : LearningContent.quizQuestions
            .where((q) => q.category == _selectedCategory)
            .toList();
    setState(() {
      _questions = pool;
      _index = 0;
      _score = 0;
      _pickedOption = null;
      _answered = false;
      _finished = false;
      _started = true;
    });
  }

  void _selectOption(int optionIndex) {
    if (_answered) return;
    final question = _questions[_index];
    setState(() {
      _pickedOption = optionIndex;
      _answered = true;
      if (optionIndex == question.correctIndex) {
        _score += 1;
      }
    });
  }

  Future<void> _nextQuestion() async {
    if (_index + 1 >= _questions.length) {
      await widget.appState.recordQuizResult(score: _score, total: _questions.length);
      if (!mounted) return;
      setState(() => _finished = true);
      return;
    }
    setState(() {
      _index += 1;
      _pickedOption = null;
      _answered = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (!_started) {
      return Scaffold(
        appBar: AppBar(title: const Text('Interactive Quiz')),
        body: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [scheme.primary, scheme.secondary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.quiz_rounded, color: Colors.white, size: 32),
                    SizedBox(height: 12),
                    Text(
                      'Check your fluency',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Earn 8 XP per correct answer plus a 15 XP bonus for scoring 80% or higher.',
                      style: TextStyle(color: Colors.white, height: 1.4),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Text(
                'Choose a focus area',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: LearningContent.quizCategories.map((cat) {
                  final count = cat == 'All'
                      ? LearningContent.quizQuestions.length
                      : LearningContent.quizQuestions
                          .where((q) => q.category == cat)
                          .length;
                  return ChoiceChip(
                    label: Text('$cat ($count)'),
                    selected: _selectedCategory == cat,
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  );
                }).toList(),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  onPressed: _startQuiz,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text(
                    'Begin Quiz',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_finished) {
      final total = _questions.length;
      final percent = total == 0 ? 0 : ((_score / total) * 100).round();
      final xpEarned = (_score * 8) + (percent >= 80 ? 15 : 0);

      return Scaffold(
        appBar: AppBar(title: const Text('Quiz Summary')),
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
                        color: (percent >= 80 ? scheme.tertiary : scheme.primary)
                            .withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        percent >= 80
                            ? Icons.emoji_events_rounded
                            : Icons.thumb_up_rounded,
                        size: 36,
                        color: percent >= 80 ? scheme.tertiary : scheme.primary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      percent >= 80 ? 'Outstanding!' : 'Solid Effort!',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'You scored $_score / $total ($percent%)',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Chip(
                      avatar: Icon(Icons.bolt_rounded, color: scheme.secondary, size: 18),
                      label: Text(
                        '+$xpEarned XP earned',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => setState(() => _started = false),
                            child: const Text('Topics'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton(
                            onPressed: _startQuiz,
                            child: const Text('Retry'),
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

    final question = _questions[_index];
    final progress = (_index + 1) / _questions.length;
    final isCorrect = _answered && _pickedOption == question.correctIndex;

    return Scaffold(
      appBar: AppBar(
        title: Text('Question ${_index + 1} of ${_questions.length}'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(value: progress, minHeight: 8),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Chip(
                label: Text(question.category),
                visualDensity: VisualDensity.compact,
              ),
              const SizedBox(width: 8),
              Chip(
                label: Text(question.level),
                visualDensity: VisualDensity.compact,
              ),
              const Spacer(),
              Text(
                'Score: $_score',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: scheme.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                question.prompt,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.35,
                    ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ...List<Widget>.generate(question.options.length, (i) {
            final isPicked = _pickedOption == i;
            final isRight = i == question.correctIndex;
            Color borderColor = scheme.outlineVariant.withValues(alpha: 0.7);
            Color? bgColor;
            IconData? statusIcon;
            Color? iconColor;

            if (_answered && isRight) {
              borderColor = scheme.tertiary;
              bgColor = scheme.tertiary.withValues(alpha: 0.14);
              statusIcon = Icons.check_circle_rounded;
              iconColor = scheme.tertiary;
            } else if (_answered && isPicked && !isRight) {
              borderColor = scheme.error;
              bgColor = scheme.error.withValues(alpha: 0.12);
              statusIcon = Icons.cancel_rounded;
              iconColor = scheme.error;
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                color: bgColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: borderColor, width: _answered && (isRight || isPicked) ? 1.8 : 1),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: _answered ? null : () => _selectOption(i),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                    child: Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHighest.withValues(alpha: 0.7),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              String.fromCharCode(65 + i),
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            question.options[i],
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                          ),
                        ),
                        if (statusIcon != null) Icon(statusIcon, color: iconColor),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
          if (_answered) ...[
            const SizedBox(height: 8),
            Card(
              color: (isCorrect ? scheme.tertiary : scheme.error).withValues(alpha: 0.10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: (isCorrect ? scheme.tertiary : scheme.error).withValues(alpha: 0.4),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isCorrect ? 'Correct!' : 'Review this one',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: isCorrect ? scheme.tertiary : scheme.error,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      question.explanation,
                      style: const TextStyle(height: 1.4),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                onPressed: _nextQuestion,
                child: Text(
                  _index + 1 >= _questions.length ? 'Finish Quiz' : 'Next Question',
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

import 'package:material_ui/material_ui.dart';

import '../data/learning_content.dart';
import '../models/learning_models.dart';
import '../providers/app_state.dart';

class SentenceBuilderScreen extends StatefulWidget {
  const SentenceBuilderScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<SentenceBuilderScreen> createState() => _SentenceBuilderScreenState();
}

class _SentenceBuilderScreenState extends State<SentenceBuilderScreen> {
  int _index = 0;
  List<int> _pickedIndices = <int>[];
  bool _checked = false;
  bool _isCorrect = false;
  bool _showHint = false;

  SentenceChallenge get _current => LearningContent.sentenceChallenges[_index];

  void _toggleToken(int tokenIndex) {
    if (_checked && _isCorrect) return;
    setState(() {
      _checked = false;
      if (_pickedIndices.contains(tokenIndex)) {
        _pickedIndices.remove(tokenIndex);
      } else {
        _pickedIndices.add(tokenIndex);
      }
    });
  }

  Future<void> _checkAnswer() async {
    final built = _pickedIndices.map((i) => _current.tokens[i]).toList();
    final target = _current.answer;
    var ok = built.length == target.length;
    if (ok) {
      for (var i = 0; i < target.length; i++) {
        if (built[i] != target[i]) {
          ok = false;
          break;
        }
      }
    }
    setState(() {
      _checked = true;
      _isCorrect = ok;
    });
    if (ok) {
      final earnedNew = await widget.appState.completeSentence(_current.id);
      if (!mounted) return;
      if (earnedNew) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Great syntax! +15 XP earned.')),
        );
      }
    }
  }

  void _goTo(int nextIndex) {
    setState(() {
      _index = nextIndex % LearningContent.sentenceChallenges.length;
      _pickedIndices = <int>[];
      _checked = false;
      _isCorrect = false;
      _showHint = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final challenge = _current;
    final completed = widget.appState.progress.completedSentenceIds;
    final allPicked = _pickedIndices.length == challenge.tokens.length;

    return Scaffold(
      appBar: AppBar(
        title: Text('Sentence Builder (${_index + 1}/${LearningContent.sentenceChallenges.length})'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          Row(
            children: [
              Chip(
                label: Text(challenge.level),
                visualDensity: VisualDensity.compact,
              ),
              const SizedBox(width: 8),
              if (completed.contains(challenge.id))
                Chip(
                  avatar: Icon(Icons.check_circle_rounded, color: scheme.tertiary, size: 16),
                  label: const Text('Solved'),
                  visualDensity: VisualDensity.compact,
                ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => setState(() => _showHint = !_showHint),
                icon: const Icon(Icons.lightbulb_outline_rounded, size: 18),
                label: Text(_showHint ? 'Hide hint' : 'Hint'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            challenge.prompt,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          if (_showHint) ...[
            const SizedBox(height: 8),
            Text(
              'Hint: ${challenge.hint}',
              style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: 18),
          Container(
            constraints: const BoxConstraints(minHeight: 112),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _checked
                    ? (_isCorrect ? scheme.tertiary : scheme.error)
                    : scheme.outlineVariant,
                width: _checked ? 1.8 : 1.0,
              ),
            ),
            child: _pickedIndices.isEmpty
                ? Center(
                    child: Text(
                      'Tap words below to build the sentence',
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  )
                : Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _pickedIndices.map((tokenIdx) {
                      return ActionChip(
                        label: Text(
                          challenge.tokens[tokenIdx],
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        backgroundColor: scheme.primaryContainer,
                        onPressed: () => _toggleToken(tokenIdx),
                      );
                    }).toList(),
                  ),
          ),
          const SizedBox(height: 20),
          Text(
            'Word Bank',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 10,
            children: List<Widget>.generate(challenge.tokens.length, (i) {
              final used = _pickedIndices.contains(i);
              return ActionChip(
                label: Text(
                  challenge.tokens[i],
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: used ? scheme.onSurfaceVariant.withValues(alpha: 0.4) : null,
                  ),
                ),
                onPressed: used ? null : () => _toggleToken(i),
              );
            }),
          ),
          if (_checked) ...[
            const SizedBox(height: 20),
            Card(
              color: (_isCorrect ? scheme.tertiary : scheme.error).withValues(alpha: 0.10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: (_isCorrect ? scheme.tertiary : scheme.error).withValues(alpha: 0.4),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isCorrect ? 'Perfect word order!' : 'Not quite right — try rearranging',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: _isCorrect ? scheme.tertiary : scheme.error,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _isCorrect
                          ? '"${challenge.answer.join(' ')}"\n${challenge.grammarNote}'
                          : 'Tap any word in your sentence box to move it back.',
                      style: const TextStyle(height: 1.4),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _pickedIndices.isEmpty
                      ? null
                      : () => setState(() {
                            _pickedIndices = <int>[];
                            _checked = false;
                            _isCorrect = false;
                          }),
                  child: const Text('Clear'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: _isCorrect
                      ? () => _goTo(_index + 1)
                      : (allPicked ? _checkAnswer : null),
                  child: Text(_isCorrect ? 'Next Challenge' : 'Check'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

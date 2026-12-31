import 'package:material_ui/material_ui.dart';

import '../data/learning_content.dart';
import '../models/learning_models.dart';
import '../providers/app_state.dart';

class FlashcardsScreen extends StatefulWidget {
  const FlashcardsScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<FlashcardsScreen> createState() => _FlashcardsScreenState();
}

class _FlashcardsScreenState extends State<FlashcardsScreen> {
  String _category = 'All';
  int _index = 0;
  bool _showBack = false;

  List<VocabWord> get _cards {
    if (_category == 'All') return LearningContent.vocabulary;
    if (_category == 'Saved') {
      final saved = widget.appState.progress.savedWordIds;
      return LearningContent.vocabulary
          .where((w) => saved.contains(w.id))
          .toList();
    }
    return LearningContent.vocabulary
        .where((w) => w.category == _category)
        .toList();
  }

  void _step(int delta, int length) {
    if (length == 0) return;
    setState(() {
      _index = (_index + delta + length) % length;
      _showBack = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final cards = _cards;
    final safeIndex = cards.isEmpty ? 0 : _index % cards.length;
    final word = cards.isEmpty ? null : cards[safeIndex];
    final masteredIds = widget.appState.progress.masteredWordIds;

    return Scaffold(
      appBar: AppBar(title: const Text('Smart Flashcards')),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          children: [
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: LearningContent.vocabCategories.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = LearningContent.vocabCategories[index];
                  return FilterChip(
                    label: Text(cat),
                    selected: _category == cat,
                    onSelected: (_) => setState(() {
                      _category = cat;
                      _index = 0;
                      _showBack = false;
                    }),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            if (word == null)
              Expanded(
                child: Center(
                  child: Text(
                    'No cards in this category yet.\nBookmark words from the Dictionary tab.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: scheme.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                ),
              )
            else ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Card ${safeIndex + 1} of ${cards.length}',
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                  if (masteredIds.contains(word.id))
                    Chip(
                      avatar: Icon(
                        Icons.check_circle_rounded,
                        color: scheme.tertiary,
                        size: 16,
                      ),
                      label: const Text('Mastered'),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _showBack = !_showBack),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 240),
                    child: Container(
                      key: ValueKey<String>('${word.id}_$_showBack'),
                      width: double.infinity,
                      padding: const EdgeInsets.all(26),
                      decoration: BoxDecoration(
                        color: _showBack
                            ? scheme.primaryContainer.withValues(alpha: 0.45)
                            : Theme.of(context).cardTheme.color,
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(
                          color: _showBack
                              ? scheme.primary.withValues(alpha: 0.4)
                              : scheme.outlineVariant.withValues(alpha: 0.6),
                        ),
                      ),
                      child: _showBack
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'MEANING',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.1,
                                    color: scheme.primary,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  word.definition,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        height: 1.3,
                                      ),
                                ),
                                const SizedBox(height: 20),
                                Text(
                                  'EXAMPLE',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.1,
                                    color: scheme.secondary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '"${word.example}"',
                                  style: Theme.of(context).textTheme.bodyLarge
                                      ?.copyWith(
                                        fontStyle: FontStyle.italic,
                                        height: 1.45,
                                      ),
                                ),
                                const SizedBox(height: 18),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: word.synonyms
                                      .map(
                                        (s) => Chip(
                                          label: Text(s),
                                          visualDensity: VisualDensity.compact,
                                        ),
                                      )
                                      .toList(),
                                ),
                              ],
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Chip(
                                  label: Text(
                                    '${word.level} · ${word.category}',
                                  ),
                                  visualDensity: VisualDensity.compact,
                                ),
                                const SizedBox(height: 24),
                                Text(
                                  word.word,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context)
                                      .textTheme
                                      .displaySmall
                                      ?.copyWith(fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  word.phonetic,
                                  style: Theme.of(context).textTheme.titleMedium
                                      ?.copyWith(
                                        color: scheme.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  word.partOfSpeech,
                                  style: TextStyle(
                                    color: scheme.onSurfaceVariant,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                                const SizedBox(height: 36),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.touch_app_rounded,
                                      size: 18,
                                      color: scheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Tap card to reveal meaning',
                                      style: TextStyle(
                                        color: scheme.onSurfaceVariant,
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
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await widget.appState.setWordMastered(word.id, false);
                        if (!mounted) return;
                        _step(1, cards.length);
                      },
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Still Learning'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () async {
                        await widget.appState.setWordMastered(word.id, true);
                        if (!mounted) return;
                        _step(1, cards.length);
                      },
                      icon: const Icon(Icons.check_rounded),
                      label: const Text('Mastered (+10)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: () => _step(-1, cards.length),
                    icon: const Icon(Icons.chevron_left_rounded),
                    label: const Text('Previous'),
                  ),
                  TextButton.icon(
                    onPressed: () => _step(1, cards.length),
                    icon: const Icon(Icons.chevron_right_rounded),
                    label: const Text('Next'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../data/learning_content.dart';
import '../models/learning_models.dart';
import '../providers/app_state.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_card.dart';
import '../widgets/tts_control_bar.dart';
import 'daily_vocab_screen.dart';

class VocabularyScreen extends StatefulWidget {
  const VocabularyScreen({super.key, required this.appState});

  final AppState appState;

  @override
  State<VocabularyScreen> createState() => _VocabularyScreenState();
}

class _VocabularyScreenState extends State<VocabularyScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TtsService _ttsService = TtsService();
  String _category = 'All';
  String _query = '';

  @override
  void dispose() {
    _ttsService.stop();
    _searchController.dispose();
    super.dispose();
  }

  List<VocabWord> _filteredWords() {
    final saved = widget.appState.progress.savedWordIds;
    final lower = _query.trim().toLowerCase();

    return LearningContent.vocabulary.where((word) {
      if (_category == 'Saved' && !saved.contains(word.id)) return false;
      if (_category != 'All' && _category != 'Saved' && word.category != _category) {
        return false;
      }
      if (lower.isEmpty) return true;
      return word.word.toLowerCase().contains(lower) ||
          word.definition.toLowerCase().contains(lower) ||
          word.synonyms.any((s) => s.toLowerCase().contains(lower));
    }).toList();
  }

  void _showWordDetail(VocabWord word) {
    final scheme = Theme.of(context).colorScheme;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return ListenableBuilder(
          listenable: widget.appState,
          builder: (context, _) {
            final isSaved = widget.appState.progress.savedWordIds.contains(word.id);
            final isMastered = widget.appState.progress.masteredWordIds.contains(word.id);

            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          word.word,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ),
                      Chip(
                        label: Text('${word.level} · ${word.category}'),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${word.phonetic}  ·  ${word.partOfSpeech}',
                    style: TextStyle(
                      color: scheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TtsControlBar(
                    ttsService: _ttsService,
                    text: '${word.word}. ${word.example}',
                    playbackId: 'vocab_${word.id}',
                    label: 'Hear word & example',
                  ),
                  const SizedBox(height: 14),
                  Text(
                    word.definition,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.45),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      '"${word.example}"',
                      style: const TextStyle(fontStyle: FontStyle.italic, height: 1.4),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Synonyms',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: word.synonyms
                        .map((s) => Chip(
                              label: Text(s),
                              visualDensity: VisualDensity.compact,
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => widget.appState.toggleSavedWord(word.id),
                          icon: Icon(
                            isSaved
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_outline_rounded,
                          ),
                          label: Text(isSaved ? 'Saved' : 'Bookmark'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () =>
                              widget.appState.setWordMastered(word.id, !isMastered),
                          icon: Icon(
                            isMastered
                                ? Icons.check_circle_rounded
                                : Icons.check_circle_outline_rounded,
                          ),
                          label: Text(isMastered ? 'Mastered' : 'Mark Mastered'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final words = _filteredWords();
    final savedIds = widget.appState.progress.savedWordIds;
    final masteredIds = widget.appState.progress.masteredWordIds;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Dictionary',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => DailyVocabScreen(appState: widget.appState),
              ),
            ),
            icon: const Icon(Icons.auto_awesome_rounded, size: 18),
            label: const Text("Today's 5"),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: GradientCard(
              gradient: AppTheme.sunsetGradient,
              shadowColor: AppTheme.accentCoral,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              borderRadius: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _MiniCounter(
                    label: 'Words',
                    value: '${LearningContent.vocabulary.length}',
                  ),
                  _MiniCounter(
                    label: 'Saved',
                    value: '${savedIds.length}',
                  ),
                  _MiniCounter(
                    label: 'Mastered',
                    value: '${masteredIds.length}',
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'Search words, meanings, or synonyms',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: LearningContent.vocabCategories.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = LearningContent.vocabCategories[index];
                return FilterChip(
                  label: Text(cat == 'Saved' ? 'Saved (${savedIds.length})' : cat),
                  selected: _category == cat,
                  onSelected: (_) => setState(() => _category = cat),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: words.isEmpty
                ? Center(
                    child: Text(
                      'No matching vocabulary entries found.',
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                    itemCount: words.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final word = words[index];
                      final isSaved = savedIds.contains(word.id);
                      final isMastered = masteredIds.contains(word.id);

                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          onTap: () => _showWordDetail(word),
                          title: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  word.word,
                                  style: const TextStyle(fontWeight: FontWeight.w800),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: scheme.primaryContainer.withValues(alpha: 0.7),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  word.level,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: scheme.onPrimaryContainer,
                                  ),
                                ),
                              ),
                              if (isMastered) ...[
                                const SizedBox(width: 6),
                                Icon(Icons.verified_rounded,
                                    size: 16, color: scheme.tertiary),
                              ],
                            ],
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              word.definition,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: scheme.onSurfaceVariant),
                            ),
                          ),
                          trailing: IconButton(
                            tooltip: isSaved ? 'Remove bookmark' : 'Bookmark',
                            icon: Icon(
                              isSaved
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_outline_rounded,
                              color: isSaved ? scheme.secondary : scheme.onSurfaceVariant,
                            ),
                            onPressed: () => widget.appState.toggleSavedWord(word.id),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _MiniCounter extends StatelessWidget {
  const _MiniCounter({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}


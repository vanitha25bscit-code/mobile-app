import 'package:material_ui/material_ui.dart';

import '../data/learning_content.dart';
import '../models/learning_models.dart';
import '../providers/app_state.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_card.dart';
import '../widgets/icon_badge.dart';
import '../widgets/tts_control_bar.dart';

class DailyVocabScreen extends StatefulWidget {
  const DailyVocabScreen({
    super.key,
    required this.appState,
    this.ttsService,
  });

  final AppState appState;
  final TtsService? ttsService;

  @override
  State<DailyVocabScreen> createState() => _DailyVocabScreenState();
}

class _DailyVocabScreenState extends State<DailyVocabScreen> {
  late final TtsService _ttsService;
  late final bool _ownsTts;
  String _filter = "Today's 5";

  static const List<String> _filters = <String>[
    "Today's 5",
    'All',
    'Daily',
    'Business',
    'Academic',
    'Idioms',
    'Saved',
  ];

  @override
  void initState() {
    super.initState();
    _ownsTts = widget.ttsService == null;
    _ttsService = widget.ttsService ?? TtsService();
  }

  @override
  void dispose() {
    if (_ownsTts) _ttsService.stop();
    super.dispose();
  }

  List<VocabWord> _visibleWords(List<VocabWord> dailySet) {
    final saved = widget.appState.progress.savedWordIds;
    if (_filter == "Today's 5") return dailySet;
    if (_filter == 'All') return LearningContent.vocabulary;
    if (_filter == 'Saved') {
      return LearningContent.vocabulary
          .where((w) => saved.contains(w.id))
          .toList();
    }
    return LearningContent.vocabulary
        .where((w) => w.category == _filter)
        .toList();
  }

  String _buildPlaylistScript(List<VocabWord> words) {
    return words
        .map((w) => '${w.word}. ${w.definition} Example: ${w.example}')
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dailySet = LearningContent.dailyVocabularySet(count: 5);
    final words = _visibleWords(dailySet);
    final savedIds = widget.appState.progress.savedWordIds;
    final masteredIds = widget.appState.progress.masteredWordIds;
    final dailyLearnedCount =
        dailySet.where((w) => masteredIds.contains(w.id)).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Daily Vocabulary',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          GradientCard(
            gradient: AppTheme.sunsetGradient,
            shadowColor: AppTheme.accentCoral,
            padding: const EdgeInsets.all(18),
            borderRadius: 24,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const IconBadge(
                      icon: Icons.auto_awesome_rounded,
                      gradient: LinearGradient(
                        colors: <Color>[Color(0x44FFFFFF), Color(0x22FFFFFF)],
                      ),
                      size: 48,
                      iconSize: 24,
                      radius: 14,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Today's English Words",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '$dailyLearnedCount of ${dailySet.length} daily words mastered',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: dailySet.isEmpty
                        ? 0
                        : (dailyLearnedCount / dailySet.length).clamp(0.0, 1.0),
                    minHeight: 7,
                    color: Colors.white,
                    backgroundColor: Colors.white24,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (words.isNotEmpty)
            TtsControlBar(
              ttsService: _ttsService,
              text: _buildPlaylistScript(words),
              playbackId: 'daily_vocab_all_$_filter',
              label: 'Play all (${words.length} words & meanings)',
            ),
          const SizedBox(height: 14),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final f = _filters[index];
                return FilterChip(
                  label: Text(f == 'Saved' ? 'Saved (${savedIds.length})' : f),
                  selected: _filter == f,
                  onSelected: (_) => setState(() => _filter = f),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          if (words.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  'No vocabulary words in this filter yet.',
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ),
            )
          else
            ...words.map((word) {
              final isSaved = savedIds.contains(word.id);
              final isMastered = masteredIds.contains(word.id);
              final spokenScript =
                  '${word.word}. Meaning: ${word.definition} Example: ${word.example}';

              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    word.word,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '${word.phonetic}  ·  ${word.partOfSpeech}',
                                    style: TextStyle(
                                      color: scheme.primary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Chip(
                              label: Text('${word.level} · ${word.category}'),
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          word.definition,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(height: 1.45),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: scheme.surfaceContainerHighest
                                .withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '"${word.example}"',
                            style: TextStyle(
                              fontStyle: FontStyle.italic,
                              color: scheme.onSurfaceVariant,
                              height: 1.4,
                            ),
                          ),
                        ),
                        if (word.synonyms.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: word.synonyms
                                .map((s) => Chip(
                                      label: Text(s,
                                          style: const TextStyle(fontSize: 12)),
                                      visualDensity: VisualDensity.compact,
                                    ))
                                .toList(),
                          ),
                        ],
                        const SizedBox(height: 12),
                        TtsControlBar(
                          ttsService: _ttsService,
                          text: spokenScript,
                          playbackId: 'daily_word_${word.id}',
                          label: 'Hear word, meaning & example',
                          showSpeedToggle: false,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () =>
                                    widget.appState.toggleSavedWord(word.id),
                                icon: Icon(
                                  isSaved
                                      ? Icons.bookmark_rounded
                                      : Icons.bookmark_outline_rounded,
                                  size: 18,
                                ),
                                label: Text(isSaved ? 'Saved' : 'Save'),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: FilledButton.tonalIcon(
                                onPressed: () => widget.appState
                                    .setWordMastered(word.id, !isMastered),
                                icon: Icon(
                                  isMastered
                                      ? Icons.check_circle_rounded
                                      : Icons.check_circle_outline_rounded,
                                  size: 18,
                                ),
                                label: Text(
                                    isMastered ? 'Mastered' : 'Learn (+10 XP)'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

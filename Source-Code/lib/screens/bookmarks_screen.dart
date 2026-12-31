import 'package:material_ui/material_ui.dart';

import '../data/learning_content.dart';
import '../models/learning_models.dart';
import '../providers/app_state.dart';
import '../services/tts_service.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_card.dart';
import '../widgets/icon_badge.dart';
import '../widgets/section_header.dart';
import '../widgets/tts_control_bar.dart';
import 'ai_phone_roleplay_screen.dart';
import 'speaking_session_screen.dart';

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({
    super.key,
    required this.appState,
    this.ttsService,
  });

  final AppState appState;
  final TtsService? ttsService;

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  late final TtsService _ttsService;
  late final bool _ownsTts;
  String _tab = 'All';

  static const List<String> _tabs = <String>[
    'All',
    'Conversations',
    'Vocabulary',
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

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final progress = widget.appState.progress;
        final savedCalls = LearningContent.phoneScenarios
            .where((s) => progress.bookmarkedCallIds.contains(s.id))
            .toList();
        final savedSpeaking = LearningContent.speakingTopics
            .where((t) => progress.bookmarkedSpeakingIds.contains(t.id))
            .toList();
        final savedWords = LearningContent.vocabulary
            .where((w) => progress.savedWordIds.contains(w.id))
            .toList();

        final convCount = savedCalls.length + savedSpeaking.length;
        final showConversations = _tab == 'All' || _tab == 'Conversations';
        final showVocabulary = _tab == 'All' || _tab == 'Vocabulary';
        final isEmptyForFilter = (showConversations ? convCount : 0) +
                (showVocabulary ? savedWords.length : 0) ==
            0;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Bookmarks',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
            children: [
              GradientCard(
                gradient: AppTheme.sunsetGradient,
                shadowColor: AppTheme.accentCoral,
                borderRadius: 24,
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    const IconBadge(
                      icon: Icons.bookmarks_rounded,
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
                            'Saved Favorites',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '$convCount conversations · ${savedWords.length} vocabulary words',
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
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _tabs.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final tab = _tabs[index];
                    return FilterChip(
                      label: Text(tab),
                      selected: _tab == tab,
                      onSelected: (_) => setState(() => _tab = tab),
                    );
                  },
                ),
              ),
              const SizedBox(height: 18),
              if (isEmptyForFilter)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Icon(
                          Icons.bookmark_border_rounded,
                          size: 40,
                          color: scheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'No bookmarks yet',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tap the bookmark icon on any telephone scenario, speaking topic, or vocabulary word to save it here.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              if (showConversations && savedCalls.isNotEmpty) ...[
                const SectionHeader(title: 'Favorite Phone Calls'),
                const SizedBox(height: 8),
                ...savedCalls.map((PhoneScenario scenario) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => AiPhoneRoleplayScreen(
                              scenario: scenario,
                              appState: widget.appState,
                            ),
                          ),
                        ),
                        leading: const IconBadge(
                          icon: Icons.phone_in_talk_rounded,
                          color: AppTheme.irisViolet,
                          size: 44,
                          iconSize: 21,
                          radius: 13,
                        ),
                        title: Text(
                          scenario.title,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        subtitle: Text(
                          '${scenario.category} · ${scenario.difficulty} · ${scenario.callerName}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        trailing: IconButton(
                          tooltip: 'Remove bookmark',
                          icon: Icon(
                            Icons.bookmark_rounded,
                            color: scheme.secondary,
                          ),
                          onPressed: () =>
                              widget.appState.toggleBookmarkedCall(scenario.id),
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 12),
              ],
              if (showConversations && savedSpeaking.isNotEmpty) ...[
                const SectionHeader(title: 'Favorite Speaking Topics'),
                const SizedBox(height: 8),
                ...savedSpeaking.map((SpeakingTopic topic) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => SpeakingSessionScreen(
                              topic: topic,
                              appState: widget.appState,
                            ),
                          ),
                        ),
                        leading: const IconBadge(
                          icon: Icons.record_voice_over_rounded,
                          color: AppTheme.accentCoral,
                          size: 44,
                          iconSize: 21,
                          radius: 13,
                        ),
                        title: Text(
                          topic.title,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        subtitle: Text(
                          '${topic.difficulty} · ${topic.cefr} · ${topic.situation}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        trailing: IconButton(
                          tooltip: 'Remove bookmark',
                          icon: Icon(
                            Icons.bookmark_rounded,
                            color: scheme.secondary,
                          ),
                          onPressed: () =>
                              widget.appState.toggleBookmarkedSpeaking(topic.id),
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 12),
              ],
              if (showVocabulary && savedWords.isNotEmpty) ...[
                const SectionHeader(title: 'Saved Vocabulary'),
                const SizedBox(height: 8),
                ...savedWords.map((VocabWord word) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        word.word,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                                fontWeight: FontWeight.w800),
                                      ),
                                      Text(
                                        '${word.phonetic} · ${word.partOfSpeech}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: scheme.primary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Remove bookmark',
                                  icon: Icon(
                                    Icons.bookmark_rounded,
                                    color: scheme.secondary,
                                  ),
                                  onPressed: () =>
                                      widget.appState.toggleSavedWord(word.id),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(word.definition),
                            const SizedBox(height: 10),
                            TtsControlBar(
                              ttsService: _ttsService,
                              text: '${word.word}. ${word.definition}',
                              playbackId: 'bookmark_word_${word.id}',
                              label: 'Listen',
                              showSpeedToggle: false,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ],
          ),
        );
      },
    );
  }
}

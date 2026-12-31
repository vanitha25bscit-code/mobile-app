import 'package:material_ui/material_ui.dart';

import '../data/learning_content.dart';
import '../models/learning_models.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/gradient_card.dart';
import '../widgets/icon_badge.dart';
import 'ai_phone_roleplay_screen.dart';
import 'phone_call_screen.dart';

class PhonePracticeScreen extends StatefulWidget {
  const PhonePracticeScreen({
    super.key,
    required this.appState,
    this.initialDifficulty = 'All',
    this.initialCategory = 'All',
  });

  final AppState appState;
  final String initialDifficulty;
  final String initialCategory;

  @override
  State<PhonePracticeScreen> createState() => _PhonePracticeScreenState();
}

class _PhonePracticeScreenState extends State<PhonePracticeScreen> {
  late String _selectedDifficulty;
  late String _selectedCategory;
  bool _liveRoleplayMode = true;

  static const List<String> _filters = <String>[
    'All',
    ...CallDifficulty.all,
  ];

  static const List<String> _categoryFilters = <String>[
    'All',
    ...CallCategory.all,
    'Saved',
  ];

  @override
  void initState() {
    super.initState();
    _selectedDifficulty = widget.initialDifficulty;
    _selectedCategory = widget.initialCategory;
  }

  Color _difficultyColor(String difficulty) {
    switch (difficulty) {
      case CallDifficulty.beginner:
        return AppTheme.successGreen;
      case CallDifficulty.intermediate:
        return AppTheme.primarySeed;
      case CallDifficulty.advanced:
        return AppTheme.irisViolet;
      default:
        return AppTheme.primarySeed;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final completed = widget.appState.progress.completedCallIds;
    final bookmarked = widget.appState.progress.bookmarkedCallIds;
    final total = LearningContent.phoneScenarios.length;
    final scenarios = LearningContent.phoneScenarios.where((s) {
      final matchesDiff =
          _selectedDifficulty == 'All' || s.difficulty == _selectedDifficulty;
      final matchesCat = _selectedCategory == 'All' ||
          (_selectedCategory == 'Saved'
              ? bookmarked.contains(s.id)
              : s.category == _selectedCategory);
      return matchesDiff && matchesCat;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Telephone Practice',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          GradientCard(
            gradient: AppTheme.emeraldGradient,
            shadowColor: AppTheme.successGreen,
            padding: const EdgeInsets.all(18),
            borderRadius: 24,
            child: Row(
              children: [
                const IconBadge(
                  icon: Icons.phone_in_talk_rounded,
                  gradient: LinearGradient(
                    colors: <Color>[Color(0x44FFFFFF), Color(0x22FFFFFF)],
                  ),
                  size: 50,
                  iconSize: 26,
                  radius: 15,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Real-World Phone Calls',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${completed.length} of $total scenarios completed · Personal, Educational & Professional',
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
          SegmentedButton<bool>(
            segments: const <ButtonSegment<bool>>[
              ButtonSegment<bool>(
                value: true,
                icon: Icon(Icons.graphic_eq_rounded),
                label: Text('Live AI Role-Play'),
              ),
              ButtonSegment<bool>(
                value: false,
                icon: Icon(Icons.checklist_rounded),
                label: Text('Guided Call'),
              ),
            ],
            selected: <bool>{_liveRoleplayMode},
            onSelectionChanged: (sel) {
              if (sel.isNotEmpty) {
                setState(() => _liveRoleplayMode = sel.first);
              }
            },
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final diff = _filters[index];
                final count = diff == 'All'
                    ? total
                    : LearningContent.phoneScenarios
                        .where((s) => s.difficulty == diff)
                        .length;
                return FilterChip(
                  label: Text('$diff ($count)'),
                  selected: _selectedDifficulty == diff,
                  onSelected: (_) => setState(() => _selectedDifficulty = diff),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _categoryFilters.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = _categoryFilters[index];
                final count = cat == 'All'
                    ? total
                    : (cat == 'Saved'
                        ? bookmarked.length
                        : LearningContent.phoneScenarios
                            .where((s) => s.category == cat)
                            .length);
                return ChoiceChip(
                  label: Text(cat == 'All' ? 'All Contexts ($count)' : '$cat ($count)'),
                  selected: _selectedCategory == cat,
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          ...scenarios.map((scenario) {
            final isDone = completed.contains(scenario.id);
            final isSaved = bookmarked.contains(scenario.id);
            final accent = _difficultyColor(scenario.difficulty);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => _liveRoleplayMode
                            ? AiPhoneRoleplayScreen(
                                scenario: scenario,
                                appState: widget.appState,
                              )
                            : PhoneCallScreen(
                                scenario: scenario,
                                appState: widget.appState,
                              ),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        IconBadge(
                          icon: isDone
                              ? Icons.check_circle_rounded
                              : Icons.call_rounded,
                          color: accent,
                          size: 48,
                          iconSize: 23,
                          radius: 15,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: accent.withValues(alpha: 0.13),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '${scenario.difficulty} · ${scenario.cefr}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: accent,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: scheme.surfaceContainerHighest.withValues(alpha: 0.65),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      scenario.category,
                                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${scenario.durationMinutes} min · +${scenario.xpReward} XP',
                                    style: Theme.of(context).textTheme.labelSmall,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                scenario.title,
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                scenario.subtitle,
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      height: 1.38,
                                    ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'With ${scenario.callerName} (${scenario.callerRole})',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: scheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          tooltip: isSaved ? 'Remove bookmark' : 'Bookmark call',
                          onPressed: () async {
                            await widget.appState
                                .toggleBookmarkedCall(scenario.id);
                            if (mounted) setState(() {});
                          },
                          icon: Icon(
                            isSaved
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_outline_rounded,
                            color: isSaved
                                ? scheme.secondary
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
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

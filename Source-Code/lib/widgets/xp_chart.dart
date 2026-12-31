import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

class XpChart extends StatelessWidget {
  const XpChart({
    super.key,
    required this.entries,
    required this.goal,
  });

  final List<MapEntry<String, int>> entries;
  final int goal;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final maxValue = entries.fold<int>(
      math.max(goal, 20),
      (prev, entry) => math.max(prev, entry.value),
    );

    return SizedBox(
      height: 152,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List<Widget>.generate(entries.length, (index) {
          final entry = entries[index];
          final factor = maxValue == 0
              ? 0.08
              : (entry.value / maxValue).clamp(0.08, 1.0);
          final isToday = index == entries.length - 1;
          final hitGoal = entry.value >= goal && goal > 0;
          final barColor = hitGoal
              ? scheme.tertiary
              : (isToday ? scheme.primary : scheme.primary.withValues(alpha: 0.45));

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    entry.value > 0 ? '${entry.value}' : '·',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: isToday ? scheme.primary : scheme.onSurfaceVariant,
                          fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: FractionallySizedBox(
                        heightFactor: factor,
                        widthFactor: 0.72,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: entry.value > 0
                                ? barColor
                                : scheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    entry.key,
                    maxLines: 1,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                          color: isToday ? scheme.onSurface : scheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

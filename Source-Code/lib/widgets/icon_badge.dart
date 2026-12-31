import 'package:material_ui/material_ui.dart';

/// Modern rounded icon badge supporting solid tint or gradient fill.
class IconBadge extends StatelessWidget {
  const IconBadge({
    super.key,
    required this.icon,
    this.color,
    this.gradient,
    this.iconColor,
    this.size = 44,
    this.iconSize = 22,
    this.radius = 14,
  });

  final IconData icon;
  final Color? color;
  final Gradient? gradient;
  final Color? iconColor;
  final double size;
  final double iconSize;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tint = color ?? scheme.primary;
    final usesGradient = gradient != null;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: gradient ??
            LinearGradient(
              colors: <Color>[
                tint.withValues(alpha: 0.22),
                tint.withValues(alpha: 0.09),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: usesGradient
              ? Colors.white.withValues(alpha: 0.28)
              : tint.withValues(alpha: 0.22),
        ),
      ),
      child: Icon(
        icon,
        size: iconSize,
        color: iconColor ?? (usesGradient ? Colors.white : tint),
      ),
    );
  }
}

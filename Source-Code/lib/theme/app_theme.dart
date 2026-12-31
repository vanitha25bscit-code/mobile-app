import 'package:material_ui/material_ui.dart';

/// CalloraLang modern Material 3 design system: colours, gradients, icons,
/// cards, and clean typography for both light and dark modes.
abstract final class AppTheme {
  // Brand & semantic accent colours
  static const Color primarySeed = Color(0xFF3B5BDB);
  static const Color primaryLight = Color(0xFF5C7CFA);
  static const Color irisViolet = Color(0xFF7048E8);
  static const Color accentCoral = Color(0xFFF06449);
  static const Color successGreen = Color(0xFF12B886);
  static const Color tealAccent = Color(0xFF0CA678);
  static const Color warmAmber = Color(0xFFF59F00);
  static const Color skyCyan = Color(0xFF1098AD);

  // Reusable signature gradients
  static const LinearGradient heroGradient = LinearGradient(
    colors: <Color>[Color(0xFF3B5BDB), Color(0xFF5F3DC4), Color(0xFF12B886)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient indigoGradient = LinearGradient(
    colors: <Color>[Color(0xFF3B5BDB), Color(0xFF5C7CFA)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient violetGradient = LinearGradient(
    colors: <Color>[Color(0xFF4C6EF5), Color(0xFF7048E8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient sunsetGradient = LinearGradient(
    colors: <Color>[Color(0xFFF06449), Color(0xFFF59F00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient emeraldGradient = LinearGradient(
    colors: <Color>[Color(0xFF0CA678), Color(0xFF12B886)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient oceanGradient = LinearGradient(
    colors: <Color>[Color(0xFF1098AD), Color(0xFF3B5BDB)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static TextTheme _buildTextTheme(ColorScheme scheme) {
    final base = Typography.material2021().black.apply(
          bodyColor: scheme.onSurface,
          displayColor: scheme.onSurface,
        );
    return base.copyWith(
      displaySmall: base.displaySmall?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.9,
        height: 1.12,
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.6,
        height: 1.18,
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.45,
        height: 1.22,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
        height: 1.25,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.15,
        height: 1.3,
      ),
      titleSmall: base.titleSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.05,
        height: 1.3,
      ),
      bodyLarge: base.bodyLarge?.copyWith(
        height: 1.48,
        letterSpacing: 0.05,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        height: 1.45,
        letterSpacing: 0.08,
      ),
      bodySmall: base.bodySmall?.copyWith(
        height: 1.38,
        color: scheme.onSurfaceVariant,
      ),
      labelLarge: base.labelLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
      ),
      labelSmall: base.labelSmall?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
        color: scheme.onSurfaceVariant,
      ),
    );
  }

  static ThemeData _buildTheme({
    required Brightness brightness,
    required Color scaffoldBg,
    required Color cardBg,
    required Color navBg,
    required double borderAlpha,
    required Color secondary,
    required Color tertiary,
  }) {
    final scheme = ColorScheme.fromSeed(
      seedColor: primarySeed,
      brightness: brightness,
      secondary: secondary,
      tertiary: tertiary,
    );

    final textTheme = _buildTextTheme(scheme);
    final rounded16 = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: scaffoldBg,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: cardBg,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.all(Radius.circular(22)),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: borderAlpha)),
        ),
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: rounded16,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.1),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: rounded16,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.85)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, letterSpacing: 0.1),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: navBg,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 0,
        height: 72,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11.5,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            letterSpacing: 0.1,
            color: isSelected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardBg,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          borderSide: BorderSide(color: scheme.outlineVariant.withValues(alpha: borderAlpha)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          borderSide: BorderSide(color: scheme.outlineVariant.withValues(alpha: borderAlpha)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(16)),
          borderSide: BorderSide(color: scheme.primary, width: 1.8),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: borderAlpha)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  static ThemeData get light => _buildTheme(
        brightness: Brightness.light,
        scaffoldBg: const Color(0xFFF4F6FB),
        cardBg: Colors.white,
        navBg: Colors.white,
        borderAlpha: 0.55,
        secondary: accentCoral,
        tertiary: successGreen,
      );

  static ThemeData get dark => _buildTheme(
        brightness: Brightness.dark,
        scaffoldBg: const Color(0xFF0A0F1D),
        cardBg: const Color(0xFF121A2E),
        navBg: const Color(0xFF0E1526),
        borderAlpha: 0.32,
        secondary: const Color(0xFFFF876B),
        tertiary: const Color(0xFF38D9A9),
      );
}

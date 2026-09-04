import 'package:flutter/material.dart';

/// Dunkles Football-Theme (Material 3): Rasengrün als Basis,
/// Amber als Trophy-/Highlight-Akzent auf tiefem Stadion-Nachtblau.
abstract final class AppTheme {
  /// Gridiron-Grün — Primärfarbe und Seed des Farbschemas.
  static const Color turfGreen = Color(0xFF1F7A3D);

  /// Trophy-Amber — Akzent für Ranglisten, Titel und Highlights.
  static const Color trophyAmber = Color(0xFFFFB300);

  /// Stadion-Nachtblau — Hintergrund abseits der Material-Surfaces.
  static const Color midnightField = Color(0xFF0C1116);

  /// Penalty-Rot — Fehler und Negativ-Akzente.
  static const Color penaltyRed = Color(0xFFD84343);

  static ColorScheme get _darkScheme => ColorScheme.fromSeed(
        seedColor: turfGreen,
        brightness: Brightness.dark,
      ).copyWith(
        secondary: trophyAmber,
        onSecondary: Colors.black,
        tertiary: trophyAmber,
        error: penaltyRed,
        surface: const Color(0xFF141B21),
      );

  static ThemeData get dark => _build(_darkScheme, midnightField);

  /// Bleibt für Kontraste/Previews erhalten; die App läuft laut Brief
  /// grundsätzlich im dunklen Theme.
  static ThemeData get light => _build(
        ColorScheme.fromSeed(
          seedColor: turfGreen,
          brightness: Brightness.light,
        ).copyWith(secondary: trophyAmber, error: penaltyRed),
        null,
      );

  static ThemeData _build(ColorScheme colorScheme, Color? scaffoldBackground) {
    return ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true,
      scaffoldBackgroundColor: scaffoldBackground,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        backgroundColor: scaffoldBackground ?? colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        titleTextStyle: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        iconColor: colorScheme.primary,
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        space: 1,
        thickness: 1,
      ),
    );
  }
}

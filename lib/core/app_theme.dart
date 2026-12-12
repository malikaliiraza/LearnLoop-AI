import 'package:flutter/material.dart';

/// Design tokens for LearnLoop AI.
///
/// Direction: an exercise book at a study desk. Surfaces are a warm paper
/// ramp, chrome stays quiet, and one deep teal ink accent marks the primary
/// action and the question card. Semantic colours (correct, wrong, due for
/// review) only appear where they mean something. No gradients, no glow.
class AppTheme {
  AppTheme._();

  // Warm neutral ramp (paper).
  static const Color background = Color(0xFFE9E1CF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color raised = Color(0xFFDCD0B6);
  static const Color textPrimary = Color(0xFF1F1B16);
  static const Color textSecondary = Color(0xFF5E554A);
  static const Color textMuted = Color(0xFF71685C);

  /// Visible warm border so cards read against the paper background.
  static const Color hairline = Color(0xFFC2B193);

  // One accent: deep teal ink. White text on it passes 4.5:1 contrast.
  static const Color accent = Color(0xFF14665A);
  static const Color onAccent = Color(0xFFFFFFFF);

  // Semantic colours, toned to sit inside the ramp.
  static const Color reviewAmber = Color(0xFFB45309);
  static const Color correctGreen = Color(0xFF15803D);
  static const Color wrongRed = Color(0xFFB91C1C);

  // Radius by size: controls 8, option rows 12, cards 16.
  static const double radiusControl = 8;
  static const double radiusOption = 12;
  static const double radiusCard = 16;

  /// Tabular figures for scores and counts so numbers align.
  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  static ThemeData light() {
    const colorScheme = ColorScheme.light(
      primary: accent,
      onPrimary: onAccent,
      surface: surface,
      onSurface: textPrimary,
      onSurfaceVariant: textSecondary,
      outline: hairline,
      error: wrongRed,
    );

    const textTheme = TextTheme(
      headlineSmall: TextStyle(
        fontSize: 24,
        height: 1.25,
        fontWeight: FontWeight.w500,
        color: textPrimary,
      ),
      titleLarge: TextStyle(
        fontSize: 20,
        height: 1.4,
        fontWeight: FontWeight.w500,
        color: textPrimary,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        height: 1.5,
        fontWeight: FontWeight.w500,
        color: textPrimary,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        height: 1.5,
        fontWeight: FontWeight.w400,
        color: textPrimary,
      ),
      bodyMedium: TextStyle(
        fontSize: 15,
        height: 1.47,
        fontWeight: FontWeight.w400,
        color: textPrimary,
      ),
      bodySmall: TextStyle(
        fontSize: 13,
        height: 1.54,
        fontWeight: FontWeight.w400,
        color: textSecondary,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        height: 1.43,
        fontWeight: FontWeight.w500,
        color: textPrimary,
      ),
    );

    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radiusControl),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      textTheme: textTheme,
      iconTheme: const IconThemeData(size: 20, color: textSecondary),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF0F4F45),
        foregroundColor: onAccent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 18,
          height: 1.33,
          fontWeight: FontWeight.w500,
          color: onAccent,
        ),
        iconTheme: IconThemeData(size: 20, color: onAccent),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusCard),
          side: const BorderSide(color: hairline, width: 1.2),
        ),
      ),
      dividerTheme: const DividerThemeData(color: hairline, thickness: 1),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: onAccent,
          elevation: 0,
          minimumSize: const Size(0, 44),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          shape: controlShape,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          minimumSize: const Size(0, 44),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          side: const BorderSide(color: hairline, width: 1.2),
          shape: controlShape,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accent,
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          shape: controlShape,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        labelStyle: const TextStyle(color: textSecondary),
        hintStyle: const TextStyle(color: textMuted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusControl),
          borderSide: const BorderSide(color: hairline, width: 1.2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusControl),
          borderSide: const BorderSide(color: hairline, width: 1.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusControl),
          borderSide: const BorderSide(color: accent, width: 1.5),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: surface,
        selectedItemColor: accent,
        unselectedItemColor: textMuted,
        elevation: 0,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: accent,
        linearTrackColor: raised,
      ),
      listTileTheme: const ListTileThemeData(
        iconColor: textSecondary,
        titleTextStyle: TextStyle(
          fontSize: 16,
          height: 1.5,
          fontWeight: FontWeight.w500,
          color: textPrimary,
        ),
        subtitleTextStyle: TextStyle(
          fontSize: 13,
          height: 1.54,
          fontWeight: FontWeight.w400,
          color: textMuted,
          fontFeatures: tabular,
        ),
      ),
    );
  }
}

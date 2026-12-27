import 'package:flutter/material.dart';

/// Midnight quiz-show inspired dark theme palette and Material 3 configuration.
class AppColors {
  AppColors._();

  static const Color background = Color(0xFF0B1221);
  static const Color surface = Color(0xFF141F36);
  static const Color surfaceElevated = Color(0xFF1B2945);
  static const Color border = Color(0xFF263554);

  static const Color gold = Color(0xFFF5B731);
  static const Color goldSoft = Color(0x33F5B731);

  static const Color correct = Color(0xFF22C55E);
  static const Color correctSoft = Color(0x2E22C55E);

  static const Color wrong = Color(0xFFEF4444);
  static const Color wrongSoft = Color(0x2EEF4444);

  static const Color warning = Color(0xFFF97316);
  static const Color warningSoft = Color(0x2EF97316);

  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);
}

class AppTheme {
  AppTheme._();

  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.gold,
      brightness: Brightness.dark,
      surface: AppColors.surface,
      primary: AppColors.gold,
      onPrimary: const Color(0xFF1A1404),
      secondary: const Color(0xFF38BDF8),
      error: AppColors.wrong,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: true,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.gold,
          foregroundColor: const Color(0xFF1A1404),
          disabledBackgroundColor: AppColors.surfaceElevated.withValues(alpha: 0.6),
          disabledForegroundColor: AppColors.textMuted,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          disabledForegroundColor: AppColors.textMuted,
          side: const BorderSide(color: AppColors.border, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}

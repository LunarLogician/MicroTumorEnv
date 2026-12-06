import 'package:flutter/material.dart';

/// Scientific pathology & H&E TME analyzer color tokens (Neutral Instrument Graphite + H&E Stain Accents).
class AppPalette {
  static const canvas = Color(0xFF14171C);
  static const sidebar = Color(0xFF0F1115);
  static const surface = Color(0xFF1A1E25);
  static const surfaceElevated = Color(0xFF21262F);
  static const border = Color(0xFF2B313C);
  static const borderStrong = Color(0xFF3A4250);

  // H&E stain-inspired scientific accents (Hematoxylin & Eosin)
  static const primary = Color(0xFF7B68EE); // Hematoxylin violet-blue
  static const primaryLight = Color(0xFF9D8FF5);
  static const secondary = Color(0xFFD65A8F); // Eosin rose

  static const success = Color(0xFF3FB984);
  static const warning = Color(0xFFE0A43A);
  static const danger = Color(0xFFE05D6F);
  static const info = Color(0xFF569CD6);

  static const textPrimary = Color(0xFFECEEF2);
  static const textSecondary = Color(0xFFA0A8B7);
  static const textMuted = Color(0xFF6B7383);
}

class AppTheme {
  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppPalette.canvas,
      colorScheme: const ColorScheme.dark(
        primary: AppPalette.primary,
        secondary: AppPalette.secondary,
        surface: AppPalette.surface,
        error: AppPalette.danger,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppPalette.textPrimary,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppPalette.sidebar,
        foregroundColor: AppPalette.textPrimary,
        elevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: AppPalette.textPrimary,
          fontSize: 15.5,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.1,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppPalette.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: const BorderSide(color: AppPalette.border),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppPalette.border,
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppPalette.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          textStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppPalette.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          textStyle: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppPalette.textPrimary,
          backgroundColor: AppPalette.surfaceElevated,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          side: const BorderSide(color: AppPalette.borderStrong),
          textStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppPalette.surfaceElevated,
        selectedColor: AppPalette.primary.withValues(alpha: 0.2),
        side: const BorderSide(color: AppPalette.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
        ),
        labelStyle: const TextStyle(
          fontSize: 11.5,
          color: AppPalette.textPrimary,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppPalette.surfaceElevated,
        contentTextStyle: const TextStyle(color: AppPalette.textPrimary),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: const BorderSide(color: AppPalette.borderStrong),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppPalette.sidebar,
        labelStyle:
            const TextStyle(color: AppPalette.textSecondary, fontSize: 13.5),
        hintStyle: const TextStyle(color: AppPalette.textMuted, fontSize: 13.5),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: AppPalette.borderStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: AppPalette.borderStrong),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: AppPalette.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(6),
          borderSide: const BorderSide(color: AppPalette.danger),
        ),
      ),
      dataTableTheme: DataTableThemeData(
        headingRowHeight: 40,
        dataRowMinHeight: 44,
        dataRowMaxHeight: 52,
        headingRowColor: WidgetStateProperty.all(AppPalette.surfaceElevated),
        dataRowColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered)) {
            return AppPalette.surfaceElevated.withValues(alpha: 0.7);
          }
          return Colors.transparent;
        }),
        headingTextStyle: const TextStyle(
          color: AppPalette.textMuted,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
        ),
        dataTextStyle: const TextStyle(
          color: AppPalette.textPrimary,
          fontSize: 13,
        ),
        dividerThickness: 1,
      ),
    );
  }
}

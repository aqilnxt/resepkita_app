import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Tema terang & gelap: Poppins + token dari design system.
class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme => _build(Brightness.light, AppColors.light);
  static ThemeData get darkTheme => _build(Brightness.dark, AppColors.dark);

  // Skala teks = text styles di FigCraft (Display, Headline, Title, Subtitle, Body, ...)
  static TextTheme _textTheme(Color primary, Color secondary) => TextTheme(
    displaySmall: TextStyle(
      fontSize: 28,
      height: 36 / 28,
      fontWeight: FontWeight.w700,
      color: primary,
    ),
    headlineSmall: TextStyle(
      fontSize: 24,
      height: 32 / 24,
      fontWeight: FontWeight.w700,
      color: primary,
    ),
    titleLarge: TextStyle(
      fontSize: 19,
      height: 26 / 19,
      fontWeight: FontWeight.w700,
      color: primary,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      height: 22 / 16,
      fontWeight: FontWeight.w600,
      color: primary,
    ),
    bodyLarge: TextStyle(fontSize: 15, height: 22 / 15, color: primary),
    bodyMedium: TextStyle(fontSize: 13, height: 20 / 13, color: secondary),
    labelLarge: TextStyle(
      fontSize: 16,
      height: 22 / 16,
      fontWeight: FontWeight.w600,
      color: primary,
    ),
    labelMedium: TextStyle(
      fontSize: 13,
      height: 18 / 13,
      fontWeight: FontWeight.w600,
      color: primary,
    ),
    labelSmall: TextStyle(
      fontSize: 11,
      height: 16 / 11,
      fontWeight: FontWeight.w600,
      color: primary,
    ),
  );

  static ThemeData _build(Brightness brightness, AppTokens t) {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: brightness,
      primary: AppColors.primary,
      onPrimary: AppColors.onPrimary,
      surface: t.background,
      onSurface: t.textPrimary,
      onSurfaceVariant: t.textMuted,
      error: t.error,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: 'Poppins',
      colorScheme: scheme,
      extensions: [t],
      scaffoldBackgroundColor: t.background,
      textTheme: _textTheme(t.textPrimary, t.textSecondary),
      appBarTheme: AppBarTheme(
        backgroundColor: t.background,
        foregroundColor: t.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: 'Poppins',
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: t.textPrimary,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: t.field,
        hintStyle: TextStyle(color: t.textMuted, fontSize: 15),
        prefixIconColor: t.textMuted,
        suffixIconColor: t.textMuted,
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 17),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: t.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          borderSide: BorderSide(color: t.error, width: 2),
        ),
        errorStyle: TextStyle(color: t.error, fontSize: 13),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: t.textPrimary,
        selectionColor: AppColors.primary.withAlpha(110),
        selectionHandleColor: AppColors.primary,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: AppColors.primary),
      snackBarTheme: SnackBarThemeData(backgroundColor: t.textPrimary),
      dividerTheme: DividerThemeData(color: t.line, thickness: 1, space: 1),
    );
  }
}

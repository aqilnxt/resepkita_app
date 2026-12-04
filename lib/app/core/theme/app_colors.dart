import 'package:flutter/material.dart';

/// Token warna dari design system FigCraft (koleksi "Warna", mode Terang & Gelap).
/// Nama mengikuti variabel di tokens.json, misal brand/primary -> primary.
class AppColors {
  AppColors._();

  // Sama di kedua mode
  static const Color primary = Color(0xFFFFC529);
  static const Color onPrimary = Color(0xFF1D1D1F);

  // Latar snackbar (teks putih di atasnya, kontras >= 4.5:1 di kedua tema)
  static const Color success = Color(0xFF1E7B47);
  static const Color danger = Color(0xFFC5221F);

  static const AppTokens light = AppTokens(
    primarySoft: Color(0xFFFFF4D1),
    background: Color(0xFFFFFFFF),
    field: Color(0xFFF4F4F5),
    line: Color(0xFFE8E8EB),
    skeleton: Color(0xFFECECEF),
    scrim: Color(0x66000000),
    textPrimary: Color(0xFF1D1D1F),
    textSecondary: Color(0xFF4A4A4F),
    textMuted: Color(0xFF6E6E73),
    unchecked: Color(0xFFC7C7CC),
    error: Color(0xFFC5221F),
    errorSoft: Color(0xFFFDECEA),
  );

  static const AppTokens dark = AppTokens(
    primarySoft: Color(0xFF3A3018),
    background: Color(0xFF141416),
    field: Color(0xFF232326),
    line: Color(0xFF34343A),
    skeleton: Color(0xFF2A2A2F),
    scrim: Color(0x99000000),
    textPrimary: Color(0xFFF5F5F7),
    textSecondary: Color(0xFFC7C7CC),
    textMuted: Color(0xFFA1A1A6),
    unchecked: Color(0xFF5A5A60),
    error: Color(0xFFFF7A70),
    errorSoft: Color(0xFF3D2220),
  );
}

/// Warna yang berganti mengikuti tema, diambil lewat `context.tokens`.
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.primarySoft,
    required this.background,
    required this.field,
    required this.line,
    required this.skeleton,
    required this.scrim,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.unchecked,
    required this.error,
    required this.errorSoft,
  });

  final Color primarySoft;
  final Color background;
  final Color field;
  final Color line;
  final Color skeleton;
  final Color scrim;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color unchecked;
  final Color error;
  final Color errorSoft;

  @override
  AppTokens copyWith() => this;

  @override
  AppTokens lerp(ThemeExtension<AppTokens>? other, double t) {
    if (other is! AppTokens) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppTokens(
      primarySoft: l(primarySoft, other.primarySoft),
      background: l(background, other.background),
      field: l(field, other.field),
      line: l(line, other.line),
      skeleton: l(skeleton, other.skeleton),
      scrim: l(scrim, other.scrim),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      textMuted: l(textMuted, other.textMuted),
      unchecked: l(unchecked, other.unchecked),
      error: l(error, other.error),
      errorSoft: l(errorSoft, other.errorSoft),
    );
  }
}

extension AppTokensX on BuildContext {
  AppTokens get tokens => Theme.of(this).extension<AppTokens>()!;
}

/// Radius & jarak dari koleksi "Ukuran".
class AppRadius {
  AppRadius._();
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 22;
  static const double xl = 28;
}

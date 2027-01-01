import 'package:flutter/material.dart';

/// Type scale that adapts the font family to the language: Cairo for Arabic,
/// Outfit for English headings and Inter for English body text.
///
/// The fonts are bundled, so text renders correctly without a connection.
abstract final class AppTypography {
  static const String arabicFont = 'Cairo';
  static const String headingFont = 'Outfit';
  static const String bodyFont = 'Inter';

  static TextStyle _style(
    bool isArabic,
    Color color, {
    required double size,
    required FontWeight weight,
    required bool heading,
    double letterSpacing = 0,
  }) => TextStyle(
    fontFamily: isArabic ? arabicFont : (heading ? headingFont : bodyFont),
    fontFamilyFallback: [isArabic ? bodyFont : arabicFont],
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: isArabic ? 1.3 : null,
    // Spacing would break the joins between Arabic letters.
    letterSpacing: isArabic ? null : letterSpacing,
  );

  /// Large BMI number.
  static TextStyle displayLarge(bool isArabic, Color color) => _style(
    isArabic,
    color,
    size: 100,
    weight: FontWeight.bold,
    heading: true,
  );

  /// Height, weight and age values.
  static TextStyle displayMedium(bool isArabic, Color color) =>
      _style(isArabic, color, size: 50, weight: FontWeight.bold, heading: true);

  static TextStyle headlineLarge(bool isArabic, Color color) => _style(
    isArabic,
    color,
    size: 32,
    weight: FontWeight.w700,
    heading: true,
    letterSpacing: 2,
  );

  static TextStyle headlineMedium(bool isArabic, Color color) => _style(
    isArabic,
    color,
    size: 27,
    weight: FontWeight.bold,
    heading: true,
    letterSpacing: 2,
  );

  static TextStyle titleLarge(bool isArabic, Color color) => _style(
    isArabic,
    color,
    size: 22,
    weight: FontWeight.w600,
    heading: false,
  );

  static TextStyle bodyLarge(bool isArabic, Color color) => _style(
    isArabic,
    color,
    size: 18,
    weight: FontWeight.normal,
    heading: false,
    letterSpacing: 0.5,
  );

  static TextStyle bodyMedium(bool isArabic, Color color) => _style(
    isArabic,
    color,
    size: 16,
    weight: FontWeight.normal,
    heading: false,
    letterSpacing: 0.5,
  );

  static TextStyle labelLarge(bool isArabic, Color color) => _style(
    isArabic,
    color,
    size: 18,
    weight: FontWeight.w500,
    heading: false,
    letterSpacing: 0.5,
  );

  static TextStyle button(bool isArabic, Color color) => _style(
    isArabic,
    color,
    size: 25,
    weight: FontWeight.bold,
    heading: true,
    letterSpacing: 1.5,
  );
}

/// The type scale for the current language.
extension AppTypographyContext on BuildContext {
  bool get isArabic =>
      (Localizations.maybeLocaleOf(this)?.languageCode ?? 'en') == 'ar';
}

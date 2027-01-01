import 'package:flutter/material.dart';
import 'package:bmi_calculator/core/theme/app_colors.dart';
import 'package:bmi_calculator/features/bmi/domain/bmi_category.dart';

/// Colours that change with the theme. Read with `context.palette`.
///
/// Being a [ThemeExtension], it cross-fades when the theme changes.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.backgroundEnd,
    required this.surface,
    required this.surfaceVariant,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.glassStart,
    required this.glassEnd,
    required this.glassBorder,
    required this.shadowDark,
    required this.shadowLight,
    required this.underweight,
    required this.normal,
    required this.overweight,
    required this.obese,
  });

  final Color background;
  final Color backgroundEnd;
  final Color surface;
  final Color surfaceVariant;
  final Color textPrimary;
  final Color textSecondary;

  /// Accent readable as text on [background] and [surface].
  final Color accent;
  final Color glassStart;
  final Color glassEnd;
  final Color glassBorder;
  final Color shadowDark;
  final Color shadowLight;

  // Category colours readable as text
  final Color underweight;
  final Color normal;
  final Color overweight;
  final Color obese;

  static const AppPalette dark = AppPalette(
    background: DarkColors.background,
    backgroundEnd: DarkColors.backgroundEnd,
    surface: DarkColors.surface,
    surfaceVariant: DarkColors.surfaceVariant,
    textPrimary: DarkColors.textPrimary,
    textSecondary: DarkColors.textSecondary,
    accent: DarkColors.accent,
    glassStart: Color(0x20FFFFFF),
    glassEnd: Color(0x05FFFFFF),
    glassBorder: Color(0x33FFFFFF),
    shadowDark: Color(0x80000000),
    shadowLight: Color(0x14FFFFFF),
    underweight: DarkColors.underweight,
    normal: DarkColors.normal,
    overweight: DarkColors.overweight,
    obese: DarkColors.obese,
  );

  static const AppPalette light = AppPalette(
    background: LightColors.background,
    backgroundEnd: LightColors.backgroundEnd,
    surface: LightColors.surface,
    surfaceVariant: LightColors.surfaceVariant,
    textPrimary: LightColors.textPrimary,
    textSecondary: LightColors.textSecondary,
    accent: LightColors.accent,
    glassStart: Color(0xD9FFFFFF),
    glassEnd: Color(0x99FFFFFF),
    glassBorder: Color(0x33464B7A),
    shadowDark: Color(0x33515E8C),
    shadowLight: Color(0xFFFFFFFF),
    underweight: LightColors.underweight,
    normal: LightColors.normal,
    overweight: LightColors.overweight,
    obese: LightColors.obese,
  );

  /// Used when the system asks for high contrast.
  static const AppPalette highContrastDark = AppPalette(
    background: Color(0xFF000000),
    backgroundEnd: Color(0xFF000000),
    surface: Color(0xFF000000),
    surfaceVariant: Color(0xFF000000),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFFFFFFFF),
    accent: Color(0xFFFFB3C7),
    glassStart: Color(0xFF000000),
    glassEnd: Color(0xFF000000),
    glassBorder: Color(0xFFFFFFFF),
    shadowDark: Color(0x00000000),
    shadowLight: Color(0x00000000),
    underweight: Color(0xFF9BE0FF),
    normal: Color(0xFF6CFFAA),
    overweight: Color(0xFFFFC46B),
    obese: Color(0xFFFFB0AB),
  );

  static const AppPalette highContrastLight = AppPalette(
    background: Color(0xFFFFFFFF),
    backgroundEnd: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    surfaceVariant: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF000000),
    textSecondary: Color(0xFF000000),
    accent: Color(0xFF8A0030),
    glassStart: Color(0xFFFFFFFF),
    glassEnd: Color(0xFFFFFFFF),
    glassBorder: Color(0xFF000000),
    shadowDark: Color(0x00000000),
    shadowLight: Color(0x00000000),
    underweight: Color(0xFF004561),
    normal: Color(0xFF004D24),
    overweight: Color(0xFF633500),
    obese: Color(0xFF8C0009),
  );

  LinearGradient get backgroundGradient => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [background, backgroundEnd],
  );

  LinearGradient get glassGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [glassStart, glassEnd],
  );

  /// Category colour for text and thin lines.
  Color category(BMICategory category) => switch (category) {
    BMICategory.underweight => underweight,
    BMICategory.normal => normal,
    BMICategory.overweight => overweight,
    BMICategory.obese => obese,
  };

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      background: mix(background, other.background),
      backgroundEnd: mix(backgroundEnd, other.backgroundEnd),
      surface: mix(surface, other.surface),
      surfaceVariant: mix(surfaceVariant, other.surfaceVariant),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      accent: mix(accent, other.accent),
      glassStart: mix(glassStart, other.glassStart),
      glassEnd: mix(glassEnd, other.glassEnd),
      glassBorder: mix(glassBorder, other.glassBorder),
      shadowDark: mix(shadowDark, other.shadowDark),
      shadowLight: mix(shadowLight, other.shadowLight),
      underweight: mix(underweight, other.underweight),
      normal: mix(normal, other.normal),
      overweight: mix(overweight, other.overweight),
      obese: mix(obese, other.obese),
    );
  }
}

extension AppPaletteContext on BuildContext {
  /// The active palette. Falls back to the theme's brightness when the
  /// extension is missing, e.g. under a plain MaterialApp in a test.
  AppPalette get palette {
    final theme = Theme.of(this);
    return theme.extension<AppPalette>() ??
        (theme.brightness == Brightness.dark
            ? AppPalette.dark
            : AppPalette.light);
  }

  /// Whether looping and decorative motion should be switched off.
  bool get reduceMotion => MediaQuery.disableAnimationsOf(this);
}

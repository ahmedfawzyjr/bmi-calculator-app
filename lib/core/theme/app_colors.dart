import 'package:flutter/material.dart';

/// Accent colours shared by every theme.
abstract final class AppColors {
  static const Color hotPink = Color(0xFFEB1555);
  static const Color pinkLight = Color(0xFFFF4081);
  static const Color electricCyan = Color(0xFF00D9FF);
  static const Color neonGreen = Color(0xFF24D876);

  // Gender selection
  static const Color maleBlue = Color(0xFF24D8E0);
  static const Color maleDarkBlue = Color(0xFF2465E0);
  static const Color femalePink = hotPink;
  static const Color femalePurple = Color(0xFF8C24E0);

  /// Start of the male button gradient, dark enough for white text.
  static const Color maleButton = Color(0xFF0E7C86);

  // BMI categories, used for fills (gauge, bar, icons) in every theme
  static const Color underweight = Color(0xFF5AC8FA);
  static const Color normal = Color(0xFF24D876);
  static const Color overweight = Color(0xFFFF9500);
  static const Color obese = Color(0xFFFF3B30);

  static const Color errorRed = Color(0xFFFF3B30);

  /// Error surface dark enough for white text.
  static const Color errorSurface = Color(0xFFC62828);
}

/// Dark theme values.
abstract final class DarkColors {
  static const Color background = Color(0xFF0A0E21);
  static const Color backgroundEnd = Color(0xFF1D1E33);
  static const Color surface = Color(0xFF1D1E33);
  static const Color surfaceVariant = Color(0xFF111328);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA3A4AE);
  static const Color accent = Color(0xFFFF5C8A);
  static const Color underweight = AppColors.underweight;
  static const Color normal = AppColors.normal;
  static const Color overweight = AppColors.overweight;
  static const Color obese = Color(0xFFFF6B62);
}

/// Light theme values. Text accents are darkened to keep a 4.5:1 contrast.
abstract final class LightColors {
  static const Color background = Color(0xFFF0F4FF);
  static const Color backgroundEnd = Color(0xFFE0E8FF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFE8EDF8);
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF565766);
  static const Color accent = Color(0xFFC70D43);
  static const Color underweight = Color(0xFF00658F);
  static const Color normal = Color(0xFF0B6B38);
  static const Color overweight = Color(0xFF8F4E00);
  static const Color obese = Color(0xFFB3261E);
}

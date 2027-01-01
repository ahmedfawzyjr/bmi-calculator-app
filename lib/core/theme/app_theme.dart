import 'package:flutter/material.dart';
import 'package:bmi_calculator/core/theme/app_colors.dart';
import 'package:bmi_calculator/core/theme/app_palette.dart';
import 'package:bmi_calculator/core/theme/app_typography.dart';

export 'app_colors.dart';
export 'app_palette.dart';
export 'app_typography.dart';

abstract final class AppGradients {
  static const LinearGradient primaryButton = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD1104A), Color(0xFFE02460)],
  );

  static const LinearGradient maleButton = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.maleButton, AppColors.maleDarkBlue],
  );

  static const LinearGradient femaleButton = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFD1104A), AppColors.femalePurple],
  );
}

abstract final class AppAnimations {
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration normal = Duration(milliseconds: 350);
  static const Duration slow = Duration(milliseconds: 500);

  /// Cross-fade between themes.
  static const Duration theme = Duration(milliseconds: 400);

  /// Delay between items that appear one after the other.
  static const Duration stagger = Duration(milliseconds: 100);

  static const Curve defaultCurve = Curves.easeOutCubic;
}

abstract final class AppTheme {
  /// Widest the content grows on tablets and desktop browsers.
  static const double maxContentWidth = 640;

  static ThemeData dark({bool isArabic = false, bool highContrast = false}) =>
      _build(
        Brightness.dark,
        highContrast ? AppPalette.highContrastDark : AppPalette.dark,
        isArabic,
      );

  static ThemeData light({bool isArabic = false, bool highContrast = false}) =>
      _build(
        Brightness.light,
        highContrast ? AppPalette.highContrastLight : AppPalette.light,
        isArabic,
      );

  static ThemeData _build(
    Brightness brightness,
    AppPalette palette,
    bool isArabic,
  ) {
    final base = ThemeData(
      brightness: brightness,
      fontFamily: isArabic ? AppTypography.arabicFont : AppTypography.bodyFont,
      fontFamilyFallback: [
        isArabic ? AppTypography.bodyFont : AppTypography.arabicFont,
      ],
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.hotPink,
        brightness: brightness,
        primary: palette.accent,
        secondary: palette.underweight,
        surface: palette.surface,
        onSurface: palette.textPrimary,
        error: palette.obese,
      ),
    );
    return base.copyWith(
      scaffoldBackgroundColor: palette.background,
      extensions: [palette],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: AppTypography.titleLarge(isArabic, palette.textPrimary),
        iconTheme: IconThemeData(color: palette.textPrimary),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.surface,
        titleTextStyle: AppTypography.titleLarge(isArabic, palette.textPrimary),
        contentTextStyle: AppTypography.bodyMedium(
          isArabic,
          palette.textSecondary,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: palette.surface),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF2B2D4A),
        contentTextStyle: AppTypography.bodyMedium(
          isArabic,
          Colors.white,
        ).copyWith(fontWeight: FontWeight.bold),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      dividerTheme: DividerThemeData(color: palette.glassBorder, space: 24),
      textTheme: TextTheme(
        displayLarge: AppTypography.displayLarge(isArabic, palette.textPrimary),
        displayMedium: AppTypography.displayMedium(
          isArabic,
          palette.textPrimary,
        ),
        headlineLarge: AppTypography.headlineLarge(
          isArabic,
          palette.textPrimary,
        ),
        headlineMedium: AppTypography.headlineMedium(
          isArabic,
          palette.textPrimary,
        ),
        titleLarge: AppTypography.titleLarge(isArabic, palette.textPrimary),
        bodyLarge: AppTypography.bodyLarge(isArabic, palette.textPrimary),
        bodyMedium: AppTypography.bodyMedium(isArabic, palette.textSecondary),
        labelLarge: AppTypography.labelLarge(isArabic, palette.textSecondary),
      ),
    );
  }
}

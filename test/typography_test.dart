import 'package:bmi_calculator/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const levels = {
    'displayLarge': (AppTypography.displayLarge, 100.0),
    'displayMedium': (AppTypography.displayMedium, 50.0),
    'headlineLarge': (AppTypography.headlineLarge, 32.0),
    'headlineMedium': (AppTypography.headlineMedium, 27.0),
    'titleLarge': (AppTypography.titleLarge, 22.0),
    'bodyLarge': (AppTypography.bodyLarge, 18.0),
    'bodyMedium': (AppTypography.bodyMedium, 16.0),
    'labelLarge': (AppTypography.labelLarge, 18.0),
  };

  for (final MapEntry(key: name, value: (style, size)) in levels.entries) {
    test('$name has its designed size in both languages', () {
      expect(style(true, Colors.black).fontSize, size);
      expect(style(false, Colors.black).fontSize, size);
    });
  }

  test('Arabic uses Cairo without letter spacing', () {
    for (final (style, _) in levels.values) {
      final arabic = style(true, Colors.black);
      expect(arabic.fontFamily, 'Cairo');
      expect(arabic.letterSpacing, isNull);
      expect(style(false, Colors.black).fontFamily, isNot('Cairo'));
    }
  });
}

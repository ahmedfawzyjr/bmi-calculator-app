import 'package:bmi_calculator/core/data/preferences_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_app.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('has sensible defaults', () async {
    final repository = PreferencesRepository(
      await SharedPreferences.getInstance(),
    );
    expect(repository.getThemeMode(), ThemeMode.dark);
    expect(repository.getLocale(), const Locale('en'));
    expect(repository.isSoundEnabled(), isTrue);
    expect(repository.isHapticEnabled(), isTrue);
    expect(repository.isParticlesEnabled(), isTrue);
  });

  test('returns whatever was saved', () async {
    // Feature: bmi-app-enhancement, Property 1: Settings round trip
    final random = seededRandom();
    final prefs = await SharedPreferences.getInstance();
    for (var i = 0; i < propertyRuns; i++) {
      final theme = ThemeMode.values[random.nextInt(ThemeMode.values.length)];
      final locale = Locale(random.nextBool() ? 'ar' : 'en');
      final sound = random.nextBool();
      final haptic = random.nextBool();
      final particles = random.nextBool();

      final writer = PreferencesRepository(prefs);
      await writer.setThemeMode(theme);
      await writer.setLocale(locale);
      await writer.setSoundEnabled(sound);
      await writer.setHapticEnabled(haptic);
      await writer.setParticlesEnabled(particles);

      final reader = PreferencesRepository(prefs);
      expect(reader.getThemeMode(), theme);
      expect(reader.getLocale(), locale);
      expect(reader.isSoundEnabled(), sound);
      expect(reader.isHapticEnabled(), haptic);
      expect(reader.isParticlesEnabled(), particles);
    }
  });
}

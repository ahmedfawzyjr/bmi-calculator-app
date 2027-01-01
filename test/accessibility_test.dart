import 'package:bmi_calculator/core/theme/app_palette.dart';
import 'package:bmi_calculator/features/bmi/domain/bmi_category.dart';
import 'package:bmi_calculator/features/bmi/domain/calculator_brain.dart';
import 'package:bmi_calculator/features/bmi/domain/gender.dart';
import 'package:bmi_calculator/features/bmi/presentation/screens/result_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_app.dart';

double contrast(Color a, Color b) {
  final (x, y) = (a.computeLuminance(), b.computeLuminance());
  return ((x > y ? x : y) + 0.05) / ((x > y ? y : x) + 0.05);
}

void main() {
  const palettes = {
    'dark': (AppPalette.dark, 4.5),
    'light': (AppPalette.light, 4.5),
    'high-contrast dark': (AppPalette.highContrastDark, 7.0),
    'high-contrast light': (AppPalette.highContrastLight, 7.0),
  };
  for (final MapEntry(key: name, value: (p, minimum)) in palettes.entries) {
    test('$name text colours reach $minimum:1', () {
      for (final background in [
        p.background,
        p.backgroundEnd,
        p.surface,
        p.surfaceVariant,
      ]) {
        for (final text in [
          p.textPrimary,
          p.textSecondary,
          p.accent,
          ...BMICategory.values.map(p.category),
        ]) {
          expect(
            contrast(text, background),
            greaterThanOrEqualTo(minimum),
            reason: '$text on $background',
          );
        }
      }
    });
  }

  final history = [
    measurement(21, date: DateTime(2026, 1, 2), height: 180, weight: 68),
    measurement(28, date: DateTime(2026), height: 180, weight: 91),
  ];
  final result = ResultPage(
    arguments: ResultArguments(
      calculation: Calculate(height: 180, weight: 90),
      gender: Gender.female,
      age: 30,
    ),
  );

  for (final locale in ['en', 'ar']) {
    for (final screen in ['/', '/history', '/settings', 'result']) {
      testWidgets('$screen meets the guidelines in $locale', (tester) async {
        final handle = tester.ensureSemantics();
        final env = await TestEnvironment.create(
          tester,
          locale: locale,
          history: history,
        );
        screen == 'result'
            ? await env.show(result)
            : await env.startApp(location: screen);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });

      // The smallest common phone, with text at twice its size.
      testWidgets('$screen fits large text on a small phone in $locale', (
        tester,
      ) async {
        final env = await TestEnvironment.create(
          tester,
          locale: locale,
          history: history,
          size: const Size(320, 568),
          textScale: 2,
        );
        screen == 'result'
            ? await env.show(result)
            : await env.startApp(location: screen);
        expect(tester.takeException(), isNull);
      });

      testWidgets('$screen fits landscape and tablets in $locale', (
        tester,
      ) async {
        for (final size in const [Size(740, 360), Size(1024, 1366)]) {
          final env = await TestEnvironment.create(
            tester,
            locale: locale,
            history: history,
            size: size,
          );
          await tester.pumpWidget(const SizedBox());
          screen == 'result'
              ? await env.show(result)
              : await env.startApp(location: screen);
          expect(tester.takeException(), isNull, reason: '$size');
        }
      });
    }
  }

  testWidgets('the input controls are announced', (tester) async {
    final handle = tester.ensureSemantics();
    final env = await TestEnvironment.create(tester);
    await env.startApp();
    for (final label in [
      'MALE',
      'FEMALE',
      'CALCULATE',
      'Increase WEIGHT',
      'Decrease WEIGHT',
      'Increase AGE',
      'Decrease AGE',
    ]) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(label)),
        isSemantics(label: label, isButton: true, hasTapAction: true),
      );
    }
    final slider = tester.getSemantics(find.byType(Slider));
    expect(slider, isSemantics(isSlider: true, value: '180 cm'));

    // The main button must not claim the whole screen.
    final button = tester.getSemantics(find.bySemanticsLabel('CALCULATE'));
    expect(button.rect.height, lessThan(80));
    handle.dispose();
  });

  testWidgets('icons have tooltips', (tester) async {
    final env = await TestEnvironment.create(tester, history: history);
    await env.startApp();
    for (final tip in [
      env.l10n.toggleTheme,
      env.l10n.history,
      env.l10n.settings,
    ]) {
      expect(find.byTooltip(tip), findsOneWidget);
    }
    await tester.tap(find.byTooltip(env.l10n.history));
    await env.settle();
    for (final tip in [
      env.l10n.back,
      env.l10n.exportCsv,
      env.l10n.clearHistory,
    ]) {
      expect(find.byTooltip(tip), findsOneWidget);
    }
  });

  testWidgets('the system high-contrast setting is honoured', (tester) async {
    final env = await TestEnvironment.create(tester, highContrast: true);
    await env.startApp();
    final context = tester.element(find.byType(Scaffold));
    expect(context.palette.background, const Color(0xFF000000));
  });
}

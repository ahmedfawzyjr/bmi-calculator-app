@TestOn('linux')
library;

import 'dart:io';

import 'package:bmi_calculator/features/bmi/domain/calculator_brain.dart';
import 'package:bmi_calculator/features/bmi/domain/gender.dart';
import 'package:bmi_calculator/features/bmi/presentation/screens/result_page.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_app.dart';

/// Allows for tiny rendering differences between machines.
class _TolerantComparator extends LocalFileComparator {
  _TolerantComparator(super.testFile);

  static const double _maxDifference = 0.005;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (result.passed || result.diffPercent <= _maxDifference) return true;
    throw FlutterError(await generateFailureOutput(result, golden, basedir));
  }
}

/// Reference pictures, made on Linux, where the CI runs. After an intended
/// change, update them with `flutter test --update-goldens test/golden_test.dart`.
void main() {
  setUpAll(() {
    goldenFileComparator = _TolerantComparator(
      File('test/golden_test.dart').absolute.uri,
    );
  });

  final result = ResultPage(
    arguments: ResultArguments(
      calculation: Calculate(height: 172, weight: 78),
      gender: Gender.female,
      age: 34,
    ),
  );

  for (final (locale, theme) in [
    ('en', 'dark'),
    ('en', 'light'),
    ('ar', 'dark'),
    ('ar', 'light'),
  ]) {
    for (final (name, location) in [
      ('input', '/'),
      ('result', null),
      ('history', '/history'),
      ('settings', '/settings'),
    ]) {
      testWidgets('$name, $locale, $theme', (tester) async {
        final env = await TestEnvironment.create(
          tester,
          locale: locale,
          theme: theme,
          history: [
            for (final (i, bmi) in [27.8, 27.1, 26.2, 25.4, 24.6].indexed)
              measurement(
                bmi,
                date: DateTime(2026, 1 + i, 10, 9, 30),
                gender: Gender.female,
                height: 172,
                weight: (bmi * 1.72 * 1.72).round(),
              ),
          ],
        );
        // Particles are placed at random.
        await env.preferences.setParticlesEnabled(false);
        location == null
            ? await env.show(result)
            : await env.startApp(location: location);
        if (name == 'input') {
          await tester.tap(find.text(env.l10n.female), warnIfMissed: false);
        }
        // Pictures decode outside the test's fake time.
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await env.settle(10);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/${name}_${locale}_$theme.png'),
        );
      });
    }
  }
}

import 'package:bmi_calculator/features/bmi/domain/bmi_category.dart';
import 'package:bmi_calculator/features/bmi/domain/bmi_statistics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_app.dart';

void main() {
  final start = DateTime(2026);

  test('bounds and average hold for any history', () {
    // Feature: bmi-app-enhancement, Property 2: Statistics
    final random = seededRandom();
    for (var run = 0; run < propertyRuns; run++) {
      final values = List.generate(
        1 + random.nextInt(40),
        (_) => 12 + random.nextDouble() * 40,
      );
      final stats = BMIStatistics.from([
        for (final (i, bmi) in values.indexed)
          measurement(bmi, date: start.add(Duration(days: i))),
      ]);
      expect(values.every((v) => v <= stats.highest), isTrue);
      expect(values.every((v) => v >= stats.lowest), isTrue);
      expect(values, contains(stats.highest));
      expect(values, contains(stats.lowest));
      expect(stats.average, greaterThanOrEqualTo(stats.lowest - 1e-9));
      expect(stats.average, lessThanOrEqualTo(stats.highest + 1e-9));
      expect(stats.totalCount, values.length);
    }
  });

  test('an empty history gives zeros', () {
    final stats = BMIStatistics.from(const []);
    expect(stats.totalCount, 0);
    expect(stats.highest, 0);
    expect(stats.mostCommonCategory, isNull);
  });

  test('finds the most common category', () {
    final stats = BMIStatistics.from([
      measurement(22, id: 'a'),
      measurement(27, id: 'b'),
      measurement(28, id: 'c'),
    ]);
    expect(stats.mostCommonCategory, BMICategory.overweight);
  });

  test('trend is positive towards the healthy range, whatever the order', () {
    final older = measurement(30, date: start);
    final newer = measurement(27, date: start.add(const Duration(days: 9)));
    expect(BMIStatistics.from([newer, older]).trend, closeTo(3, 1e-9));
    expect(BMIStatistics.from([older, newer]).trend, closeTo(3, 1e-9));

    final gaining = [
      measurement(16, date: start),
      measurement(18, date: start.add(const Duration(days: 9))),
    ];
    expect(BMIStatistics.from(gaining).trend, isPositive);
  });
}

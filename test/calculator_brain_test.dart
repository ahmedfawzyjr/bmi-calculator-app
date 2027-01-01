import 'package:bmi_calculator/features/bmi/domain/bmi_category.dart';
import 'package:bmi_calculator/features/bmi/domain/calculator_brain.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_app.dart';

void main() {
  test('calculates BMI from centimetres and kilograms', () {
    expect(Calculate(height: 180, weight: 60).result(), '18.5');
    expect(Calculate(height: 170, weight: 70).result(), '24.2');
  });

  test('does not divide by zero', () {
    expect(Calculate(height: 0, weight: 60).bmiValue, 0);
  });

  test('puts each boundary in the higher category', () {
    expect(Calculate.categoryOf(18.49), BMICategory.underweight);
    expect(Calculate.categoryOf(18.5), BMICategory.normal);
    expect(Calculate.categoryOf(24.99), BMICategory.normal);
    expect(Calculate.categoryOf(25), BMICategory.overweight);
    expect(Calculate.categoryOf(29.99), BMICategory.overweight);
    expect(Calculate.categoryOf(30), BMICategory.obese);
  });

  test('classifies any BMI', () {
    // Feature: bmi-app-enhancement, Property 6: BMI classification
    final random = seededRandom();
    for (var i = 0; i < propertyRuns; i++) {
      final bmi = random.nextDouble() * 60;
      final category = Calculate.categoryOf(bmi);
      expect(category == BMICategory.underweight, bmi < 18.5, reason: '$bmi');
      expect(
        category == BMICategory.normal,
        bmi >= 18.5 && bmi < 25,
        reason: '$bmi',
      );
      expect(
        category == BMICategory.overweight,
        bmi >= 25 && bmi < 30,
        reason: '$bmi',
      );
      expect(category == BMICategory.obese, bmi >= 30, reason: '$bmi');
    }
  });

  test('measures the distance from the healthy range', () {
    expect(Calculate.distanceFromHealthy(22), 0);
    expect(Calculate.distanceFromHealthy(17.5), closeTo(1, 1e-9));
    expect(Calculate.distanceFromHealthy(27), closeTo(2, 1e-9));
  });
}

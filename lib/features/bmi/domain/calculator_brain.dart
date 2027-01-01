import 'dart:math';

import 'package:bmi_calculator/features/bmi/domain/bmi_category.dart';

/// Calculates a body mass index and classifies it.
class Calculate {
  Calculate({required this.height, required this.weight})
    : bmiValue = height <= 0 ? 0 : weight / pow(height / 100, 2);

  /// Centimetres.
  final int height;

  /// Kilograms.
  final int weight;
  final double bmiValue;

  /// Lowest and highest BMI of the healthy range. The upper end is exclusive.
  static const double healthyMin = 18.5;
  static const double healthyMax = 25;
  static const double obeseMin = 30;

  String result() => bmiValue.toStringAsFixed(1);

  BMICategory getCategory() => categoryOf(bmiValue);

  static BMICategory categoryOf(double bmi) {
    if (bmi >= obeseMin) return BMICategory.obese;
    if (bmi >= healthyMax) return BMICategory.overweight;
    if (bmi >= healthyMin) return BMICategory.normal;
    return BMICategory.underweight;
  }

  /// How far [bmi] lies outside the healthy range; 0 when inside it.
  static double distanceFromHealthy(double bmi) {
    if (bmi < healthyMin) return healthyMin - bmi;
    if (bmi >= healthyMax) return bmi - healthyMax;
    return 0;
  }
}

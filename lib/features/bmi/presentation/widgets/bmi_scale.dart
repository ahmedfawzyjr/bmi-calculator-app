import 'package:flutter/material.dart';
import 'package:bmi_calculator/core/theme/app_colors.dart';
import 'package:bmi_calculator/features/bmi/domain/calculator_brain.dart';

/// The 10–40 scale shared by the gauge and the range bar.
abstract final class BMIScale {
  static const double min = 10;
  static const double max = 40;

  /// Each category's colour and upper bound.
  static const List<(Color, double)> segments = [
    (AppColors.underweight, Calculate.healthyMin),
    (AppColors.normal, Calculate.healthyMax),
    (AppColors.overweight, Calculate.obeseMin),
    (AppColors.obese, max),
  ];

  /// Position of [bmi] on the scale, from 0 to 1. Values off the scale are
  /// shown at its nearest end.
  static double fraction(double bmi) =>
      ((bmi - min) / (max - min)).clamp(0.0, 1.0);
}

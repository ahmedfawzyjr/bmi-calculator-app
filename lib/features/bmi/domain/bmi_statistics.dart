import 'package:bmi_calculator/features/bmi/data/models/bmi_history.dart';
import 'package:bmi_calculator/features/bmi/domain/bmi_category.dart';
import 'package:bmi_calculator/features/bmi/domain/calculator_brain.dart';

/// Summary of a list of measurements.
class BMIStatistics {
  const BMIStatistics({
    required this.highest,
    required this.lowest,
    required this.average,
    required this.totalCount,
    required this.mostCommonCategory,
    required this.trend,
  });

  const BMIStatistics.empty()
    : highest = 0,
      lowest = 0,
      average = 0,
      totalCount = 0,
      mostCommonCategory = null,
      trend = 0;

  factory BMIStatistics.from(Iterable<BMIHistory> history) {
    if (history.isEmpty) return const BMIStatistics.empty();
    final byDate = history.toList()..sort((a, b) => a.date.compareTo(b.date));
    final values = byDate.map((e) => e.bmi);
    final counts = <BMICategory, int>{};
    for (final item in byDate) {
      counts.update(item.category, (n) => n + 1, ifAbsent: () => 1);
    }
    return BMIStatistics(
      highest: values.reduce((a, b) => a > b ? a : b),
      lowest: values.reduce((a, b) => a < b ? a : b),
      average: values.reduce((a, b) => a + b) / byDate.length,
      totalCount: byDate.length,
      mostCommonCategory: counts.entries
          .reduce((a, b) => b.value > a.value ? b : a)
          .key,
      trend:
          Calculate.distanceFromHealthy(byDate.first.bmi) -
          Calculate.distanceFromHealthy(byDate.last.bmi),
    );
  }

  final double highest;
  final double lowest;
  final double average;
  final int totalCount;
  final BMICategory? mostCommonCategory;

  /// Progress from the oldest to the newest measurement: positive means closer
  /// to the healthy range, negative means further away.
  final double trend;
}

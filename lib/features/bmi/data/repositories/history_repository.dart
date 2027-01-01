import 'package:csv/csv.dart';
import 'package:hive/hive.dart';
import 'package:bmi_calculator/features/bmi/data/models/bmi_history.dart';
import 'package:bmi_calculator/features/bmi/domain/bmi_statistics.dart';
import 'package:bmi_calculator/features/bmi/domain/history_range.dart';

/// Stores measurements on the device.
class HistoryRepository {
  static const String boxName = 'bmi_history';

  Future<Box<BMIHistory>> _open() => Hive.openBox<BMIHistory>(boxName);

  Future<void> addResult(BMIHistory result) async {
    await (await _open()).add(result);
  }

  /// All measurements, newest first.
  Future<List<BMIHistory>> getHistory() async {
    final box = await _open();
    return box.values.toList()..sort((a, b) => b.date.compareTo(a.date));
  }

  /// Measurements within [range], newest first.
  Future<List<BMIHistory>> getFilteredHistory(
    HistoryRange range, {
    DateTime? now,
  }) async => filter(await getHistory(), range, now: now);

  Future<BMIStatistics> getStatistics() async =>
      BMIStatistics.from(await getHistory());

  /// All measurements as CSV, newest first.
  Future<String> exportToCSV() async => toCsv(await getHistory());

  Future<void> clearHistory() async {
    await (await _open()).clear();
  }

  Future<void> deleteResult(String id) async {
    final box = await _open();
    final keys = box.keys.where((key) => box.get(key)?.id == id).toList();
    await box.deleteAll(keys);
  }

  static List<BMIHistory> filter(
    List<BMIHistory> history,
    HistoryRange range, {
    DateTime? now,
  }) {
    final reference = now ?? DateTime.now();
    return history
        .where((item) => range.contains(item.date, now: reference))
        .toList();
  }

  static String toCsv(List<BMIHistory> history) =>
      const ListToCsvConverter().convert([
        ['Date', 'BMI', 'Category', 'Gender', 'Height (cm)', 'Weight (kg)'],
        for (final item in history)
          [
            item.date.toIso8601String(),
            item.bmi.toStringAsFixed(1),
            item.category.name,
            item.gender?.name ?? '',
            item.height ?? '',
            item.weight ?? '',
          ],
      ]);
}

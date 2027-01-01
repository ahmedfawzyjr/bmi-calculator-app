import 'dart:io';

import 'package:bmi_calculator/features/bmi/data/models/bmi_history.dart';
import 'package:bmi_calculator/features/bmi/data/repositories/history_repository.dart';
import 'package:bmi_calculator/features/bmi/domain/bmi_category.dart';
import 'package:bmi_calculator/features/bmi/domain/gender.dart';
import 'package:bmi_calculator/features/bmi/domain/history_range.dart';
import 'package:csv/csv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'support/test_app.dart';

void main() {
  late Directory directory;
  late HistoryRepository repository;
  final now = DateTime(2026, 6, 15, 12);

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('bmi_history_test');
    Hive.init(directory.path);
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(BMIHistoryAdapter());
    repository = HistoryRepository();
  });

  tearDown(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });

  /// Closes and reopens the database, as an app restart does.
  Future<void> restart() async {
    await Hive.close();
    Hive.init(directory.path);
  }

  test('keeps every field across a restart', () async {
    await repository.addResult(
      measurement(
        22.5,
        date: now,
        id: 'a',
        gender: Gender.female,
        height: 170,
        weight: 65,
      ),
    );
    await restart();

    final saved = (await repository.getHistory()).single;
    expect(saved.id, 'a');
    expect(saved.bmi, 22.5);
    expect(saved.category, BMICategory.normal);
    expect(saved.date, now);
    expect(saved.gender, Gender.female);
    expect(saved.height, 170);
    expect(saved.weight, 65);
  });

  test('reads records saved by version 1.0', () {
    final old = BMIHistory.fromMap({
      'id': '1',
      'bmi': 31.0,
      'category': 3,
      'date': '2023-10-25T10:30:00.000',
    });
    expect(old.category, BMICategory.obese);
    expect(old.gender, isNull);
    expect(old.height, isNull);
  });

  test('returns the newest first', () async {
    for (final days in [3, 1, 2]) {
      await repository.addResult(
        measurement(
          20,
          date: now.subtract(Duration(days: days)),
          id: '$days',
        ),
      );
    }
    expect((await repository.getHistory()).map((e) => e.id), ['1', '2', '3']);
  });

  test('filters by period', () async {
    for (final days in [1, 8, 31, 91]) {
      await repository.addResult(
        measurement(
          20,
          date: now.subtract(Duration(days: days)),
          id: '$days',
        ),
      );
    }
    Future<List<String>> ids(HistoryRange range) async => [
      for (final item in await repository.getFilteredHistory(range, now: now))
        item.id,
    ];
    expect(await ids(HistoryRange.week), ['1']);
    expect(await ids(HistoryRange.month), ['1', '8']);
    expect(await ids(HistoryRange.threeMonths), ['1', '8', '31']);
    expect(await ids(HistoryRange.all), ['1', '8', '31', '91']);
  });

  test('summarises the stored history', () async {
    await repository.addResult(measurement(20, id: 'a'));
    await repository.addResult(measurement(30, id: 'b'));
    final stats = await repository.getStatistics();
    expect(stats.totalCount, 2);
    expect(stats.average, 25);
  });

  test('exports CSV that parses back', () async {
    await repository.addResult(
      measurement(
        22.46,
        date: now,
        gender: Gender.male,
        height: 180,
        weight: 73,
      ),
    );
    await repository.addResult(
      measurement(31, date: now.subtract(const Duration(days: 1))),
    );
    final rows = const CsvToListConverter(
      shouldParseNumbers: false,
    ).convert(await repository.exportToCSV());
    expect(rows, [
      ['Date', 'BMI', 'Category', 'Gender', 'Height (cm)', 'Weight (kg)'],
      [now.toIso8601String(), '22.5', 'normal', 'male', '180', '73'],
      [
        now.subtract(const Duration(days: 1)).toIso8601String(),
        '31.0',
        'obese',
        '',
        '',
        '',
      ],
    ]);
  });

  test('deletes one record, then all', () async {
    for (final id in ['a', 'b', 'c']) {
      await repository.addResult(measurement(20, id: id));
    }
    await repository.deleteResult('b');
    await restart();
    expect(
      (await repository.getHistory()).map((e) => e.id),
      unorderedEquals(['a', 'c']),
    );
    await repository.clearHistory();
    expect(await repository.getHistory(), isEmpty);
  });
}

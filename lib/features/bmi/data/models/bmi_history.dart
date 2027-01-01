import 'package:hive/hive.dart';
import 'package:bmi_calculator/features/bmi/domain/bmi_category.dart';
import 'package:bmi_calculator/features/bmi/domain/gender.dart';

/// A saved measurement.
class BMIHistory {
  const BMIHistory({
    required this.id,
    required this.bmi,
    required this.category,
    required this.date,
    this.gender,
    this.height,
    this.weight,
  });

  final String id;
  final double bmi;
  final BMICategory category;
  final DateTime date;

  // Null for records saved by version 1.0, which did not store them.
  final Gender? gender;

  /// Centimetres.
  final int? height;

  /// Kilograms.
  final int? weight;

  Map<String, dynamic> toMap() => {
    'id': id,
    'bmi': bmi,
    'category': category.index,
    'date': date.toIso8601String(),
    'gender': gender?.index,
    'height': height,
    'weight': weight,
  };

  factory BMIHistory.fromMap(Map<String, dynamic> map) {
    final gender = map['gender'] as int?;
    return BMIHistory(
      id: map['id'] as String,
      bmi: (map['bmi'] as num).toDouble(),
      category: BMICategory.values[map['category'] as int],
      date: DateTime.parse(map['date'] as String),
      gender: gender == null ? null : Gender.values[gender],
      height: map['height'] as int?,
      weight: map['weight'] as int?,
    );
  }
}

class BMIHistoryAdapter extends TypeAdapter<BMIHistory> {
  @override
  final int typeId = 0;

  @override
  BMIHistory read(BinaryReader reader) =>
      BMIHistory.fromMap(Map<String, dynamic>.from(reader.readMap()));

  @override
  void write(BinaryWriter writer, BMIHistory obj) =>
      writer.writeMap(obj.toMap());
}

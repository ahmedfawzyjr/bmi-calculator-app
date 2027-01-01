import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:bmi_calculator/core/theme/app_typography.dart';

/// Converts between Western (0-9) and Arabic-Indic (٠-٩) digits and formats
/// numbers and dates for the app's two languages.
abstract final class NumberFormatter {
  static const String _western = '0123456789.%';
  static const String _arabic = '٠١٢٣٤٥٦٧٨٩٫٪';

  /// Localises every digit in [text]. A dot is converted only between digits,
  /// so sentence punctuation is left alone.
  static String localize(String text, {required bool isArabic}) {
    if (!isArabic) return text;
    return text.replaceAllMapped(
      RegExp(r'(?<=\d)\.(?=\d)|(?<=\d)%|\d'),
      (m) => _arabic[_western.indexOf(m[0]!)],
    );
  }

  /// Inverse of [localize].
  static String toWestern(String text) => text.replaceAllMapped(
    RegExp('[$_arabic]'),
    (m) => _western[_arabic.indexOf(m[0]!)],
  );

  static String integer(int value, {required bool isArabic}) =>
      localize('$value', isArabic: isArabic);

  static String decimal(double value, {required bool isArabic}) =>
      localize(value.toStringAsFixed(1), isArabic: isArabic);

  /// One decimal with an explicit sign, e.g. `+1.2`.
  static String signed(double value, {required bool isArabic}) {
    final text = decimal(value.abs(), isArabic: isArabic);
    return '${value < 0 ? '−' : '+'}$text';
  }

  /// Gregorian date and time with month names in the app's language.
  static String dateTime(DateTime date, {required bool isArabic}) {
    final locale = isArabic ? 'ar' : 'en';
    return localize(
      DateFormat.yMMMd(locale).add_jm().format(date),
      isArabic: isArabic,
    );
  }
}

extension NumberFormatterContext on BuildContext {
  /// [text] with its digits in the app's language.
  String digits(String text) =>
      NumberFormatter.localize(text, isArabic: isArabic);
}

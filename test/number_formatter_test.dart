import 'package:bmi_calculator/core/utils/number_formatter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'support/test_app.dart';

void main() {
  test('numbers survive a trip through Arabic digits', () {
    // Feature: bmi-app-enhancement, Property 8: Number formatting round trip
    final random = seededRandom();
    for (var i = 0; i < propertyRuns; i++) {
      final integer = random.nextInt(1 << 31);
      final arabicInteger = NumberFormatter.integer(integer, isArabic: true);
      expect(arabicInteger, isNot(matches(RegExp('[0-9]'))));
      expect(int.parse(NumberFormatter.toWestern(arabicInteger)), integer);

      final decimal = random.nextInt(10000) / 10;
      final arabicDecimal = NumberFormatter.decimal(decimal, isArabic: true);
      expect(arabicDecimal, isNot(matches(RegExp('[0-9.]'))));
      expect(double.parse(NumberFormatter.toWestern(arabicDecimal)), decimal);
    }
  });

  test('leaves sentence punctuation alone', () {
    expect(
      NumberFormatter.localize('من 18.5 إلى 25. انتهى.', isArabic: true),
      'من ١٨٫٥ إلى ٢٥. انتهى.',
    );
    expect(NumberFormatter.localize('18.5', isArabic: false), '18.5');
  });

  test('always shows the sign of a change', () {
    expect(NumberFormatter.signed(1.25, isArabic: false), '+1.3');
    expect(NumberFormatter.signed(-0.5, isArabic: true), '−٠٫٥');
  });

  test('formats dates in both languages', () async {
    await initializeDateFormatting();
    final date = DateTime(2026, 1, 5, 14, 7);
    expect(
      NumberFormatter.dateTime(date, isArabic: false),
      matches(RegExp(r'^Jan 5, 2026 2:07\sPM$')),
    );
    final arabic = NumberFormatter.dateTime(date, isArabic: true);
    expect(arabic, contains('يناير'));
    expect(arabic, contains('٢٠٢٦'));
  });
}

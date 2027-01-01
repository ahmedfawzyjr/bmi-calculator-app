import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _load(String code) =>
    jsonDecode(File('lib/l10n/arb/app_$code.arb').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  final english = _load('en');
  final arabic = _load('ar');
  Iterable<String> keys(Map<String, dynamic> arb) =>
      arb.keys.where((key) => !key.startsWith('@'));
  Set<String> placeholders(Object? text) =>
      RegExp(r'\{\w+\}').allMatches('$text').map((match) => match[0]!).toSet();

  test('both languages have the same, non-empty texts', () {
    // Feature: bmi-app-enhancement, Property 5: Translation consistency
    expect(keys(arabic), unorderedEquals(keys(english)));
    for (final key in keys(english)) {
      expect('${english[key]}'.trim(), isNotEmpty, reason: 'en: $key');
      expect('${arabic[key]}'.trim(), isNotEmpty, reason: 'ar: $key');
      expect(
        placeholders(arabic[key]),
        placeholders(english[key]),
        reason: 'placeholders of $key',
      );
    }
  });

  test('every text is used', () {
    final code = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart') && !f.path.contains('generated'))
        .map((f) => f.readAsStringSync())
        .join();
    final unused = keys(
      english,
    ).where((key) => !RegExp('\\.\\s*$key\\b').hasMatch(code));
    expect(unused, isEmpty);
  });
}

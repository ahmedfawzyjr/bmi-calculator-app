import 'dart:io';

import 'package:bmi_calculator/core/app_info.dart';
import 'package:bmi_calculator/core/services/sound_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final sources = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart'));

  test('no deprecated withOpacity calls', () {
    // Feature: bmi-app-enhancement, Property 0: No withOpacity
    expect(
      sources.where((f) => f.readAsStringSync().contains('withOpacity(')),
      isEmpty,
    );
  });

  test('no dart:io, which crashes in the browser', () {
    expect(
      sources.where((f) => f.readAsStringSync().contains("'dart:io'")),
      isEmpty,
    );
  });

  test('the About screen shows the version in pubspec.yaml', () {
    final version = RegExp(
      r'^version: ([\d.]+)',
      multiLine: true,
    ).firstMatch(File('pubspec.yaml').readAsStringSync())![1];
    expect(AppInfo.version, version);
  });

  test('every sound is bundled', () {
    for (final asset in SoundService.assets) {
      expect(File('assets/$asset').existsSync(), isTrue, reason: asset);
    }
  });
}

import 'dart:math';

import 'package:bmi_calculator/core/data/preferences_repository.dart';
import 'package:bmi_calculator/core/services/share_service.dart';
import 'package:bmi_calculator/core/services/shake_detector.dart';
import 'package:bmi_calculator/core/services/sound_service.dart';
import 'package:bmi_calculator/core/theme/app_theme.dart';
import 'package:bmi_calculator/features/bmi/data/models/bmi_history.dart';
import 'package:bmi_calculator/features/bmi/data/repositories/history_repository.dart';
import 'package:bmi_calculator/features/bmi/domain/calculator_brain.dart';
import 'package:bmi_calculator/features/bmi/domain/gender.dart';
import 'package:bmi_calculator/features/bmi/presentation/providers/bmi_providers.dart';
import 'package:bmi_calculator/l10n/generated/app_localizations.dart';
import 'package:bmi_calculator/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Iterations of each property test.
const int propertyRuns = 100;

/// Fixed seed, so that a failing property can be reproduced.
Random seededRandom() => Random(20260101);

BMIHistory measurement(
  double bmi, {
  DateTime? date,
  String? id,
  Gender? gender,
  int? height,
  int? weight,
}) {
  final when = date ?? DateTime(2026, 1, 15, 9, 30);
  return BMIHistory(
    id: id ?? '${when.microsecondsSinceEpoch}-$bmi',
    bmi: bmi,
    category: Calculate.categoryOf(bmi),
    date: when,
    gender: gender,
    height: height,
    weight: weight,
  );
}

/// Keeps measurements in memory.
class FakeHistoryRepository extends HistoryRepository {
  FakeHistoryRepository([List<BMIHistory> initial = const []])
    : items = [...initial];

  final List<BMIHistory> items;

  /// Thrown by [getHistory] when set.
  Object? error;

  @override
  Future<void> addResult(BMIHistory result) async => items.add(result);

  @override
  Future<List<BMIHistory>> getHistory() async {
    if (error case final error?) throw error;
    return [...items]..sort((a, b) => b.date.compareTo(a.date));
  }

  @override
  Future<void> clearHistory() async => items.clear();

  @override
  Future<void> deleteResult(String id) async =>
      items.removeWhere((item) => item.id == id);
}

/// Records what would have been handed to the system share sheet.
class FakeShareService extends ShareService {
  final List<String> texts = [];
  final List<({Uint8List bytes, String name, String mimeType})> files = [];

  @override
  Future<void> shareText(String text, {Rect? origin}) async => texts.add(text);

  @override
  Future<void> shareFile(
    Uint8List bytes, {
    required String name,
    required String mimeType,
    required String text,
    Rect? origin,
  }) async {
    texts.add(text);
    files.add((bytes: bytes, name: name, mimeType: mimeType));
  }
}

/// The app's surroundings with every device service replaced.
class TestEnvironment {
  TestEnvironment._(this.tester, this.preferences, this.history);

  final WidgetTester tester;
  final PreferencesRepository preferences;
  final HistoryRepository history;
  final FakeShareService share = FakeShareService();
  final List<String> sounds = [];

  /// Haptic pulses, e.g. `lightImpact`.
  final List<String> haptics = [];

  /// Last text put on the clipboard.
  String? clipboard;

  static Future<TestEnvironment> create(
    WidgetTester tester, {
    String locale = 'en',
    String theme = 'dark',
    List<BMIHistory> history = const [],
    HistoryRepository? repository,
    Size size = const Size(412, 900),
    bool reduceMotion = true,
    bool highContrast = false,
    double textScale = 1,
  }) async {
    SharedPreferences.setMockInitialValues({
      'locale': locale,
      'theme_mode': theme,
    });
    final environment = TestEnvironment._(
      tester,
      PreferencesRepository(await SharedPreferences.getInstance()),
      repository ?? FakeHistoryRepository(history),
    );
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    tester.platformDispatcher
      ..textScaleFactorTestValue = textScale
      ..accessibilityFeaturesTestValue = FakeAccessibilityFeatures(
        disableAnimations: reduceMotion,
        highContrast: highContrast,
      );
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    final messenger = tester.binding.defaultBinaryMessenger
      ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          environment.haptics.add(
            '${call.arguments}'.replaceFirst('HapticFeedbackType.', ''),
          );
        } else if (call.method == 'Clipboard.setData') {
          environment.clipboard = (call.arguments as Map)['text'] as String;
        }
        return null;
      });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    return environment;
  }

  Widget _scope(Widget child, List<Override> overrides) => ProviderScope(
    overrides: [
      preferencesRepositoryProvider.overrideWithValue(preferences),
      historyRepositoryProvider.overrideWithValue(history),
      shareServiceProvider.overrideWithValue(share),
      accelerationProvider.overrideWithValue(const Stream.empty()),
      soundServiceProvider.overrideWith(
        (ref) => SoundService(ref, player: (asset) async => sounds.add(asset)),
      ),
      ...overrides,
    ],
    child: child,
  );

  /// Starts the whole app at [location].
  Future<void> startApp({
    String location = '/',
    List<Override> overrides = const [],
  }) async {
    await tester.pumpWidget(
      _scope(MyApp(initialLocation: location), overrides),
    );
    await settle();
  }

  /// Shows [child] alone, with the app's theme and translations.
  Future<void> show(Widget child) async {
    final locale = preferences.getLocale();
    final isArabic = locale.languageCode == 'ar';
    await tester.pumpWidget(
      _scope(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: preferences.getThemeMode() == ThemeMode.light
              ? AppTheme.light(isArabic: isArabic)
              : AppTheme.dark(isArabic: isArabic),
          home: child,
        ),
        const [],
      ),
    );
    await settle();
  }

  /// Lets animations and delayed entrances finish. Looping animations make
  /// pumpAndSettle unsuitable.
  Future<void> settle([int steps = 25]) async {
    for (var i = 0; i < steps; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  AppLocalizations get l10n => lookupAppLocalizations(preferences.getLocale());
}

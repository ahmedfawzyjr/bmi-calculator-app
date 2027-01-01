import 'dart:async';

import 'package:bmi_calculator/core/services/shake_detector.dart';
import 'package:bmi_calculator/core/widgets/glow_icon.dart';
import 'package:bmi_calculator/core/widgets/particle_background.dart';
import 'package:bmi_calculator/features/bmi/domain/gender.dart';
import 'package:bmi_calculator/features/bmi/presentation/providers/bmi_providers.dart';
import 'package:bmi_calculator/features/bmi/presentation/screens/input_page.dart';
import 'package:bmi_calculator/features/bmi/presentation/screens/result_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_app.dart';

void main() {
  ProviderContainer containerOf(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(InputPage)));

  testWidgets('calculating without a gender warns and stays', (tester) async {
    final env = await TestEnvironment.create(tester, reduceMotion: false);
    await env.startApp();
    final before = tester.getTopLeft(find.byType(GlowIcon).first);
    await tester.tap(find.text('CALCULATE'), warnIfMissed: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 130));
    expect(tester.getTopLeft(find.byType(GlowIcon).first), isNot(before));
    await env.settle(8);
    expect(find.text(env.l10n.errorSelectGender), findsOneWidget);
    expect(find.byType(ResultPage), findsNothing);
    expect(env.sounds, ['sounds/warning.wav']);
    expect(env.haptics, hasLength(2));
  });

  testWidgets('each control gives its own feedback', (tester) async {
    final env = await TestEnvironment.create(tester);
    await env.startApp();

    await tester.tap(find.text('MALE'), warnIfMissed: false);
    await env.settle(5);
    expect(env.haptics, ['mediumImpact']);
    expect(env.sounds, ['sounds/tap.wav']);
    expect(containerOf(tester).read(genderProvider), Gender.male);

    env.haptics.clear();
    env.sounds.clear();
    await tester.tap(find.bySemanticsLabel('Increase WEIGHT'));
    await tester.tap(find.bySemanticsLabel('Decrease AGE'));
    await env.settle(5);
    expect(env.haptics, ['lightImpact', 'lightImpact']);
    expect(env.sounds, ['sounds/increment.wav', 'sounds/decrement.wav']);
    expect(containerOf(tester).read(weightProvider), 61);
    expect(containerOf(tester).read(ageProvider), 19);

    env.haptics.clear();
    env.sounds.clear();
    await tester.tap(find.text('CALCULATE'), warnIfMissed: false);
    await tester.pump();
    expect(env.haptics.first, 'heavyImpact');
    expect(env.sounds.first, 'sounds/calculate.wav');
    await env.settle();
    expect(find.byType(ResultPage), findsOneWidget);
  });

  testWidgets('has a faint, passive particle layer', (tester) async {
    final env = await TestEnvironment.create(tester);
    await env.startApp();
    final particles = tester.widget<ParticleBackground>(
      find.byType(ParticleBackground),
    );
    expect(particles.count, 40);
    expect(particles.opacity, 0.15);
    expect(particles.interactive, isFalse);
  });

  testWidgets('swiping moves between the fields', (tester) async {
    final env = await TestEnvironment.create(tester);
    await env.startApp();
    String? focused() => FocusManager.instance.primaryFocus?.debugLabel;
    Future<void> swipe(double dx) async {
      await tester.flingFrom(const Offset(206, 350), Offset(dx, 0), 800);
      await env.settle(4);
    }

    await swipe(-150);
    expect(focused(), 'input field 0');
    await swipe(-150);
    await swipe(-150);
    expect(focused(), 'input field 2');
    await swipe(150);
    expect(focused(), 'input field 1');
  });

  testWidgets('shaking the device offers to reset', (tester) async {
    final env = await TestEnvironment.create(tester);
    final readings = StreamController<Acceleration>.broadcast(sync: true);
    addTearDown(readings.close);
    await env.startApp(
      overrides: [accelerationProvider.overrideWithValue(readings.stream)],
    );
    await tester.tap(find.text('FEMALE'), warnIfMissed: false);
    await tester.tap(find.bySemanticsLabel('Increase WEIGHT'));
    await env.settle(5);

    for (var i = 0; i < 6; i++) {
      readings.add((x: 25, y: 5, z: 0));
    }
    await env.settle(5);
    expect(find.text(env.l10n.resetTitle), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, env.l10n.reset));
    await env.settle(5);
    expect(containerOf(tester).read(genderProvider), isNull);
    expect(containerOf(tester).read(weightProvider), 60);
  });

  testWidgets('the app bar switches the theme and opens the other screens', (
    tester,
  ) async {
    final env = await TestEnvironment.create(tester);
    await env.startApp();
    await tester.tap(find.byTooltip(env.l10n.toggleTheme));
    await env.settle(8);
    expect(env.preferences.getThemeMode(), ThemeMode.light);

    await tester.tap(find.byTooltip(env.l10n.settings));
    await env.settle();
    expect(find.text(env.l10n.appearance), findsOneWidget);
  });
}

import 'package:bmi_calculator/features/bmi/domain/bmi_category.dart';
import 'package:bmi_calculator/features/bmi/domain/calculator_brain.dart';
import 'package:bmi_calculator/features/bmi/domain/gender.dart';
import 'package:bmi_calculator/features/bmi/presentation/bmi_category_l10n.dart';
import 'package:bmi_calculator/features/bmi/presentation/screens/result_page.dart';
import 'package:bmi_calculator/features/bmi/presentation/widgets/bmi_gauge.dart';
import 'package:bmi_calculator/features/bmi/presentation/widgets/bmi_range_bar.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_app.dart';

void main() {
  ResultPage page(int weight, {int height = 180, int age = 30}) => ResultPage(
    arguments: ResultArguments(
      calculation: Calculate(height: height, weight: weight),
      gender: Gender.male,
      age: age,
    ),
  );

  /// One weight per category at 180 cm.
  const weights = {
    BMICategory.underweight: 50,
    BMICategory.normal: 70,
    BMICategory.overweight: 90,
    BMICategory.obese: 110,
  };

  testWidgets('confetti and success only for a normal result', (tester) async {
    // Feature: bmi-app-enhancement, Property 3: Confetti only for normal BMI
    final random = seededRandom();
    for (var i = 0; i < propertyRuns; i++) {
      final env = await TestEnvironment.create(tester, reduceMotion: false);
      final result = page(
        30 + random.nextInt(120),
        height: 140 + random.nextInt(70),
      );
      await tester.pumpWidget(const SizedBox());
      await env.show(KeyedSubtree(key: ValueKey(i), child: result));
      final state = tester.state<ResultPageState>(find.byType(ResultPage));
      final isNormal =
          result.arguments.calculation.getCategory() == BMICategory.normal;
      expect(
        state.confetti.state == ConfettiControllerState.playing,
        isNormal,
        reason: result.arguments.calculation.result(),
      );
      expect(env.sounds, [
        isNormal ? 'sounds/success.wav' : 'sounds/warning.wav',
      ]);
      expect(
        env.haptics,
        isNormal
            ? ['lightImpact', 'mediumImpact', 'heavyImpact']
            : ['mediumImpact'],
      );
    }
  });

  for (final MapEntry(key: category, value: weight) in weights.entries) {
    testWidgets('explains a ${category.name} result', (tester) async {
      final env = await TestEnvironment.create(tester);
      await env.show(page(weight));
      final l10n = env.l10n;
      expect(find.text(category.label(l10n).toUpperCase()), findsOneWidget);
      expect(find.text(category.advice(l10n)), findsOneWidget);
      expect(find.byType(BMIGauge), findsOneWidget);
      expect(find.byType(BMIRangeBar), findsOneWidget);

      if (category == BMICategory.normal) {
        expect(find.text(l10n.recommendations), findsNothing);
      } else {
        await tester.ensureVisible(find.text(l10n.recommendations));
        await tester.tap(find.text(l10n.recommendations));
        await env.settle(5);
        expect(find.text(category.tips(l10n).first), findsOneWidget);
      }
    });
  }

  testWidgets('adds a note for children and teenagers', (tester) async {
    final env = await TestEnvironment.create(tester);
    await env.show(page(50, age: 19));
    expect(find.text(env.l10n.childNote), findsOneWidget);
    await env.show(KeyedSubtree(key: UniqueKey(), child: page(50, age: 20)));
    expect(find.text(env.l10n.childNote), findsNothing);
  });

  testWidgets('compares with the last saved result, also after saving', (
    tester,
  ) async {
    final env = await TestEnvironment.create(
      tester,
      history: [
        measurement(30, date: DateTime(2026, 2), id: 'latest'),
        measurement(20, date: DateTime(2026), id: 'older'),
      ],
    );
    await env.show(page(90)); // 27.8
    final change = env.l10n.comparedToLast('−2.2');
    expect(find.text(change), findsOneWidget);
    expect(find.byIcon(Icons.arrow_downward_rounded), findsOneWidget);
    expect(find.text(env.l10n.improving), findsOneWidget);

    await tester.ensureVisible(find.text(env.l10n.save));
    await tester.tap(find.text(env.l10n.save));
    await env.settle(8);
    expect(find.text(env.l10n.saved), findsOneWidget);
    expect(find.text(change), findsOneWidget);

    final saved = (await env.history.getHistory()).first;
    expect(saved.height, 180);
    expect(saved.weight, 90);
    expect(saved.gender, Gender.male);
  });

  testWidgets('shows no comparison for a first measurement', (tester) async {
    final env = await TestEnvironment.create(tester);
    await env.show(page(70));
    expect(find.text(env.l10n.sameAsLast), findsNothing);
    expect(find.byIcon(Icons.arrow_upward_rounded), findsNothing);
  });

  testWidgets('shares the card as a picture', (tester) async {
    final env = await TestEnvironment.create(tester);
    await env.show(page(70));
    await tester.ensureVisible(find.text(env.l10n.share));
    await tester.runAsync(() async {
      await tester.tap(find.text(env.l10n.share));
      for (var i = 0; i < 50 && env.share.files.isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 20));
        await Future<void>.delayed(const Duration(milliseconds: 40));
      }
    });
    final file = env.share.files.single;
    expect(file.name, 'bmi_result.png');
    expect(file.bytes.sublist(1, 4), 'PNG'.codeUnits);
    expect(env.share.texts.single, contains('21.6'));
  });

  testWidgets('double tapping the number copies it', (tester) async {
    final env = await TestEnvironment.create(tester);
    await env.show(page(70));
    final number = find.text('21.6');
    await tester.tap(number);
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(number);
    await env.settle(5);
    expect(env.clipboard, '21.6');
    expect(find.text(env.l10n.copied), findsOneWidget);
  });

  testWidgets('pulling down returns to the input', (tester) async {
    final env = await TestEnvironment.create(tester);
    await env.startApp();
    await tester.tap(find.text('MALE'), warnIfMissed: false);
    await tester.tap(find.text('CALCULATE'), warnIfMissed: false);
    await env.settle();
    expect(find.byType(ResultPage), findsOneWidget);

    await tester.drag(find.byType(BMIGauge), const Offset(0, 60));
    await env.settle(10);
    expect(find.byType(ResultPage), findsOneWidget, reason: 'a short pull');

    await tester.drag(find.byType(BMIGauge), const Offset(0, 400));
    await env.settle(10);
    expect(find.byType(ResultPage), findsNothing);
  });

  testWidgets('opening the address directly goes to the input', (tester) async {
    final env = await TestEnvironment.create(tester);
    await env.startApp(location: '/result');
    expect(find.text('CALCULATE'), findsOneWidget);
  });
}

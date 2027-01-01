import 'package:bmi_calculator/core/theme/app_theme.dart';
import 'package:bmi_calculator/core/widgets/counter_button.dart';
import 'package:bmi_calculator/core/widgets/glass_card.dart';
import 'package:bmi_calculator/core/widgets/glow_icon.dart';
import 'package:bmi_calculator/core/widgets/glow_slider.dart';
import 'package:bmi_calculator/core/widgets/neumorphic_container.dart';
import 'package:bmi_calculator/core/widgets/particle_background.dart';
import 'package:bmi_calculator/core/widgets/pressable.dart';
import 'package:bmi_calculator/features/bmi/domain/bmi_category.dart';
import 'package:bmi_calculator/features/bmi/presentation/widgets/bmi_chart.dart';
import 'package:bmi_calculator/features/bmi/presentation/widgets/bmi_gauge.dart';
import 'package:bmi_calculator/features/bmi/presentation/widgets/bmi_range_bar.dart';
import 'package:bmi_calculator/features/bmi/presentation/widgets/bmi_scale.dart';
import 'package:bmi_calculator/features/bmi/presentation/widgets/body_figure_icon.dart';
import 'package:bmi_calculator/shared/widgets/settings_tile.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_app.dart';

void main() {
  group('particles', () {
    test('a system holds exactly the requested 60 to 100 particles', () {
      // Feature: bmi-app-enhancement, Property 4: Particle count
      final random = seededRandom();
      const size = Size(400, 800);
      for (var i = 0; i < propertyRuns; i++) {
        final count = 60 + random.nextInt(41);
        final system = ParticleSystem(
          size: size,
          count: count,
          colors: ParticleBackground.colors,
          random: random,
        );
        expect(system.particles, hasLength(count));
        for (var step = 0; step < 20; step++) {
          system.update(0.05);
        }
        for (final p in system.particles) {
          expect((Offset.zero & size).inflate(0.01).contains(p.position), true);
          expect(p.radius, inInclusiveRange(1, 4));
        }
      }
    });

    test('the default count is within the required range', () {
      expect(const ParticleBackground().count, inInclusiveRange(60, 100));
    });

    test('touching pushes nearby particles away, then they calm down', () {
      final system = ParticleSystem(
        size: const Size(400, 400),
        count: 1,
        colors: ParticleBackground.colors,
      );
      final particle = system.particles.single
        ..position = const Offset(220, 200)
        ..velocity = Offset.zero;
      system.repel(const Offset(200, 200));
      expect(particle.velocity.dx, greaterThan(100));
      for (var i = 0; i < 200; i++) {
        system.update(0.05);
      }
      expect(particle.velocity.distance, lessThan(60));
    });

    testWidgets('reacts to touch and lets it through', (tester) async {
      final env = await TestEnvironment.create(tester, reduceMotion: false);
      var taps = 0;
      await env.show(
        ParticleBackground(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => taps++,
          ),
        ),
      );
      final system = tester
          .state<ParticleBackgroundState>(find.byType(ParticleBackground))
          .system!;
      system.particles.first
        ..position = const Offset(210, 450)
        ..velocity = Offset.zero;
      await tester.tapAt(const Offset(200, 450));
      expect(system.particles.first.velocity.distance, greaterThan(50));
      expect(taps, 1);
    });

    testWidgets('stand still with reduced motion', (tester) async {
      final env = await TestEnvironment.create(tester);
      await env.show(const ParticleBackground());
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });

  testWidgets('a pressed neumorphic surface swaps its shadows', (tester) async {
    final raised = NeumorphicContainer.shadows(AppPalette.dark, pressed: false);
    final pressed = NeumorphicContainer.shadows(AppPalette.dark, pressed: true);
    expect(raised, hasLength(2));
    expect(raised[0].offset.dx, isPositive);
    expect(raised[1].offset.dx, isNegative);
    expect(pressed[0].offset.dx, isNegative);
    expect(pressed[1].offset.dx, isPositive);
  });

  testWidgets('a glass card blurs what is behind it', (tester) async {
    final env = await TestEnvironment.create(tester);
    await env.show(
      const Center(
        child: GlassCard(glowColor: Colors.red, child: Text('x')),
      ),
    );
    expect(find.byType(BackdropFilter), findsOneWidget);
    expect(find.text('x'), findsOneWidget);
  });

  test('glow icons come in the three designed sizes', () {
    expect(GlowIconSize.values.map((s) => s.dimension), [24, 48, 80]);
  });

  testWidgets('a button answers to touch, long press and keyboard', (
    tester,
  ) async {
    final env = await TestEnvironment.create(tester, reduceMotion: false);
    final focus = FocusNode();
    addTearDown(focus.dispose);
    var taps = 0;
    var holds = 0;
    await env.show(
      Center(
        child: Pressable(
          label: 'Go',
          focusNode: focus,
          onTap: () => taps++,
          onLongPress: () => holds++,
          child: const SizedBox(width: 80, height: 60),
        ),
      ),
    );
    await tester.tap(find.byType(Pressable));
    await env.settle(8);
    await tester.longPress(find.byType(Pressable));
    focus.requestFocus();
    await env.settle(3);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await env.settle(8);
    expect(taps, 2);
    expect(holds, 1);
  });

  testWidgets('a button shrinks, overshoots and settles', (tester) async {
    await tester.pumpWidget(
      const Center(
        child: Bounce(
          child: ColoredBox(
            color: Colors.red,
            child: SizedBox.square(dimension: 100),
          ),
        ),
      ),
    );
    double width() => tester.getRect(find.byType(SizedBox)).width;
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(SizedBox)),
    );
    await tester.pump();
    expect(width(), closeTo(90, 0.1));
    await gesture.up();
    var widest = 0.0;
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 10));
      if (width() > widest) widest = width();
    }
    expect(widest, closeTo(105, 0.5));
    expect(width(), closeTo(100, 0.01));
  });

  testWidgets('a counter stops at its limits', (tester) async {
    final env = await TestEnvironment.create(tester);
    final changes = <int>[];
    Future<void> show(int value) => env.show(
      Material(
        child: AnimatedCounterWidget(
          label: 'Age',
          unit: 'years',
          value: value,
          minValue: 1,
          maxValue: 3,
          activeColor: Colors.red,
          onChanged: changes.add,
        ),
      ),
    );
    await show(1);
    await tester.tap(find.byIcon(Icons.remove), warnIfMissed: false);
    await tester.tap(find.byIcon(Icons.add), warnIfMissed: false);
    await show(3);
    await tester.tap(find.byIcon(Icons.add), warnIfMissed: false);
    await env.settle(5);
    expect(changes, [2]);
  });

  for (final locale in ['en', 'ar']) {
    testWidgets('the slider follows the reading direction in $locale', (
      tester,
    ) async {
      final env = await TestEnvironment.create(tester, locale: locale);
      int? latest;
      await env.show(
        Material(
          child: GlowSlider(
            label: 'Height',
            unit: 'cm',
            value: 160,
            min: 100,
            max: 220,
            color: Colors.red,
            onChanged: (value) => latest = value,
          ),
        ),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(Slider)),
      );
      await gesture.moveBy(const Offset(40, 0));
      await gesture.moveBy(const Offset(60, 0));
      await tester.pump();
      expect(latest, locale == 'en' ? greaterThan(160) : lessThan(160));
      await gesture.up();
      await env.settle(5);
    });
  }

  group('BMI scale', () {
    test('places category limits proportionally', () {
      expect(BMIScale.fraction(10), 0);
      expect(BMIScale.fraction(25), 0.5);
      expect(BMIScale.fraction(40), 1);
      expect(BMIScale.fraction(5), 0);
      expect(BMIScale.fraction(80), 1);
      expect(BMIScale.segments.map((s) => s.$2), [18.5, 25, 30, 40]);
    });

    testWidgets('the gauge draws every category', (tester) async {
      final env = await TestEnvironment.create(tester);
      for (final category in BMICategory.values) {
        await env.show(
          Center(
            child: Column(
              children: [
                BMIGauge(bmiValue: 22, category: category),
                BodyFigureIcon(category: category, color: Colors.red),
              ],
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      }
    });

    for (final locale in ['en', 'ar']) {
      testWidgets('the range marker stops at the value in $locale', (
        tester,
      ) async {
        final env = await TestEnvironment.create(tester, locale: locale);
        await env.show(
          const Center(
            child: SizedBox(width: 340, child: BMIRangeBar(bmi: 17.5)),
          ),
        );
        final bar = tester.getRect(find.byType(BMIRangeBar));
        final marker = tester
            .getCenter(find.byIcon(Icons.arrow_drop_down_rounded))
            .dx;
        // A quarter of the way along the 300 px strip.
        expect(
          marker,
          closeTo(locale == 'en' ? bar.left + 95 : bar.right - 95, 0.5),
        );
      });
    }
  });

  group('chart', () {
    final start = DateTime(2026);

    test('runs from oldest to newest and keeps the latest points', () {
      final newestFirst = [
        for (var i = 39; i >= 0; i--)
          measurement(20 + i / 10, date: start.add(Duration(days: i))),
      ];
      final points = BMIChart.pointsFor(newestFirst);
      expect(points, hasLength(BMIChart.maxPoints));
      expect(points.last, newestFirst.first);
      expect(points.first.date.isBefore(points.last.date), isTrue);
    });

    testWidgets('needs two points, supports touch and zoom', (tester) async {
      final env = await TestEnvironment.create(tester);
      await env.show(BMIChart(history: [measurement(20)]));
      expect(find.byType(LineChart), findsNothing);

      await env.show(
        Center(
          child: BMIChart(
            history: [
              measurement(20, date: start),
              measurement(26, date: start.add(const Duration(days: 1))),
            ],
          ),
        ),
      );
      final chart = tester.widget<LineChart>(find.byType(LineChart));
      expect(chart.data.lineTouchData.enabled, isTrue);
      expect(chart.transformationConfig.scaleAxis, FlScaleAxis.horizontal);
      expect(chart.transformationConfig.scaleEnabled, isTrue);
      final tooltip = chart.data.lineTouchData.touchTooltipData.getTooltipItems(
        [LineBarSpot(chart.data.lineBarsData.single, 0, const FlSpot(1, 26))],
      ).single!;
      expect(tooltip.text, '26.0');
      expect(tooltip.children!.single.toPlainText(), contains('Jan 2, 2026'));
    });
  });

  testWidgets('settings rows act on a tap anywhere', (tester) async {
    final env = await TestEnvironment.create(tester);
    bool? toggled;
    var pressed = false;
    await env.show(
      Scaffold(
        body: Column(
          children: [
            SettingsTile.toggle(
              icon: Icons.volume_up,
              title: 'Sound',
              value: true,
              onChanged: (value) => toggled = value,
            ),
            SettingsTile.action(
              icon: Icons.info,
              title: 'Action',
              onTap: () => pressed = true,
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Sound'));
    await tester.tap(find.text('Action'));
    expect(toggled, isFalse);
    expect(pressed, isTrue);
  });
}

import 'package:bmi_calculator/core/app_info.dart';
import 'package:bmi_calculator/core/widgets/particle_background.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_app.dart';

void main() {
  const tall = Size(412, 1400);

  testWidgets('lists every setting', (tester) async {
    final env = await TestEnvironment.create(tester, size: tall);
    await env.startApp(location: '/settings');
    final l10n = env.l10n;
    for (final text in [
      l10n.appearance,
      l10n.theme,
      l10n.language,
      l10n.audioHaptics,
      l10n.enableSound,
      l10n.enableHaptic,
      l10n.visualEffects,
      l10n.enableParticles,
      l10n.clearHistory,
      l10n.about,
      l10n.version,
      AppInfo.version,
      l10n.developer,
      l10n.privacyPolicy,
      l10n.licenses,
    ]) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
  });

  testWidgets('theme and language apply at once and are saved', (tester) async {
    final env = await TestEnvironment.create(tester, size: tall);
    await env.startApp(location: '/settings');
    await tester.tap(find.byType(DropdownButton<ThemeMode>));
    await env.settle(6);
    await tester.tap(find.text(env.l10n.lightMode).last);
    await env.settle(8);
    final context = tester.element(find.byType(ListView));
    expect(Theme.of(context).brightness, Brightness.light);
    expect(env.preferences.getThemeMode(), ThemeMode.light);

    await tester.tap(find.byType(DropdownButton<String>));
    await env.settle(6);
    await tester.tap(find.text(env.l10n.arabic).last);
    await env.settle(8);
    expect(env.preferences.getLocale(), const Locale('ar'));
    expect(find.text('الإعدادات'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(ListView))),
      TextDirection.rtl,
    );
  });

  testWidgets('switches apply at once and are saved', (tester) async {
    final env = await TestEnvironment.create(tester, size: tall);
    await env.startApp(location: '/settings');
    expect(find.byType(ParticleBackground), findsOneWidget);

    await tester.tap(find.text(env.l10n.enableParticles));
    await env.settle(4);
    expect(env.preferences.isParticlesEnabled(), isFalse);
    expect(find.byType(ParticleBackground), findsNothing);

    await tester.tap(find.text(env.l10n.enableSound));
    await env.settle(4);
    expect(env.preferences.isSoundEnabled(), isFalse);

    await tester.tap(find.text(env.l10n.enableHaptic));
    await env.settle(4);
    expect(env.preferences.isHapticEnabled(), isFalse);
  });

  testWidgets('clears the history only after a confirmation', (tester) async {
    final env = await TestEnvironment.create(
      tester,
      size: tall,
      history: [measurement(22)],
    );
    final repository = env.history as FakeHistoryRepository;
    await env.startApp(location: '/settings');
    await tester.tap(find.text(env.l10n.clearHistory));
    await env.settle(6);
    await tester.tap(find.text(env.l10n.cancel));
    await env.settle(6);
    expect(repository.items, hasLength(1));

    await tester.tap(find.text(env.l10n.clearHistory));
    await env.settle(6);
    await tester.tap(find.widgetWithText(FilledButton, env.l10n.delete));
    await env.settle(6);
    expect(repository.items, isEmpty);
    expect(find.text(env.l10n.historyCleared), findsOneWidget);
  });

  testWidgets('shows the privacy policy', (tester) async {
    final env = await TestEnvironment.create(tester, size: tall);
    await env.startApp(location: '/settings');
    await tester.tap(find.text(env.l10n.privacyPolicy));
    await env.settle(6);
    expect(find.text(env.l10n.privacyPolicyBody), findsOneWidget);
    await tester.tap(find.text(env.l10n.close));
    await env.settle(6);
    expect(find.text(env.l10n.privacyPolicyBody), findsNothing);
  });
}

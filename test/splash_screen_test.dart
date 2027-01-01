import 'package:bmi_calculator/core/widgets/particle_background.dart';
import 'package:bmi_calculator/features/bmi/presentation/screens/input_page.dart';
import 'package:bmi_calculator/features/splash/presentation/screens/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_app.dart';

void main() {
  for (final locale in ['en', 'ar']) {
    testWidgets('shows the brand, then opens the app ($locale)', (
      tester,
    ) async {
      final env = await TestEnvironment.create(
        tester,
        locale: locale,
        reduceMotion: false,
      );
      await env.startApp(location: '/splash');

      expect(find.byIcon(Icons.monitor_weight_outlined), findsOneWidget);
      expect(find.text(env.l10n.appName), findsOneWidget);
      expect(find.text(env.l10n.premiumEdition), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final particles = tester.widget<ParticleBackground>(
        find.byType(ParticleBackground),
      );
      expect(particles.count, 80);
      expect(particles.opacity, 0.3);
      expect(env.sounds, ['sounds/launch.wav']);
      expect(env.haptics, ['lightImpact']);

      await env.settle(15);
      expect(find.byType(SplashScreen), findsNothing);
      expect(find.byType(InputPage), findsOneWidget);
    });
  }
}

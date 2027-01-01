import 'package:bmi_calculator/core/data/preferences_repository.dart';
import 'package:bmi_calculator/core/services/haptic_service.dart';
import 'package:bmi_calculator/core/services/shake_detector.dart';
import 'package:bmi_calculator/core/services/sound_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  late PreferencesRepository preferences;
  late ProviderContainer container;
  final pulses = <String>[];
  final sounds = <String>[];

  setUp(() async {
    pulses.clear();
    sounds.clear();
    SharedPreferences.setMockInitialValues({});
    preferences = PreferencesRepository(await SharedPreferences.getInstance());
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        pulses.add('${call.arguments}'.split('.').last);
        return null;
      },
    );
    container = ProviderContainer(
      overrides: [
        preferencesRepositoryProvider.overrideWithValue(preferences),
        soundServiceProvider.overrideWith(
          (ref) => SoundService(ref, player: (a) async => sounds.add(a)),
        ),
      ],
    );
    addTearDown(container.dispose);
  });

  group('haptics', () {
    HapticService service() => container.read(hapticServiceProvider);

    test('offers light, medium and heavy pulses', () async {
      await service().lightImpact();
      await service().mediumImpact();
      await service().heavyImpact();
      expect(pulses, ['lightImpact', 'mediumImpact', 'heavyImpact']);
    });

    test('success rises over three pulses, 100 ms apart', () async {
      final watch = Stopwatch()..start();
      await service().successNotification();
      expect(pulses, ['lightImpact', 'mediumImpact', 'heavyImpact']);
      expect(watch.elapsedMilliseconds, greaterThanOrEqualTo(195));
    });

    test('an error gives two pulses', () async {
      await service().errorNotification();
      expect(pulses, hasLength(2));
    });

    test('stay silent when switched off', () async {
      await preferences.setHapticEnabled(false);
      await service().lightImpact();
      await service().successNotification();
      await service().errorNotification();
      expect(pulses, isEmpty);
    });
  });

  group('sounds', () {
    SoundService service() => container.read(soundServiceProvider);

    test('each action plays its own file', () async {
      await service().playTap();
      await service().playSuccess();
      await service().playWarning();
      await service().playCalculate();
      await service().playSlide();
      await service().playLaunch();
      await service().playIncrement();
      await service().playDecrement();
      expect(sounds, SoundService.assets);
    });

    test('stay silent when switched off', () async {
      await preferences.setSoundEnabled(false);
      await service().playTap();
      expect(sounds, isEmpty);
    });

    test('a fast slide does not flood the player', () async {
      for (var i = 0; i < 20; i++) {
        await service().playSlide();
      }
      expect(sounds.length, lessThan(5));
    });

    test('a player failure is not fatal', () async {
      final failing = ProviderContainer(
        overrides: [
          preferencesRepositoryProvider.overrideWithValue(preferences),
          soundServiceProvider.overrideWith(
            (ref) => SoundService(ref, player: (_) => throw StateError('no')),
          ),
        ],
      );
      addTearDown(failing.dispose);
      await failing.read(soundServiceProvider).playTap();
    });
  });

  group('shake detector', () {
    final start = DateTime(2026);
    DateTime at(int ms) => start.add(Duration(milliseconds: ms));
    const strong = (x: 20.0, y: 0.0, z: 0.0);
    const weak = (x: 2.0, y: 2.0, z: 2.0);

    test('needs several strong movements close together', () {
      final detector = ShakeDetector();
      expect(detector.add(strong, at(0)), isFalse);
      expect(detector.add(weak, at(100)), isFalse);
      expect(detector.add(strong, at(200)), isFalse);
      expect(detector.add(strong, at(400)), isTrue);
    });

    test('ignores slow or gentle movement', () {
      final detector = ShakeDetector();
      for (var i = 0; i < 10; i++) {
        expect(detector.add(strong, at(i * 1000)), isFalse);
        expect(detector.add(weak, at(i * 1000 + 10)), isFalse);
      }
    });

    test('rests after a shake', () {
      final detector = ShakeDetector();
      var shakes = 0;
      for (var ms = 0; ms < 1900; ms += 50) {
        if (detector.add(strong, at(ms))) shakes++;
      }
      expect(shakes, 1);
    });
  });
}

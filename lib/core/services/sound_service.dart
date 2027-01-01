import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bmi_calculator/core/data/preferences_repository.dart';

/// Plays a bundled sound. Replaced in tests, where no audio plugin exists.
typedef SoundPlayer = Future<void> Function(String asset);

/// Short interface sounds that respect the mute setting and silent mode.
class SoundService {
  SoundService(this._ref, {SoundPlayer? player}) : _customPlayer = player;

  final Ref _ref;
  final SoundPlayer? _customPlayer;
  AudioPlayer? _player;
  DateTime _lastSlide = DateTime.fromMillisecondsSinceEpoch(0);

  /// Every sound the app uses, relative to `assets/`.
  static const List<String> assets = [
    'sounds/tap.wav',
    'sounds/success.wav',
    'sounds/warning.wav',
    'sounds/calculate.wav',
    'sounds/slide.wav',
    'sounds/launch.wav',
    'sounds/increment.wav',
    'sounds/decrement.wav',
  ];

  bool get _isEnabled =>
      _ref.read(preferencesRepositoryProvider).isSoundEnabled();

  /// Sonification on Android and the ambient category on iOS both follow the
  /// device's silent switch and never interrupt the user's own audio.
  static final AudioContext _context = AudioContext(
    android: const AudioContextAndroid(
      contentType: AndroidContentType.sonification,
      usageType: AndroidUsageType.assistanceSonification,
      audioFocus: AndroidAudioFocus.none,
    ),
    iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
  );

  Future<AudioPlayer> _preparePlayer() async {
    final existing = _player;
    if (existing != null) return existing;
    final player = _player = AudioPlayer();
    await player.setAudioContext(_context);
    await player.setVolume(0.3);
    return player;
  }

  Future<void> _play(String asset) async {
    if (!_isEnabled) return;
    try {
      final custom = _customPlayer;
      if (custom != null) return await custom(asset);
      final player = await _preparePlayer();
      await player.stop();
      await player.play(AssetSource(asset));
    } catch (error) {
      // Sound is decoration: browsers, for one, block it until the first tap.
      debugPrint('Could not play $asset: $error');
    }
  }

  Future<void> playTap() => _play('sounds/tap.wav');
  Future<void> playSuccess() => _play('sounds/success.wav');
  Future<void> playWarning() => _play('sounds/warning.wav');
  Future<void> playCalculate() => _play('sounds/calculate.wav');
  Future<void> playLaunch() => _play('sounds/launch.wav');
  Future<void> playIncrement() => _play('sounds/increment.wav');
  Future<void> playDecrement() => _play('sounds/decrement.wav');

  /// Slider tick, limited so that a fast drag does not flood the player.
  Future<void> playSlide() async {
    final now = DateTime.now();
    if (now.difference(_lastSlide) < const Duration(milliseconds: 50)) return;
    _lastSlide = now;
    await _play('sounds/slide.wav');
  }

  void dispose() {
    _player?.dispose();
  }
}

final soundServiceProvider = Provider<SoundService>((ref) {
  final service = SoundService(ref);
  ref.onDispose(service.dispose);
  return service;
});

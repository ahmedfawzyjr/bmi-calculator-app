import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bmi_calculator/core/data/preferences_repository.dart';
import 'package:bmi_calculator/features/bmi/data/models/bmi_history.dart';
import 'package:bmi_calculator/features/bmi/data/repositories/history_repository.dart';
import 'package:bmi_calculator/features/bmi/domain/bmi_statistics.dart';
import 'package:bmi_calculator/features/bmi/domain/gender.dart';
import 'package:bmi_calculator/features/bmi/domain/history_range.dart';

// --- Input ---
final genderProvider = StateProvider<Gender?>((ref) => null);
final heightProvider = StateProvider<int>((ref) => 180);
final weightProvider = StateProvider<int>((ref) => 60);
final ageProvider = StateProvider<int>((ref) => 20);

/// Returns every input to its default.
void resetInputs(WidgetRef ref) {
  ref
    ..invalidate(genderProvider)
    ..invalidate(heightProvider)
    ..invalidate(weightProvider)
    ..invalidate(ageProvider);
}

// --- History ---
final historyRepositoryProvider = Provider((ref) => HistoryRepository());

/// All measurements, newest first.
final historyProvider = FutureProvider<List<BMIHistory>>(
  (ref) => ref.watch(historyRepositoryProvider).getHistory(),
);

final historyRangeProvider = StateProvider.autoDispose<HistoryRange>(
  (ref) => HistoryRange.all,
);

/// Measurements within the selected period, newest first.
final filteredHistoryProvider =
    Provider.autoDispose<AsyncValue<List<BMIHistory>>>((ref) {
      final range = ref.watch(historyRangeProvider);
      return ref
          .watch(historyProvider)
          .whenData((history) => HistoryRepository.filter(history, range));
    });

/// Summary of the selected period.
final bmiStatisticsProvider = Provider.autoDispose<BMIStatistics>(
  (ref) => BMIStatistics.from(
    ref.watch(filteredHistoryProvider).valueOrNull ?? const [],
  ),
);

// --- Theme ---
class ThemeNotifier extends StateNotifier<ThemeMode> {
  final PreferencesRepository _repository;

  ThemeNotifier(this._repository) : super(_repository.getThemeMode());

  Future<void> toggleTheme() async {
    final newMode = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    state = newMode;
    await _repository.setThemeMode(newMode);
  }

  Future<void> setTheme(ThemeMode mode) async {
    state = mode;
    await _repository.setThemeMode(mode);
  }
}

final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeMode>((ref) {
  final repository = ref.watch(preferencesRepositoryProvider);
  return ThemeNotifier(repository);
});

// --- Language ---
class LocaleNotifier extends StateNotifier<Locale> {
  final PreferencesRepository _repository;

  LocaleNotifier(this._repository) : super(_repository.getLocale());

  Future<void> setLocale(Locale locale) async {
    state = locale;
    await _repository.setLocale(locale);
  }

  Future<void> toggleLocale() async {
    final newLocale = state.languageCode == 'ar'
        ? const Locale('en')
        : const Locale('ar');
    state = newLocale;
    await _repository.setLocale(newLocale);
  }
}

final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((ref) {
  final repository = ref.watch(preferencesRepositoryProvider);
  return LocaleNotifier(repository);
});

// --- Other settings ---
class SettingsState {
  final bool soundEnabled;
  final bool hapticEnabled;
  final bool particlesEnabled;

  const SettingsState({
    required this.soundEnabled,
    required this.hapticEnabled,
    required this.particlesEnabled,
  });

  SettingsState copyWith({
    bool? soundEnabled,
    bool? hapticEnabled,
    bool? particlesEnabled,
  }) {
    return SettingsState(
      soundEnabled: soundEnabled ?? this.soundEnabled,
      hapticEnabled: hapticEnabled ?? this.hapticEnabled,
      particlesEnabled: particlesEnabled ?? this.particlesEnabled,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  final PreferencesRepository _repository;

  SettingsNotifier(this._repository)
    : super(
        SettingsState(
          soundEnabled: _repository.isSoundEnabled(),
          hapticEnabled: _repository.isHapticEnabled(),
          particlesEnabled: _repository.isParticlesEnabled(),
        ),
      );

  Future<void> setSoundEnabled(bool enabled) async {
    state = state.copyWith(soundEnabled: enabled);
    await _repository.setSoundEnabled(enabled);
  }

  Future<void> setHapticEnabled(bool enabled) async {
    state = state.copyWith(hapticEnabled: enabled);
    await _repository.setHapticEnabled(enabled);
  }

  Future<void> setParticlesEnabled(bool enabled) async {
    state = state.copyWith(particlesEnabled: enabled);
    await _repository.setParticlesEnabled(enabled);
  }
}

final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>(
  (ref) {
    final repository = ref.watch(preferencesRepositoryProvider);
    return SettingsNotifier(repository);
  },
);

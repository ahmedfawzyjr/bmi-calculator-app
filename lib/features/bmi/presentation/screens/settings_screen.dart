import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:bmi_calculator/core/app_info.dart';
import 'package:bmi_calculator/core/services/haptic_service.dart';
import 'package:bmi_calculator/core/services/sound_service.dart';
import 'package:bmi_calculator/core/theme/app_theme.dart';
import 'package:bmi_calculator/core/utils/number_formatter.dart';
import 'package:bmi_calculator/core/widgets/animated_background.dart';
import 'package:bmi_calculator/core/widgets/pressable.dart';
import 'package:bmi_calculator/core/widgets/glass_card.dart';
import 'package:bmi_calculator/features/bmi/presentation/providers/bmi_providers.dart';
import 'package:bmi_calculator/features/bmi/presentation/screens/history_screen.dart';
import 'package:bmi_calculator/l10n/generated/app_localizations.dart';
import 'package:bmi_calculator/shared/widgets/settings_tile.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);

    // Runs after the change, so turning sound or haptics on gives a sample.
    Future<void> change(Future<void> Function() apply) async {
      await apply();
      ref.read(hapticServiceProvider).lightImpact();
      ref.read(soundServiceProvider).playTap();
    }

    final sections = [
      _Section(
        title: l10n.appearance,
        children: [
          SettingsTile.dropdown<ThemeMode>(
            icon: Icons.palette_rounded,
            title: l10n.theme,
            value: ref.watch(themeProvider),
            options: {
              ThemeMode.dark: l10n.darkMode,
              ThemeMode.light: l10n.lightMode,
              ThemeMode.system: l10n.systemMode,
            },
            onChanged: (mode) =>
                change(() => ref.read(themeProvider.notifier).setTheme(mode)),
          ),
          SettingsTile.dropdown<String>(
            icon: Icons.language_rounded,
            title: l10n.language,
            value: ref.watch(localeProvider).languageCode,
            options: {'ar': l10n.arabic, 'en': l10n.english},
            onChanged: (code) => change(
              () => ref.read(localeProvider.notifier).setLocale(Locale(code)),
            ),
          ),
        ],
      ),
      _Section(
        title: l10n.audioHaptics,
        children: [
          SettingsTile.toggle(
            icon: Icons.volume_up_rounded,
            title: l10n.enableSound,
            value: settings.soundEnabled,
            onChanged: (on) => change(
              () => ref.read(settingsProvider.notifier).setSoundEnabled(on),
            ),
          ),
          SettingsTile.toggle(
            icon: Icons.vibration_rounded,
            title: l10n.enableHaptic,
            value: settings.hapticEnabled,
            onChanged: (on) => change(
              () => ref.read(settingsProvider.notifier).setHapticEnabled(on),
            ),
          ),
        ],
      ),
      _Section(
        title: l10n.visualEffects,
        children: [
          SettingsTile.toggle(
            icon: Icons.bubble_chart_rounded,
            title: l10n.enableParticles,
            value: settings.particlesEnabled,
            onChanged: (on) => change(
              () => ref.read(settingsProvider.notifier).setParticlesEnabled(on),
            ),
          ),
        ],
      ),
      _Section(
        title: l10n.history,
        children: [
          SettingsTile.action(
            icon: Icons.delete_sweep_rounded,
            title: l10n.clearHistory,
            color: context.palette.obese,
            onTap: () => confirmClearHistory(context, ref),
          ),
        ],
      ),
      _Section(
        title: l10n.about,
        children: [
          SettingsTile.action(
            icon: Icons.info_outline_rounded,
            title: l10n.version,
            value: context.digits(AppInfo.version),
          ),
          SettingsTile.action(
            icon: Icons.person_outline_rounded,
            title: l10n.developer,
            value: AppInfo.developer,
          ),
          SettingsTile.action(
            icon: Icons.privacy_tip_outlined,
            title: l10n.privacyPolicy,
            onTap: () => _showPrivacyPolicy(context),
          ),
          SettingsTile.action(
            icon: Icons.description_outlined,
            title: l10n.licenses,
            onTap: () => showLicensePage(
              context: context,
              applicationName: l10n.appName,
              applicationVersion: AppInfo.version,
            ),
          ),
        ],
      ),
    ];

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: Text(l10n.settings),
        leading: Bounce(
          child: IconButton(
            tooltip: l10n.back,
            icon: const Icon(Icons.arrow_back_ios_new_rounded),
            onPressed: () {
              ref.read(soundServiceProvider).playTap();
              ref.read(hapticServiceProvider).lightImpact();
              context.pop();
            },
          ),
        ),
      ),
      body: AnimatedBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppTheme.maxContentWidth,
              ),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final (i, section) in sections.indexed)
                    section
                        .animate(delay: AppAnimations.stagger * i)
                        .fadeIn()
                        .slideY(begin: 0.1, curve: AppAnimations.defaultCurve),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showPrivacyPolicy(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.privacyPolicy),
        content: SingleChildScrollView(child: Text(l10n.privacyPolicyBody)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: AppTypography.labelLarge(
                  context.isArabic,
                  palette.textSecondary,
                ).copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          GlassCard(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                for (final (i, child) in children.indexed) ...[
                  if (i > 0) const Divider(height: 1),
                  child,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

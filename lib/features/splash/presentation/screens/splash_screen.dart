import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import 'package:bmi_calculator/core/services/haptic_service.dart';
import 'package:bmi_calculator/core/services/sound_service.dart';
import 'package:bmi_calculator/core/theme/app_theme.dart';
import 'package:bmi_calculator/core/widgets/animated_background.dart';
import 'package:bmi_calculator/l10n/generated/app_localizations.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  static const Duration duration = Duration(seconds: 3);

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _rotation = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );
  late final AnimationController _scale = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );
  late final Timer _navigation;

  @override
  void initState() {
    super.initState();
    _scale
      ..addStatusListener((status) {
        if (status.isCompleted) ref.read(hapticServiceProvider).lightImpact();
      })
      ..forward();
    ref.read(soundServiceProvider).playLaunch();
    _navigation = Timer(SplashScreen.duration, () => context.go('/'));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!context.reduceMotion && !_rotation.isAnimating) _rotation.repeat();
  }

  @override
  void dispose() {
    _navigation.cancel();
    _rotation.dispose();
    _scale.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final isArabic = context.isArabic;
    final title = Text(
      l10n.appName,
      textAlign: TextAlign.center,
      style: AppTypography.headlineLarge(isArabic, palette.textPrimary),
    );

    return Scaffold(
      body: AnimatedBackground(
        particleCount: 80,
        particleOpacity: 0.3,
        interactive: true,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                RepaintBoundary(
                  child: AnimatedBuilder(
                    animation: _rotation,
                    builder: (context, child) => Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001)
                        ..rotateY(_rotation.value * 2 * math.pi),
                      child: child,
                    ),
                    child: ScaleTransition(
                      scale: CurvedAnimation(
                        parent: _scale,
                        curve: Curves.elasticOut,
                      ),
                      child: const _Logo(),
                    ),
                  ),
                ),
                const SizedBox(height: 48),
                (context.reduceMotion
                        ? title
                        : Shimmer.fromColors(
                            baseColor: palette.textPrimary,
                            highlightColor: palette.underweight,
                            period: const Duration(seconds: 2),
                            child: title,
                          ))
                    .animate()
                    .fadeIn(delay: 500.ms, duration: 600.ms)
                    .slideY(begin: 0.3, curve: AppAnimations.defaultCurve),
                const SizedBox(height: 12),
                Text(
                      l10n.premiumEdition,
                      style: AppTypography.bodyLarge(
                        isArabic,
                        palette.textSecondary,
                      ).copyWith(letterSpacing: isArabic ? null : 3),
                    )
                    .animate()
                    .fadeIn(delay: 800.ms, duration: 600.ms)
                    .slideY(begin: 0.3, curve: AppAnimations.defaultCurve),
                const SizedBox(height: 72),
                SizedBox.square(
                  dimension: 40,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    semanticsLabel: l10n.loading,
                    color: AppColors.hotPink.withValues(alpha: 0.7),
                  ),
                ).animate().fadeIn(delay: 1200.ms, duration: 400.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.hotPink, AppColors.pinkLight],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.hotPink.withValues(alpha: 0.5),
            blurRadius: 30,
            spreadRadius: 5,
          ),
          BoxShadow(
            color: AppColors.hotPink.withValues(alpha: 0.3),
            blurRadius: 60,
            spreadRadius: 10,
          ),
        ],
      ),
      child: const Icon(
        Icons.monitor_weight_outlined,
        color: Colors.white,
        size: 60,
      ),
    );
  }
}

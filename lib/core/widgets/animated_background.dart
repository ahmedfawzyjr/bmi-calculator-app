import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bmi_calculator/core/theme/app_theme.dart';
import 'package:bmi_calculator/core/widgets/particle_background.dart';
import 'package:bmi_calculator/features/bmi/presentation/providers/bmi_providers.dart';

/// Screen backdrop: a slowly turning gradient, drifting light orbs and, when
/// enabled in Settings, particles.
class AnimatedBackground extends ConsumerStatefulWidget {
  const AnimatedBackground({
    super.key,
    required this.child,
    this.particleCount = 40,
    this.particleOpacity = 0.15,
    this.interactive = false,
  });

  final Widget child;
  final int particleCount;
  final double particleOpacity;

  /// Whether touches scatter the particles.
  final bool interactive;

  @override
  ConsumerState<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends ConsumerState<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _drift.stop();
    } else if (!_drift.isAnimating) {
      _drift.repeat();
    }
  }

  @override
  void dispose() {
    _drift.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showParticles = ref.watch(
      settingsProvider.select((s) => s.particlesEnabled),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: CustomPaint(
            painter: _BackdropPainter(_drift, context.palette),
          ),
        ),
        if (showParticles)
          ParticleBackground(
            count: widget.particleCount,
            opacity: widget.particleOpacity,
            interactive: widget.interactive,
            child: widget.child,
          )
        else
          widget.child,
      ],
    );
  }
}

class _BackdropPainter extends CustomPainter {
  _BackdropPainter(this.drift, this.palette) : super(repaint: drift);

  final Animation<double> drift;
  final AppPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final turn = drift.value * 2 * math.pi;
    final sway = math.sin(turn) * 0.5;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment(-sway, -1),
          end: Alignment(sway, 1),
          colors: [palette.background, palette.backgroundEnd],
        ).createShader(rect),
    );

    // High contrast uses flat backgrounds.
    if (palette.background == palette.backgroundEnd) return;
    void orb(Color color, double x, double y, double phase) {
      final center = Offset(
        size.width * (x + 0.08 * math.cos(turn + phase)),
        size.height * (y + 0.05 * math.sin(turn + phase)),
      );
      final radius = size.shortestSide * 0.45;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [color.withValues(alpha: 0.1), color.withValues(alpha: 0)],
          ).createShader(Rect.fromCircle(center: center, radius: radius)),
      );
    }

    orb(AppColors.hotPink, 0.1, 0.2, 0);
    orb(AppColors.electricCyan, 0.95, 0.5, 2);
    orb(AppColors.femalePurple, 0.3, 0.9, 4);
  }

  @override
  bool shouldRepaint(_BackdropPainter old) => old.palette != palette;
}

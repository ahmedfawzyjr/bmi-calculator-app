import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:bmi_calculator/core/theme/app_theme.dart';

class Particle {
  Particle({
    required this.position,
    required this.velocity,
    required this.radius,
    required this.color,
  });

  Offset position;

  /// Pixels per second.
  Offset velocity;
  final double radius;
  final Color color;
}

/// Simulation behind [ParticleBackground], free of widgets.
class ParticleSystem {
  ParticleSystem({
    required this.size,
    required int count,
    required this.colors,
    math.Random? random,
  }) : _random = random ?? math.Random() {
    particles = List.generate(count, (_) => _spawn());
  }

  /// Speed range, in units of [_unit] pixels per second.
  static const double minSpeed = 0.5;
  static const double maxSpeed = 2;
  static const double _unit = 15;
  static const double repelRadius = 100;

  final List<Color> colors;
  final math.Random _random;
  Size size;
  late final List<Particle> particles;

  Particle _spawn() {
    final angle = _random.nextDouble() * 2 * math.pi;
    final speed =
        (minSpeed + _random.nextDouble() * (maxSpeed - minSpeed)) * _unit;
    return Particle(
      position: Offset(
        _random.nextDouble() * size.width,
        _random.nextDouble() * size.height,
      ),
      velocity: Offset.fromDirection(angle, speed),
      radius: 1 + _random.nextDouble() * 3,
      color: colors[_random.nextInt(colors.length)],
    );
  }

  void update(double seconds) {
    for (final p in particles) {
      // Bleed off the extra speed that a touch adds.
      if (p.velocity.distance > maxSpeed * _unit) {
        p.velocity *= math.pow(0.2, seconds).toDouble();
      }
      var next = p.position + p.velocity * seconds;
      var velocity = p.velocity;
      if (next.dx < 0 || next.dx > size.width) {
        velocity = Offset(-velocity.dx, velocity.dy);
        next = Offset(next.dx.clamp(0, size.width), next.dy);
      }
      if (next.dy < 0 || next.dy > size.height) {
        velocity = Offset(velocity.dx, -velocity.dy);
        next = Offset(next.dx, next.dy.clamp(0, size.height));
      }
      p
        ..position = next
        ..velocity = velocity;
    }
  }

  /// Pushes particles near [point] away from it.
  void repel(Offset point) {
    for (final p in particles) {
      final away = p.position - point;
      final distance = away.distance;
      if (distance == 0 || distance > repelRadius) continue;
      p.velocity += away / distance * (1 - distance / repelRadius) * 300;
    }
  }
}

/// Drifting dots that scatter when touched. Paints straight to the canvas, so
/// no widget rebuilds while it runs, and stands still when the system asks for
/// reduced motion.
class ParticleBackground extends StatefulWidget {
  const ParticleBackground({
    super.key,
    this.count = 80,
    this.opacity = 0.3,
    this.interactive = true,
    this.child,
  });

  final int count;
  final double opacity;
  final bool interactive;
  final Widget? child;

  static const List<Color> colors = [
    AppColors.hotPink,
    AppColors.electricCyan,
    AppColors.neonGreen,
  ];

  @override
  State<ParticleBackground> createState() => ParticleBackgroundState();
}

@visibleForTesting
class ParticleBackgroundState extends State<ParticleBackground>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_onTick);
  final ValueNotifier<Duration> _frame = ValueNotifier(Duration.zero);
  ParticleSystem? system;

  void _onTick(Duration elapsed) {
    // Cap the step so that a dropped frame does not teleport particles.
    final seconds = math.min(
      (elapsed - _frame.value).inMicroseconds / 1e6,
      0.05,
    );
    system?.update(seconds);
    _frame.value = elapsed;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _ticker.stop();
    } else if (!_ticker.isActive) {
      _frame.value = Duration.zero;
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: widget.interactive
          ? (event) => system?.repel(event.localPosition)
          : null,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = constraints.biggest;
                (system ??= ParticleSystem(
                  size: size,
                  count: widget.count,
                  colors: ParticleBackground.colors,
                )).size = size;
                return CustomPaint(
                  painter: _ParticlePainter(system!, widget.opacity, _frame),
                );
              },
            ),
          ),
          if (widget.child case final child?) child,
        ],
      ),
    );
  }
}

class _ParticlePainter extends CustomPainter {
  _ParticlePainter(this.system, this.opacity, Listenable frame)
    : super(repaint: frame);

  final ParticleSystem system;
  final double opacity;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (final p in system.particles) {
      paint.color = p.color.withValues(alpha: opacity);
      canvas.drawCircle(p.position, p.radius, paint);
    }
  }

  @override
  bool shouldRepaint(_ParticlePainter old) =>
      old.system != system || old.opacity != opacity;
}

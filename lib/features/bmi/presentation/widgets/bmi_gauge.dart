import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:bmi_calculator/core/theme/app_theme.dart';
import 'package:bmi_calculator/features/bmi/domain/bmi_category.dart';
import 'package:bmi_calculator/features/bmi/presentation/widgets/bmi_scale.dart';

/// Dial whose needle swings from the start of the scale to [bmiValue].
class BMIGauge extends StatelessWidget {
  const BMIGauge({super.key, required this.bmiValue, required this.category});

  final double bmiValue;
  final BMICategory category;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: BMIScale.fraction(bmiValue)),
          duration: const Duration(milliseconds: 1500),
          curve: Curves.elasticOut,
          builder: (context, position, _) => CustomPaint(
            size: const Size(260, 210),
            painter: _BMIGaugePainter(
              position: position,
              categoryColor: palette.category(category),
              palette: palette,
            ),
          ),
        ),
      ),
    );
  }
}

class _BMIGaugePainter extends CustomPainter {
  _BMIGaugePainter({
    required this.position,
    required this.categoryColor,
    required this.palette,
  });

  static const double _startAngle = math.pi * 0.75;
  static const double _sweep = math.pi * 1.5;

  /// Needle position on the scale; the elastic curve overshoots 0–1 briefly.
  final double position;
  final Color categoryColor;
  final AppPalette palette;

  static double _angleAt(double fraction) =>
      _startAngle + _sweep * fraction.clamp(-0.03, 1.03);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.58);
    final radius = size.width / 2 - 26;
    _drawSegments(canvas, center, radius);
    _drawTicks(canvas, center, radius);
    _drawNeedle(canvas, center, radius);
    _drawCenterCap(canvas, center);
  }

  void _drawSegments(Canvas canvas, Offset center, double radius) {
    var start = 0.0;
    for (final (color, end) in BMIScale.segments) {
      final stop = BMIScale.fraction(end);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        _angleAt(start),
        _sweep * (stop - start),
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 16,
      );
      start = stop;
    }
  }

  void _drawTicks(Canvas canvas, Offset center, double radius) {
    final paint = Paint()
      ..color = palette.textSecondary
      ..strokeWidth = 2;
    for (var i = 0; i <= 6; i++) {
      final direction = Offset.fromDirection(_angleAt(i / 6));
      canvas.drawLine(
        center + direction * (radius + 12),
        center + direction * (radius + 19),
        paint,
      );
    }
  }

  void _drawNeedle(Canvas canvas, Offset center, double radius) {
    final angle = _angleAt(position);

    // Needle shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);

    final shadowEnd =
        center +
        Offset(
          math.cos(angle) * (radius - 10) + 3,
          math.sin(angle) * (radius - 10) + 3,
        );
    canvas.drawLine(center, shadowEnd, shadowPaint..strokeWidth = 4);

    // Needle glow
    final glowPaint = Paint()
      ..color = categoryColor.withValues(alpha: 0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8)
      ..strokeWidth = 6;

    final needleEnd =
        center +
        Offset(
          math.cos(angle) * (radius - 10),
          math.sin(angle) * (radius - 10),
        );
    canvas.drawLine(center, needleEnd, glowPaint);

    // Main needle
    final needlePaint = Paint()
      ..color = AppColors.hotPink
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(center, needleEnd, needlePaint);
  }

  void _drawCenterCap(Canvas canvas, Offset center) {
    // Outer glow
    final glowPaint = Paint()
      ..color = AppColors.hotPink.withValues(alpha: 0.5)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(center, 15, glowPaint);

    // Main cap
    final capPaint = Paint()
      ..color = palette.surface
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 12, capPaint);

    // Inner highlight
    final highlightPaint = Paint()..color = AppColors.hotPink;
    canvas.drawCircle(center, 6, highlightPaint);
  }

  @override
  bool shouldRepaint(covariant _BMIGaugePainter old) =>
      old.position != position ||
      old.categoryColor != categoryColor ||
      old.palette != palette;
}

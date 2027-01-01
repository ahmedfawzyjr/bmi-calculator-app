import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:bmi_calculator/core/theme/app_theme.dart';

/// Frosted-glass card with a gradient border and an optional coloured glow.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.borderRadius = 20,
    this.blur = 20,
    this.glowColor,
    this.padding,
    this.margin = EdgeInsets.zero,
  });

  final Widget child;
  final double borderRadius;
  final double blur;

  /// When set, the card is highlighted with a glow of this colour.
  final Color? glowColor;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final glow = glowColor;
    final radius = BorderRadius.circular(borderRadius);

    return AnimatedContainer(
      duration: AppAnimations.normal,
      curve: AppAnimations.defaultCurve,
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          if (glow != null) ...[
            BoxShadow(color: glow.withValues(alpha: 0.25), blurRadius: 20),
            BoxShadow(color: glow.withValues(alpha: 0.12), blurRadius: 40),
          ],
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: CustomPaint(
            foregroundPainter: _GradientBorderPainter(
              radius: borderRadius,
              width: glow == null ? 1 : 2,
              colors: [
                glow?.withValues(alpha: 0.9) ?? palette.glassBorder,
                glow?.withValues(alpha: 0.3) ??
                    palette.glassBorder.withValues(
                      alpha: palette.glassBorder.a * 0.5,
                    ),
              ],
            ),
            child: DecoratedBox(
              // The solid layer keeps text readable over the glow.
              decoration: BoxDecoration(
                color: palette.surface.withValues(alpha: 0.85),
              ),
              child: Container(
                padding: padding,
                decoration: BoxDecoration(gradient: palette.glassGradient),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GradientBorderPainter extends CustomPainter {
  const _GradientBorderPainter({
    required this.radius,
    required this.width,
    required this.colors,
  });

  final double radius;
  final double width;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(width / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(radius)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_GradientBorderPainter old) =>
      old.width != width ||
      old.radius != radius ||
      old.colors[0] != colors[0] ||
      old.colors[1] != colors[1];
}

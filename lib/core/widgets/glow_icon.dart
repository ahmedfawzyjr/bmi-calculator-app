import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:bmi_calculator/core/theme/app_theme.dart';

enum GlowIconSize {
  small(24, 6),
  medium(48, 12),
  large(80, 20);

  const GlowIconSize(this.dimension, this.glow);

  final double dimension;
  final double glow;
}

/// Gradient-filled icon that grows and glows when [isActive].
class GlowIcon extends StatelessWidget {
  const GlowIcon(
    this.icon, {
    super.key,
    required this.colors,
    this.size = GlowIconSize.large,
    this.isActive = false,
  });

  final IconData icon;

  /// Two gradient stops used while active.
  final List<Color> colors;
  final GlowIconSize size;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final inactive = context.palette.textSecondary;
    return DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              if (isActive)
                BoxShadow(
                  color: colors.first.withValues(alpha: 0.35),
                  blurRadius: size.glow,
                ),
            ],
          ),
          child: ShaderMask(
            shaderCallback: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isActive ? colors : [inactive, inactive],
            ).createShader,
            // Some glyphs reach past their box; the mask must still cover them.
            child: Padding(
              padding: EdgeInsets.all(size.dimension * 0.15),
              child: Icon(icon, size: size.dimension, color: Colors.white),
            ),
          ),
        )
        .animate(target: isActive ? 1 : 0)
        .scaleXY(
          begin: 1,
          end: 1.2,
          duration: AppAnimations.slow,
          curve: Curves.elasticOut,
        );
  }
}

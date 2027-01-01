import 'package:flutter/material.dart';
import 'package:bmi_calculator/core/theme/app_theme.dart';

/// Soft raised surface: a dark shadow at the bottom right and a light one at
/// the top left. The shadows swap sides while [isPressed].
class NeumorphicContainer extends StatelessWidget {
  const NeumorphicContainer({
    super.key,
    required this.child,
    this.isPressed = false,
    this.shape = BoxShape.rectangle,
    this.borderRadius = 15,
    this.color,
    this.border,
    this.glowColor,
    this.width,
    this.height,
  });

  final Widget child;
  final bool isPressed;
  final BoxShape shape;
  final double borderRadius;
  final Color? color;
  final BoxBorder? border;

  /// Adds a coloured halo, e.g. while a button is held.
  final Color? glowColor;
  final double? width;
  final double? height;

  /// The two shadows for a state, exposed for tests.
  static List<BoxShadow> shadows(AppPalette palette, {required bool pressed}) {
    final distance = pressed ? -2.0 : 5.0;
    final blur = pressed ? 4.0 : 12.0;
    return [
      BoxShadow(
        color: palette.shadowDark,
        offset: Offset(distance, distance),
        blurRadius: blur,
      ),
      BoxShadow(
        color: palette.shadowLight,
        offset: Offset(-distance, -distance),
        blurRadius: blur,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final glow = glowColor;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color ?? palette.surface,
        shape: shape,
        borderRadius: shape == BoxShape.circle
            ? null
            : BorderRadius.circular(borderRadius),
        border: border,
        boxShadow: [
          ...shadows(palette, pressed: isPressed),
          if (glow != null)
            BoxShadow(
              color: glow.withValues(alpha: 0.5),
              blurRadius: 20,
              spreadRadius: 2,
            ),
        ],
      ),
      child: child,
    );
  }
}

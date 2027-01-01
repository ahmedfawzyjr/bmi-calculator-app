import 'package:flutter/material.dart';
import 'package:bmi_calculator/core/theme/app_theme.dart';
import 'package:bmi_calculator/core/widgets/neumorphic_container.dart';

/// Neumorphic card that tilts towards the finger.
///
/// It only listens to raw pointers, so taps, swipes and sliders inside or
/// around it keep working.
class Animated3DCard extends StatefulWidget {
  const Animated3DCard({
    super.key,
    required this.child,
    this.isSelected = false,
    this.selectionColor = AppColors.hotPink,
    this.maxTilt = 0.15,
    this.margin = const EdgeInsets.all(8),
  });

  final Widget child;
  final bool isSelected;
  final Color selectionColor;

  /// Radians at the edge of the card. Zero turns tilting off.
  final double maxTilt;
  final EdgeInsetsGeometry margin;

  @override
  State<Animated3DCard> createState() => _Animated3DCardState();
}

class _Animated3DCardState extends State<Animated3DCard> {
  /// Finger position relative to the centre, from -0.5 to 0.5 on each axis.
  Offset _tilt = Offset.zero;

  void _follow(PointerEvent event) {
    if (widget.maxTilt == 0 || context.reduceMotion) return;
    final size = context.size!;
    setState(() {
      _tilt = Offset(
        (event.localPosition.dx / size.width - 0.5).clamp(-0.5, 0.5),
        (event.localPosition.dy / size.height - 0.5).clamp(-0.5, 0.5),
      );
    });
  }

  void _release([PointerEvent? _]) {
    if (_tilt != Offset.zero) setState(() => _tilt = Offset.zero);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Listener(
      onPointerDown: _follow,
      onPointerMove: _follow,
      onPointerUp: _release,
      onPointerCancel: _release,
      child: AnimatedContainer(
        duration: AppAnimations.fast,
        margin: widget.margin,
        transformAlignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..rotateX(-_tilt.dy * 2 * widget.maxTilt)
          ..rotateY(_tilt.dx * 2 * widget.maxTilt),
        child: NeumorphicContainer(
          color: widget.isSelected ? palette.surface : palette.surfaceVariant,
          glowColor: widget.isSelected
              ? widget.selectionColor.withValues(alpha: 0.5)
              : null,
          border: Border.all(
            width: 2,
            color: widget.isSelected
                ? widget.selectionColor.withValues(alpha: 0.7)
                : palette.glassBorder.withValues(
                    alpha: palette.glassBorder.a * 0.4,
                  ),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

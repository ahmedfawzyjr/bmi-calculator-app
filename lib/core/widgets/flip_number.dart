import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:bmi_calculator/core/theme/app_theme.dart';

/// Text that flips over its horizontal axis whenever it changes.
class FlipNumber extends StatelessWidget {
  const FlipNumber(this.text, {super.key, this.style});

  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppAnimations.fast,
      // Drop the outgoing value at once: on a fast drag they would pile up.
      reverseDuration: Duration.zero,
      transitionBuilder: (child, animation) => AnimatedBuilder(
        animation: animation,
        builder: (context, child) => Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.002)
            ..rotateX((1 - animation.value) * math.pi / 2),
          child: child,
        ),
        child: child,
      ),
      child: Text(text, key: ValueKey(text), style: style, maxLines: 1),
    );
  }
}

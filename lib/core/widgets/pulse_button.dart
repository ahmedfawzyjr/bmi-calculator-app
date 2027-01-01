import 'package:flutter/material.dart';
import 'package:bmi_calculator/core/theme/app_theme.dart';
import 'package:bmi_calculator/core/widgets/pressable.dart';

/// Full-width gradient button whose glow pulses while [isPulsing].
class PulseButton extends StatefulWidget {
  const PulseButton({
    super.key,
    required this.text,
    required this.onTap,
    this.isPulsing = true,
    this.gradient = AppGradients.primaryButton,
    this.glowColor = AppColors.hotPink,
  });

  final String text;
  final VoidCallback onTap;
  final bool isPulsing;
  final Gradient gradient;
  final Color glowColor;

  @override
  State<PulseButton> createState() => _PulseButtonState();
}

class _PulseButtonState extends State<PulseButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  void _updatePulse() {
    final shouldRun = widget.isPulsing && !context.reduceMotion;
    if (shouldRun && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!shouldRun) {
      _pulse
        ..stop()
        ..value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updatePulse();
  }

  @override
  void didUpdateWidget(PulseButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updatePulse();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.all(Radius.circular(20));
    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Pressable(
          label: widget.text,
          onTap: widget.onTap,
          borderRadius: radius,
          child: AnimatedBuilder(
            animation: _pulse,
            builder: (context, child) => DecoratedBox(
              decoration: BoxDecoration(
                gradient: widget.gradient,
                borderRadius: radius,
                boxShadow: [
                  BoxShadow(
                    color: widget.glowColor.withValues(
                      alpha: 0.3 + _pulse.value * 0.3,
                    ),
                    blurRadius: 12 + _pulse.value * 12,
                    spreadRadius: _pulse.value * 3,
                  ),
                ],
              ),
              child: child,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Center(
                heightFactor: 1,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: FittedBox(
                    child: Text(
                      widget.text.toUpperCase(),
                      style: AppTypography.button(
                        context.isArabic,
                        Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

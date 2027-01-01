import 'package:flutter/material.dart';
import 'package:bmi_calculator/core/theme/app_theme.dart';
import 'package:bmi_calculator/core/utils/number_formatter.dart';
import 'package:bmi_calculator/core/widgets/flip_number.dart';
import 'package:bmi_calculator/core/widgets/neumorphic_container.dart';
import 'package:bmi_calculator/core/widgets/pressable.dart';
import 'package:bmi_calculator/l10n/generated/app_localizations.dart';

/// Round neumorphic button that lights up while held.
class CounterButton extends StatefulWidget {
  const CounterButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    required this.color,
    this.size = 52,
    this.focusNode,
  });

  final IconData icon;
  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final Color color;
  final double size;
  final FocusNode? focusNode;

  @override
  State<CounterButton> createState() => _CounterButtonState();
}

class _CounterButtonState extends State<CounterButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.onPressed == null
        ? context.palette.textSecondary.withValues(alpha: 0.4)
        : widget.color;
    return Pressable(
      label: widget.label,
      tooltip: widget.label,
      focusNode: widget.focusNode,
      onTap: widget.onPressed,
      borderRadius: BorderRadius.circular(widget.size / 2),
      onPressedChanged: (pressed) => setState(() => _pressed = pressed),
      child: NeumorphicContainer(
        shape: BoxShape.circle,
        width: widget.size,
        height: widget.size,
        isPressed: _pressed,
        glowColor: _pressed ? color : null,
        border: Border.all(color: color.withValues(alpha: 0.5), width: 2),
        child: Icon(widget.icon, color: color, size: widget.size * 0.45),
      ),
    );
  }
}

/// A labelled number with buttons to change it.
class AnimatedCounterWidget extends StatelessWidget {
  const AnimatedCounterWidget({
    super.key,
    required this.label,
    required this.unit,
    required this.value,
    required this.onChanged,
    required this.minValue,
    required this.maxValue,
    required this.activeColor,
    this.focusNode,
  });

  final String label;
  final String unit;
  final int value;
  final ValueChanged<int> onChanged;
  final int minValue;
  final int maxValue;
  final Color activeColor;

  /// Attached to the increase button.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final isArabic = context.isArabic;
    final number = NumberFormatter.integer(value, isArabic: isArabic);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        MergeSemantics(
          child: Column(
            children: [
              Text(
                label,
                style: AppTypography.labelLarge(
                  isArabic,
                  palette.textSecondary,
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    FlipNumber(
                      number,
                      style: AppTypography.displayMedium(
                        isArabic,
                        palette.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      unit,
                      style: AppTypography.bodyMedium(
                        isArabic,
                        palette.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CounterButton(
              icon: Icons.remove,
              label: l10n.decrease(label),
              color: activeColor,
              onPressed: value > minValue ? () => onChanged(value - 1) : null,
            ),
            const SizedBox(width: 16),
            CounterButton(
              icon: Icons.add,
              label: l10n.increase(label),
              color: activeColor,
              focusNode: focusNode,
              onPressed: value < maxValue ? () => onChanged(value + 1) : null,
            ),
          ],
        ),
      ],
    );
  }
}

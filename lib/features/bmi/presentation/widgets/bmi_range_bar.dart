import 'package:flutter/material.dart';
import 'package:bmi_calculator/core/theme/app_theme.dart';
import 'package:bmi_calculator/core/utils/number_formatter.dart';
import 'package:bmi_calculator/features/bmi/presentation/widgets/bmi_scale.dart';

/// Coloured strip of the whole BMI scale with a marker that slides to [bmi].
class BMIRangeBar extends StatelessWidget {
  const BMIRangeBar({super.key, required this.bmi});

  final double bmi;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final labelStyle = AppTypography.bodyMedium(
      context.isArabic,
      palette.textSecondary,
    ).copyWith(fontSize: 12, letterSpacing: 0);

    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: BMIScale.fraction(bmi)),
        duration: const Duration(milliseconds: 1200),
        curve: AppAnimations.defaultCurve,
        builder: (context, position, strip) => Column(
          children: [
            Align(
              alignment: AlignmentDirectional(position * 2 - 1, 0),
              child: Icon(
                Icons.arrow_drop_down_rounded,
                color: palette.textPrimary,
                size: 40,
              ),
            ),
            strip!,
          ],
        ),
        child: Padding(
          // Lines the strip up with the middle of the 40 px marker.
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: Row(
                  children: [
                    for (final (i, (color, end)) in BMIScale.segments.indexed)
                      Expanded(
                        flex: ((end - _start(i)) * 10).round(),
                        child: Container(height: 10, color: color),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  for (final (i, (_, end)) in BMIScale.segments.indexed)
                    Expanded(
                      flex: ((end - _start(i)) * 10).round(),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              context.digits(_format(_start(i))),
                              style: labelStyle,
                              maxLines: 1,
                            ),
                          ),
                          if (end == BMIScale.max)
                            Text(
                              context.digits(_format(end)),
                              style: labelStyle,
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static double _start(int segment) =>
      segment == 0 ? BMIScale.min : BMIScale.segments[segment - 1].$2;

  static String _format(double value) =>
      value == value.roundToDouble() ? '${value.round()}' : '$value';
}

import 'package:flutter/material.dart';
import 'package:bmi_calculator/core/theme/app_theme.dart';
import 'package:bmi_calculator/core/utils/number_formatter.dart';
import 'package:bmi_calculator/core/widgets/flip_number.dart';

/// Slider with a neon thumb, a flipping number and a bubble that follows the
/// finger.
class GlowSlider extends StatefulWidget {
  const GlowSlider({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.label,
    required this.unit,
    required this.color,
    this.focusNode,
  });

  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;
  final String label;
  final String unit;
  final Color color;
  final FocusNode? focusNode;

  @override
  State<GlowSlider> createState() => _GlowSliderState();
}

class _GlowSliderState extends State<GlowSlider>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );
  bool _dragging = false;

  void _setDragging(bool dragging) {
    setState(() => _dragging = dragging);
    if (dragging && !context.reduceMotion) {
      _pulse.repeat(reverse: true);
    } else {
      _pulse
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isArabic = context.isArabic;
    String describe(num value) =>
        '${NumberFormatter.integer(value.round(), isArabic: isArabic)} ${widget.unit}';

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        ExcludeSemantics(
          child: Column(
            children: [
              Text(
                widget.label,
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
                      NumberFormatter.integer(widget.value, isArabic: isArabic),
                      style: AppTypography.displayMedium(
                        isArabic,
                        palette.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      widget.unit,
                      style: AppTypography.labelLarge(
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
        MergeSemantics(
          child: Semantics(
            label: widget.label,
            child: AnimatedBuilder(
              animation: _pulse,
              builder: (context, _) => SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: widget.color,
                  inactiveTrackColor: palette.textSecondary.withValues(
                    alpha: 0.3,
                  ),
                  thumbColor: widget.color,
                  overlayColor: widget.color.withValues(alpha: 0.2),
                  thumbShape: _GlowingThumbShape(
                    enabledThumbRadius: _dragging ? 17 + _pulse.value * 2 : 15,
                    glowColor: widget.color,
                    isActive: _dragging,
                  ),
                  tickMarkShape: SliderTickMarkShape.noTickMark,
                  trackHeight: 6,
                  trackShape: _GradientTrackShape(activeColor: widget.color),
                  showValueIndicator: ShowValueIndicator.onDrag,
                  valueIndicatorColor: palette.textPrimary,
                  valueIndicatorTextStyle: AppTypography.bodyMedium(
                    isArabic,
                    palette.surface,
                  ),
                ),
                child: Slider(
                  focusNode: widget.focusNode,
                  value: widget.value.toDouble(),
                  min: widget.min.toDouble(),
                  max: widget.max.toDouble(),
                  divisions: widget.max - widget.min,
                  label: describe(widget.value),
                  semanticFormatterCallback: describe,
                  onChangeStart: (_) => _setDragging(true),
                  onChangeEnd: (_) => _setDragging(false),
                  onChanged: (value) {
                    final rounded = value.round();
                    if (rounded != widget.value) widget.onChanged(rounded);
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GlowingThumbShape extends SliderComponentShape {
  final double enabledThumbRadius;
  final Color glowColor;
  final bool isActive;

  const _GlowingThumbShape({
    required this.enabledThumbRadius,
    required this.glowColor,
    required this.isActive,
  });

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return Size.fromRadius(enabledThumbRadius);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;

    if (isActive) {
      // Outer glow
      final glowPaint = Paint()
        ..color = glowColor.withValues(alpha: 0.4)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 15);
      canvas.drawCircle(center, enabledThumbRadius + 10, glowPaint);

      // Mid glow
      final midGlowPaint = Paint()
        ..color = glowColor.withValues(alpha: 0.6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      canvas.drawCircle(center, enabledThumbRadius + 5, midGlowPaint);
    }

    // Main thumb
    final thumbPaint = Paint()..color = sliderTheme.thumbColor!;
    canvas.drawCircle(center, enabledThumbRadius, thumbPaint);

    // Inner highlight
    final highlightPaint = Paint()..color = Colors.white.withValues(alpha: 0.3);
    canvas.drawCircle(
      center.translate(-2, -2),
      enabledThumbRadius * 0.5,
      highlightPaint,
    );
  }
}

class _GradientTrackShape extends SliderTrackShape {
  final Color activeColor;

  const _GradientTrackShape({required this.activeColor});

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final trackHeight = sliderTheme.trackHeight!;
    final trackLeft = offset.dx + 12;
    final trackTop = offset.dy + (parentBox.size.height - trackHeight) / 2;
    final trackWidth = parentBox.size.width - 24;
    return Rect.fromLTWH(trackLeft, trackTop, trackWidth, trackHeight);
  }

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isEnabled = false,
    bool isDiscrete = false,
    required TextDirection textDirection,
  }) {
    final canvas = context.canvas;
    final trackRect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
    );

    // Inactive track
    final inactivePaint = Paint()
      ..color = sliderTheme.inactiveTrackColor!
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(trackRect, Radius.circular(trackRect.height / 2)),
      inactivePaint,
    );

    // Active track with gradient
    // The filled part starts on the right in Arabic.
    final isRtl = textDirection == TextDirection.rtl;
    final activeRect = Rect.fromLTRB(
      isRtl ? thumbCenter.dx : trackRect.left,
      trackRect.top,
      isRtl ? trackRect.right : thumbCenter.dx,
      trackRect.bottom,
    );

    final activePaint = Paint()
      ..shader = LinearGradient(
        colors: [activeColor.withValues(alpha: 0.7), activeColor],
      ).createShader(activeRect)
      ..style = PaintingStyle.fill;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        activeRect,
        Radius.circular(trackRect.height / 2),
      ),
      activePaint,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:bmi_calculator/features/bmi/domain/bmi_category.dart';

/// Custom figure for each category: slim, athletic, or fuller.
class BodyFigureIcon extends StatelessWidget {
  const BodyFigureIcon({
    super.key,
    required this.category,
    required this.color,
    this.size = 48,
  });

  final BMICategory category;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: _FigurePainter(category, color),
  );
}

class _FigurePainter extends CustomPainter {
  _FigurePainter(this.category, this.color);

  final BMICategory category;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48);
    final fill = Paint()..color = color;
    final limb = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4;
    final isAthletic = category == BMICategory.normal;
    final width = switch (category) {
      BMICategory.underweight => 7.0,
      BMICategory.normal => 12.0,
      BMICategory.overweight => 18.0,
      BMICategory.obese => 23.0,
    };
    final half = width / 2;

    canvas.drawCircle(const Offset(24, 8), 5, fill);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(24, 24), width: width, height: 18),
        Radius.circular(isAthletic ? 4 : half),
      ),
      fill,
    );
    for (final side in const [-1.0, 1.0]) {
      final shoulder = Offset(24 + side * (half - 1), 18);
      // The athletic figure flexes; the others rest their arms.
      final arm = Path()..moveTo(shoulder.dx, shoulder.dy);
      if (isAthletic) {
        arm
          ..lineTo(24 + side * 15, 18)
          ..lineTo(24 + side * 15, 9);
      } else {
        arm.lineTo(24 + side * (half + 4), 29);
      }
      canvas
        ..drawPath(arm, limb..strokeJoin = StrokeJoin.round)
        ..drawLine(
          Offset(24 + side * (half * 0.45), 31),
          Offset(24 + side * (half * 0.45 + 1), 44),
          limb,
        );
    }
  }

  @override
  bool shouldRepaint(_FigurePainter old) =>
      old.category != category || old.color != color;
}

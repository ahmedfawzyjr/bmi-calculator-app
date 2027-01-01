import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:bmi_calculator/core/theme/app_theme.dart';
import 'package:bmi_calculator/core/utils/number_formatter.dart';
import 'package:bmi_calculator/core/widgets/glass_card.dart';
import 'package:bmi_calculator/features/bmi/data/models/bmi_history.dart';
import 'package:bmi_calculator/features/bmi/domain/calculator_brain.dart';
import 'package:bmi_calculator/l10n/generated/app_localizations.dart';

/// BMI over time, oldest on the left. Tap a point for details, pinch to zoom.
class BMIChart extends StatelessWidget {
  const BMIChart({super.key, required this.history});

  /// In any order.
  final List<BMIHistory> history;

  /// Older measurements are left out to keep the line readable.
  static const int maxPoints = 30;

  /// The most recent [maxPoints] measurements, oldest first.
  static List<BMIHistory> pointsFor(List<BMIHistory> history) {
    final sorted = [...history]..sort((a, b) => a.date.compareTo(b.date));
    return sorted.sublist(math.max(0, sorted.length - maxPoints));
  }

  @override
  Widget build(BuildContext context) {
    if (history.length < 2) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final points = pointsFor(history);

    return Semantics(
      label: l10n.chartLabel(context.digits('${points.length}')),
      excludeSemantics: true,
      child: GlassCard(
        padding: const EdgeInsets.fromLTRB(8, 20, 20, 12),
        child: SizedBox(
          height: 180,
          // Time runs left to right in both languages, like most charts.
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 800),
              curve: AppAnimations.defaultCurve,
              builder: (context, progress, child) =>
                  ClipRect(clipper: _RevealClipper(progress), child: child),
              child: _buildChart(context, points),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChart(BuildContext context, List<BMIHistory> points) {
    final palette = context.palette;
    final isArabic = context.isArabic;
    final values = points.map((e) => e.bmi);
    final labelStyle = AppTypography.bodyMedium(
      isArabic,
      palette.textSecondary,
    ).copyWith(fontSize: 12, letterSpacing: 0);

    HorizontalLine threshold(double y) => HorizontalLine(
      y: y,
      color: palette.normal.withValues(alpha: 0.5),
      strokeWidth: 1,
      dashArray: [5, 5],
    );

    return LineChart(
      LineChartData(
        // Room for the first and last dots.
        minX: -0.03 * (points.length - 1),
        maxX: 1.03 * (points.length - 1),
        minY: values.reduce(math.min).floorToDouble() - 2,
        maxY: values.reduce(math.max).ceilToDouble() + 2,
        clipData: const FlClipData.all(),
        extraLinesData: ExtraLinesData(
          extraLinesOnTop: false,
          horizontalLines: [
            threshold(Calculate.healthyMin),
            threshold(Calculate.healthyMax),
          ],
        ),
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: 5,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: palette.glassBorder, strokeWidth: 0.5),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          bottomTitles: const AxisTitles(),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 36,
              interval: 5,
              minIncluded: false,
              maxIncluded: false,
              getTitlesWidget: (value, meta) => SideTitleWidget(
                meta: meta,
                child: Text(
                  context.digits('${value.round()}'),
                  style: labelStyle,
                ),
              ),
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (final (i, item) in points.indexed)
                FlSpot(i.toDouble(), item.bmi),
            ],
            isCurved: true,
            preventCurveOverShooting: true,
            color: palette.accent,
            barWidth: 3,
            dotData: FlDotData(
              getDotPainter: (spot, _, _, index) => FlDotCirclePainter(
                radius: 4,
                color: palette.category(points[index].category),
                strokeWidth: 2,
                strokeColor: palette.surface,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  palette.accent.withValues(alpha: 0.3),
                  palette.accent.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            tooltipBorderRadius: BorderRadius.circular(8),
            getTooltipColor: (_) => palette.textPrimary,
            getTooltipItems: (spots) => [
              for (final spot in spots)
                LineTooltipItem(
                  NumberFormatter.decimal(spot.y, isArabic: isArabic),
                  AppTypography.bodyMedium(
                    isArabic,
                    palette.surface,
                  ).copyWith(fontWeight: FontWeight.bold),
                  children: [
                    TextSpan(
                      text:
                          '\n${NumberFormatter.dateTime(points[spot.spotIndex].date, isArabic: isArabic)}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.normal,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
      transformationConfig: const FlTransformationConfig(
        scaleAxis: FlScaleAxis.horizontal,
        maxScale: 6,
      ),
    );
  }
}

/// Uncovers the chart from left to right.
class _RevealClipper extends CustomClipper<Rect> {
  const _RevealClipper(this.progress);

  final double progress;

  @override
  Rect getClip(Size size) =>
      Rect.fromLTWH(0, 0, size.width * progress, size.height);

  @override
  bool shouldReclip(_RevealClipper old) => old.progress != progress;
}

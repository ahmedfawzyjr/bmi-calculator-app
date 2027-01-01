import 'package:flutter/material.dart';
import 'package:bmi_calculator/core/theme/app_theme.dart';
import 'package:bmi_calculator/core/utils/number_formatter.dart';
import 'package:bmi_calculator/core/widgets/glass_card.dart';
import 'package:bmi_calculator/features/bmi/domain/bmi_statistics.dart';
import 'package:bmi_calculator/l10n/generated/app_localizations.dart';

/// Highest, lowest, average and count, with numbers that count up.
class BMIStatisticsCard extends StatelessWidget {
  const BMIStatisticsCard({super.key, required this.statistics});

  final BMIStatistics statistics;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final isArabic = context.isArabic;
    String decimal(double v) => NumberFormatter.decimal(v, isArabic: isArabic);
    String integer(double v) =>
        NumberFormatter.integer(v.round(), isArabic: isArabic);

    final trendText = switch (statistics.trend) {
      > 0.05 => l10n.improving,
      < -0.05 => l10n.worsening,
      _ => null,
    };

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Stat(
                icon: Icons.trending_up_rounded,
                label: l10n.highest,
                value: statistics.highest,
                format: decimal,
              ),
              _Stat(
                icon: Icons.trending_down_rounded,
                label: l10n.lowest,
                value: statistics.lowest,
                format: decimal,
              ),
              _Stat(
                icon: Icons.speed_rounded,
                label: l10n.average,
                value: statistics.average,
                format: decimal,
              ),
              _Stat(
                icon: Icons.tag_rounded,
                label: l10n.totalMeasurements,
                value: statistics.totalCount.toDouble(),
                format: integer,
              ),
            ],
          ),
          if (trendText != null) ...[
            const SizedBox(height: 12),
            Text(
              trendText,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium(
                isArabic,
                statistics.trend > 0 ? palette.normal : palette.obese,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.label,
    required this.value,
    required this.format,
  });

  final IconData icon;
  final String label;
  final double value;
  final String Function(double) format;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isArabic = context.isArabic;
    return Expanded(
      child: Semantics(
        label: label,
        value: format(value),
        excludeSemantics: true,
        child: Column(
          children: [
            Icon(icon, color: palette.accent, size: 20),
            const SizedBox(height: 4),
            FittedBox(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: value),
                duration: const Duration(milliseconds: 800),
                curve: AppAnimations.defaultCurve,
                builder: (context, current, _) => Text(
                  format(current),
                  style: AppTypography.titleLarge(
                    isArabic,
                    palette.textPrimary,
                  ),
                ),
              ),
            ),
            FittedBox(
              child: Text(
                label,
                style: AppTypography.bodyMedium(
                  isArabic,
                  palette.textSecondary,
                ).copyWith(fontSize: 13, letterSpacing: 0),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

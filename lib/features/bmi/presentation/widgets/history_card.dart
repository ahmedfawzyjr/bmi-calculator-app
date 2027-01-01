import 'package:flutter/material.dart';
import 'package:bmi_calculator/core/theme/app_theme.dart';
import 'package:bmi_calculator/core/utils/number_formatter.dart';
import 'package:bmi_calculator/core/widgets/glass_card.dart';
import 'package:bmi_calculator/core/widgets/pressable.dart';
import 'package:bmi_calculator/features/bmi/data/models/bmi_history.dart';
import 'package:bmi_calculator/features/bmi/domain/gender.dart';
import 'package:bmi_calculator/features/bmi/presentation/bmi_category_l10n.dart';
import 'package:bmi_calculator/l10n/generated/app_localizations.dart';

/// `180 cm · 60 kg · MALE`, or null for records without these details.
String? describeMeasurement(BuildContext context, BMIHistory item) {
  final l10n = AppLocalizations.of(context)!;
  final parts = [
    if (item.height case final height?) '$height ${l10n.cm}',
    if (item.weight case final weight?) '$weight ${l10n.kg}',
    if (item.gender case final gender?)
      gender == Gender.male ? l10n.male : l10n.female,
  ];
  return parts.isEmpty ? null : context.digits(parts.join(' · '));
}

/// A saved measurement. Tapping or holding it opens more options.
class HistoryCard extends StatelessWidget {
  const HistoryCard({super.key, required this.item, required this.onOptions});

  final BMIHistory item;
  final VoidCallback onOptions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = context.palette;
    final isArabic = context.isArabic;
    final color = palette.category(item.category);
    final bmi = NumberFormatter.decimal(item.bmi, isArabic: isArabic);
    final category = item.category.label(l10n);
    final date = NumberFormatter.dateTime(item.date, isArabic: isArabic);
    final details = describeMeasurement(context, item);
    final secondary = AppTypography.bodyMedium(
      isArabic,
      palette.textSecondary,
    ).copyWith(fontSize: 14, letterSpacing: 0);

    return Pressable(
      label: [l10n.bmiLabel, bmi, category, ?details, date].join(', '),
      onTap: onOptions,
      onLongPress: onOptions,
      borderRadius: BorderRadius.circular(20),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 3),
              ),
              child: FittedBox(
                child: Text(
                  bmi,
                  style: AppTypography.labelLarge(
                    isArabic,
                    color,
                  ).copyWith(fontWeight: FontWeight.bold, letterSpacing: 0),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.toUpperCase(),
                    style: AppTypography.labelLarge(
                      isArabic,
                      color,
                    ).copyWith(fontWeight: FontWeight.bold),
                  ),
                  if (details != null) Text(details, style: secondary),
                  Text(date, style: secondary),
                ],
              ),
            ),
            Icon(Icons.more_vert_rounded, color: palette.textSecondary),
          ],
        ),
      ),
    );
  }
}

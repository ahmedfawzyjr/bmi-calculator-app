import 'package:bmi_calculator/features/bmi/domain/bmi_category.dart';
import 'package:bmi_calculator/l10n/generated/app_localizations.dart';

/// User-facing text for each category.
extension BMICategoryL10n on BMICategory {
  String label(AppLocalizations l10n) => switch (this) {
    BMICategory.underweight => l10n.resultUnderweight,
    BMICategory.normal => l10n.resultNormal,
    BMICategory.overweight => l10n.resultOverweight,
    BMICategory.obese => l10n.obese,
  };

  String advice(AppLocalizations l10n) => switch (this) {
    BMICategory.underweight => l10n.adviceUnderweight,
    BMICategory.normal => l10n.adviceNormal,
    BMICategory.overweight => l10n.adviceOverweight,
    BMICategory.obese => l10n.adviceObese,
  };

  /// Detailed recommendations; empty for a healthy result.
  List<String> tips(AppLocalizations l10n) => switch (this) {
    BMICategory.underweight => l10n.tipsUnderweight.split('\n'),
    BMICategory.normal => const [],
    BMICategory.overweight => l10n.tipsOverweight.split('\n'),
    BMICategory.obese => l10n.tipsObese.split('\n'),
  };
}

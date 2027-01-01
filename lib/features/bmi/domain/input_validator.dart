import 'package:bmi_calculator/features/bmi/domain/gender.dart';

/// Outcome of a check, with the localization key of the message to show.
class InputValidationResult {
  const InputValidationResult({required this.isValid, this.errorMessageKey});

  final bool isValid;
  final String? errorMessageKey;
}

/// Rejects missing or unreasonable measurements.
abstract final class InputValidator {
  static const int minHeight = 50;
  static const int maxHeight = 250;
  static const int minWeight = 10;
  static const int maxWeight = 300;
  static const int minAge = 1;
  static const int maxAge = 120;

  static bool isGenderSelected(Gender? gender) => gender != null;
  static bool isValidHeight(int cm) => cm >= minHeight && cm <= maxHeight;
  static bool isValidWeight(int kg) => kg >= minWeight && kg <= maxWeight;
  static bool isValidAge(int years) => years >= minAge && years <= maxAge;

  /// Reports the first problem found.
  static InputValidationResult validate({
    required Gender? gender,
    required int height,
    required int weight,
    required int age,
  }) {
    final error = !isGenderSelected(gender)
        ? 'errorSelectGender'
        : !isValidHeight(height)
        ? 'errorInvalidHeight'
        : !isValidWeight(weight)
        ? 'errorInvalidWeight'
        : !isValidAge(age)
        ? 'errorInvalidAge'
        : null;
    return InputValidationResult(
      isValid: error == null,
      errorMessageKey: error,
    );
  }
}

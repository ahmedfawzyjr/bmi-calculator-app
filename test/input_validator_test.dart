import 'package:bmi_calculator/features/bmi/domain/gender.dart';
import 'package:bmi_calculator/features/bmi/domain/input_validator.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/test_app.dart';

void main() {
  InputValidationResult check({
    Gender? gender = Gender.male,
    int height = 180,
    int weight = 75,
    int age = 30,
  }) => InputValidator.validate(
    gender: gender,
    height: height,
    weight: weight,
    age: age,
  );

  test('accepts reasonable input', () {
    expect(check().isValid, isTrue);
    expect(check().errorMessageKey, isNull);
  });

  test('names the first problem', () {
    expect(check(gender: null).errorMessageKey, 'errorSelectGender');
    expect(check(height: 49).errorMessageKey, 'errorInvalidHeight');
    expect(check(height: 251).errorMessageKey, 'errorInvalidHeight');
    expect(check(weight: 9).errorMessageKey, 'errorInvalidWeight');
    expect(check(weight: 301).errorMessageKey, 'errorInvalidWeight');
    expect(check(age: 0).errorMessageKey, 'errorInvalidAge');
    expect(check(age: 121).errorMessageKey, 'errorInvalidAge');
  });

  test('accepts exactly the values within the limits', () {
    // Feature: bmi-app-enhancement, Property 7: Input validation
    final random = seededRandom();
    for (var i = 0; i < propertyRuns; i++) {
      final height = random.nextInt(400) - 50;
      final weight = random.nextInt(500) - 50;
      final age = random.nextInt(250) - 50;
      final heightOk = height >= 50 && height <= 250;
      final weightOk = weight >= 10 && weight <= 300;
      final ageOk = age >= 1 && age <= 120;
      expect(InputValidator.isValidHeight(height), heightOk);
      expect(InputValidator.isValidWeight(weight), weightOk);
      expect(InputValidator.isValidAge(age), ageOk);
      expect(
        check(height: height, weight: weight, age: age).isValid,
        heightOk && weightOk && ageOk,
      );
    }
  });
}

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'BMI CALCULATOR';

  @override
  String get male => 'MALE';

  @override
  String get female => 'FEMALE';

  @override
  String get height => 'HEIGHT';

  @override
  String get weight => 'WEIGHT';

  @override
  String get age => 'AGE';

  @override
  String get calculate => 'CALCULATE';

  @override
  String get yourResult => 'Your Result';

  @override
  String get normalRange => 'Normal BMI range:';

  @override
  String get normalRangeValue => '18.5 - 25 kg/m²';

  @override
  String get recalculate => 'RE-CALCULATE';

  @override
  String get cm => 'cm';

  @override
  String get resultUnderweight => 'Underweight';

  @override
  String get resultNormal => 'Normal';

  @override
  String get resultOverweight => 'Overweight';

  @override
  String get obese => 'Obese';

  @override
  String get adviceUnderweight =>
      'You have a lower than normal body weight. You can eat a bit more.';

  @override
  String get adviceNormal => 'You have a normal body weight. Good job!';

  @override
  String get adviceOverweight =>
      'You have a higher than normal body weight. Try to exercise more.';

  @override
  String get adviceObese =>
      'Your body weight is in the obese range. Please consult a doctor or a nutritionist.';

  @override
  String get history => 'History';

  @override
  String get clearHistory => 'Clear History';

  @override
  String get clearHistoryConfirm =>
      'Are you sure you want to clear your entire history? This action cannot be undone.';

  @override
  String get cancel => 'Cancel';

  @override
  String get calculateBmiPrompt => 'Calculate your BMI to see trends here!';

  @override
  String get settings => 'Settings';

  @override
  String get enableSound => 'Sound Effects';

  @override
  String get enableHaptic => 'Haptic Feedback';

  @override
  String get enableParticles => 'Particle Background';

  @override
  String get theme => 'Theme';

  @override
  String get language => 'Language';

  @override
  String get statistics => 'Statistics';

  @override
  String get noHistory => 'No history records found.';

  @override
  String get errorSelectGender => 'Please select your gender first!';

  @override
  String get errorInvalidHeight => 'Height must be between 50 and 250 cm!';

  @override
  String get errorInvalidWeight => 'Weight must be between 10 and 300 kg!';

  @override
  String get errorInvalidAge => 'Age must be between 1 and 120 years!';

  @override
  String shareText(String bmi, String category) {
    return 'My BMI is $bmi ($category). Calculated with BMI Calculator.';
  }

  @override
  String get appName => 'BMI Calculator';

  @override
  String get premiumEdition => 'Premium Edition';

  @override
  String get kg => 'kg';

  @override
  String get years => 'years';

  @override
  String get darkMode => 'Dark';

  @override
  String get lightMode => 'Light';

  @override
  String get systemMode => 'System';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'English';

  @override
  String get appearance => 'Appearance';

  @override
  String get audioHaptics => 'Audio & Haptics';

  @override
  String get visualEffects => 'Visual Effects';

  @override
  String get about => 'About';

  @override
  String get version => 'Version';

  @override
  String get developer => 'Developer';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get privacyPolicyBody =>
      'All measurements and settings are stored only on this device. The app collects nothing, sends nothing over the internet, and contains no ads or trackers. Data leaves the device only when you choose to share or export it, and you can delete it at any time from Settings.';

  @override
  String get licenses => 'Open-source licenses';

  @override
  String get close => 'Close';

  @override
  String get back => 'Back';

  @override
  String get delete => 'Delete';

  @override
  String get share => 'Share';

  @override
  String get copy => 'Copy';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved';

  @override
  String get retry => 'Try again';

  @override
  String get resultSaved => 'Result saved to history';

  @override
  String get copied => 'Copied to clipboard';

  @override
  String get historyCleared => 'History cleared';

  @override
  String get toggleTheme => 'Switch theme';

  @override
  String increase(String field) {
    return 'Increase $field';
  }

  @override
  String decrease(String field) {
    return 'Decrease $field';
  }

  @override
  String get highest => 'Highest';

  @override
  String get lowest => 'Lowest';

  @override
  String get average => 'Average';

  @override
  String get totalMeasurements => 'Measurements';

  @override
  String get filterWeek => 'Week';

  @override
  String get filterMonth => 'Month';

  @override
  String get filterThreeMonths => '3 months';

  @override
  String get filterAll => 'All';

  @override
  String get noResultsInRange => 'No measurements in this period.';

  @override
  String get exportCsv => 'Export CSV';

  @override
  String get exportFailed => 'Could not export your data. Please try again.';

  @override
  String get shareHistoryText => 'My BMI history';

  @override
  String get shareFailed => 'Could not open sharing on this device.';

  @override
  String get historyLoadFailed => 'Your history could not be loaded.';

  @override
  String get loading => 'Loading';

  @override
  String get deleteRecordTitle => 'Delete measurement?';

  @override
  String get deleteRecordConfirm =>
      'This measurement will be permanently removed.';

  @override
  String comparedToLast(String delta) {
    return '$delta since your last measurement';
  }

  @override
  String get sameAsLast => 'Same as your last measurement';

  @override
  String get improving => 'Moving towards the healthy range';

  @override
  String get worsening => 'Moving away from the healthy range';

  @override
  String get recommendations => 'Detailed recommendations';

  @override
  String get tipsUnderweight =>
      'Eat five or six smaller meals a day.\nChoose nutrient-dense foods such as nuts, eggs and dairy.\nAdd strength training to build muscle.\nSee a doctor if the weight loss was unintentional.';

  @override
  String get tipsOverweight =>
      'Aim for at least 150 minutes of moderate activity a week.\nFill half your plate with vegetables and fruit.\nReplace sugary drinks with water.\nSleep seven to nine hours a night.';

  @override
  String get tipsObese =>
      'Talk to a doctor before starting a weight-loss plan.\nSet a gradual goal, such as losing 5–10% of your weight.\nStart with low-impact activity like walking or swimming.\nAsk for blood pressure and blood sugar checks.';

  @override
  String get childNote =>
      'These ranges are for adults aged 20 and over. For younger people, ask a doctor about BMI-for-age charts.';

  @override
  String get doubleTapToCopy => 'Double tap to copy';

  @override
  String get bmiLabel => 'Body mass index';

  @override
  String chartLabel(String count) {
    return 'BMI trend chart with $count measurements';
  }

  @override
  String get resetTitle => 'Reset values?';

  @override
  String get resetConfirm =>
      'Gender, height, weight and age will return to their defaults.';

  @override
  String get reset => 'Reset';
}

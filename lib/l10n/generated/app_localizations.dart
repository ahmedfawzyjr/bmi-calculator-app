import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'BMI CALCULATOR'**
  String get appTitle;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'MALE'**
  String get male;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'FEMALE'**
  String get female;

  /// No description provided for @height.
  ///
  /// In en, this message translates to:
  /// **'HEIGHT'**
  String get height;

  /// No description provided for @weight.
  ///
  /// In en, this message translates to:
  /// **'WEIGHT'**
  String get weight;

  /// No description provided for @age.
  ///
  /// In en, this message translates to:
  /// **'AGE'**
  String get age;

  /// No description provided for @calculate.
  ///
  /// In en, this message translates to:
  /// **'CALCULATE'**
  String get calculate;

  /// No description provided for @yourResult.
  ///
  /// In en, this message translates to:
  /// **'Your Result'**
  String get yourResult;

  /// No description provided for @normalRange.
  ///
  /// In en, this message translates to:
  /// **'Normal BMI range:'**
  String get normalRange;

  /// No description provided for @normalRangeValue.
  ///
  /// In en, this message translates to:
  /// **'18.5 - 25 kg/m²'**
  String get normalRangeValue;

  /// No description provided for @recalculate.
  ///
  /// In en, this message translates to:
  /// **'RE-CALCULATE'**
  String get recalculate;

  /// No description provided for @cm.
  ///
  /// In en, this message translates to:
  /// **'cm'**
  String get cm;

  /// No description provided for @resultUnderweight.
  ///
  /// In en, this message translates to:
  /// **'Underweight'**
  String get resultUnderweight;

  /// No description provided for @resultNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get resultNormal;

  /// No description provided for @resultOverweight.
  ///
  /// In en, this message translates to:
  /// **'Overweight'**
  String get resultOverweight;

  /// No description provided for @obese.
  ///
  /// In en, this message translates to:
  /// **'Obese'**
  String get obese;

  /// No description provided for @adviceUnderweight.
  ///
  /// In en, this message translates to:
  /// **'You have a lower than normal body weight. You can eat a bit more.'**
  String get adviceUnderweight;

  /// No description provided for @adviceNormal.
  ///
  /// In en, this message translates to:
  /// **'You have a normal body weight. Good job!'**
  String get adviceNormal;

  /// No description provided for @adviceOverweight.
  ///
  /// In en, this message translates to:
  /// **'You have a higher than normal body weight. Try to exercise more.'**
  String get adviceOverweight;

  /// No description provided for @adviceObese.
  ///
  /// In en, this message translates to:
  /// **'Your body weight is in the obese range. Please consult a doctor or a nutritionist.'**
  String get adviceObese;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @clearHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear History'**
  String get clearHistory;

  /// No description provided for @clearHistoryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to clear your entire history? This action cannot be undone.'**
  String get clearHistoryConfirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @calculateBmiPrompt.
  ///
  /// In en, this message translates to:
  /// **'Calculate your BMI to see trends here!'**
  String get calculateBmiPrompt;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @enableSound.
  ///
  /// In en, this message translates to:
  /// **'Sound Effects'**
  String get enableSound;

  /// No description provided for @enableHaptic.
  ///
  /// In en, this message translates to:
  /// **'Haptic Feedback'**
  String get enableHaptic;

  /// No description provided for @enableParticles.
  ///
  /// In en, this message translates to:
  /// **'Particle Background'**
  String get enableParticles;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @statistics.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get statistics;

  /// No description provided for @noHistory.
  ///
  /// In en, this message translates to:
  /// **'No history records found.'**
  String get noHistory;

  /// No description provided for @errorSelectGender.
  ///
  /// In en, this message translates to:
  /// **'Please select your gender first!'**
  String get errorSelectGender;

  /// No description provided for @errorInvalidHeight.
  ///
  /// In en, this message translates to:
  /// **'Height must be between 50 and 250 cm!'**
  String get errorInvalidHeight;

  /// No description provided for @errorInvalidWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight must be between 10 and 300 kg!'**
  String get errorInvalidWeight;

  /// No description provided for @errorInvalidAge.
  ///
  /// In en, this message translates to:
  /// **'Age must be between 1 and 120 years!'**
  String get errorInvalidAge;

  /// No description provided for @shareText.
  ///
  /// In en, this message translates to:
  /// **'My BMI is {bmi} ({category}). Calculated with BMI Calculator.'**
  String shareText(String bmi, String category);

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'BMI Calculator'**
  String get appName;

  /// No description provided for @premiumEdition.
  ///
  /// In en, this message translates to:
  /// **'Premium Edition'**
  String get premiumEdition;

  /// No description provided for @kg.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get kg;

  /// No description provided for @years.
  ///
  /// In en, this message translates to:
  /// **'years'**
  String get years;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkMode;

  /// No description provided for @lightMode.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightMode;

  /// No description provided for @systemMode.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get systemMode;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @audioHaptics.
  ///
  /// In en, this message translates to:
  /// **'Audio & Haptics'**
  String get audioHaptics;

  /// No description provided for @visualEffects.
  ///
  /// In en, this message translates to:
  /// **'Visual Effects'**
  String get visualEffects;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @developer.
  ///
  /// In en, this message translates to:
  /// **'Developer'**
  String get developer;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @privacyPolicyBody.
  ///
  /// In en, this message translates to:
  /// **'All measurements and settings are stored only on this device. The app collects nothing, sends nothing over the internet, and contains no ads or trackers. Data leaves the device only when you choose to share or export it, and you can delete it at any time from Settings.'**
  String get privacyPolicyBody;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get licenses;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @resultSaved.
  ///
  /// In en, this message translates to:
  /// **'Result saved to history'**
  String get resultSaved;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copied;

  /// No description provided for @historyCleared.
  ///
  /// In en, this message translates to:
  /// **'History cleared'**
  String get historyCleared;

  /// No description provided for @toggleTheme.
  ///
  /// In en, this message translates to:
  /// **'Switch theme'**
  String get toggleTheme;

  /// No description provided for @increase.
  ///
  /// In en, this message translates to:
  /// **'Increase {field}'**
  String increase(String field);

  /// No description provided for @decrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease {field}'**
  String decrease(String field);

  /// No description provided for @highest.
  ///
  /// In en, this message translates to:
  /// **'Highest'**
  String get highest;

  /// No description provided for @lowest.
  ///
  /// In en, this message translates to:
  /// **'Lowest'**
  String get lowest;

  /// No description provided for @average.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get average;

  /// No description provided for @totalMeasurements.
  ///
  /// In en, this message translates to:
  /// **'Measurements'**
  String get totalMeasurements;

  /// No description provided for @filterWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get filterWeek;

  /// No description provided for @filterMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get filterMonth;

  /// No description provided for @filterThreeMonths.
  ///
  /// In en, this message translates to:
  /// **'3 months'**
  String get filterThreeMonths;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @noResultsInRange.
  ///
  /// In en, this message translates to:
  /// **'No measurements in this period.'**
  String get noResultsInRange;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'Export CSV'**
  String get exportCsv;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not export your data. Please try again.'**
  String get exportFailed;

  /// No description provided for @shareHistoryText.
  ///
  /// In en, this message translates to:
  /// **'My BMI history'**
  String get shareHistoryText;

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open sharing on this device.'**
  String get shareFailed;

  /// No description provided for @historyLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Your history could not be loaded.'**
  String get historyLoadFailed;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @deleteRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete measurement?'**
  String get deleteRecordTitle;

  /// No description provided for @deleteRecordConfirm.
  ///
  /// In en, this message translates to:
  /// **'This measurement will be permanently removed.'**
  String get deleteRecordConfirm;

  /// No description provided for @comparedToLast.
  ///
  /// In en, this message translates to:
  /// **'{delta} since your last measurement'**
  String comparedToLast(String delta);

  /// No description provided for @sameAsLast.
  ///
  /// In en, this message translates to:
  /// **'Same as your last measurement'**
  String get sameAsLast;

  /// No description provided for @improving.
  ///
  /// In en, this message translates to:
  /// **'Moving towards the healthy range'**
  String get improving;

  /// No description provided for @worsening.
  ///
  /// In en, this message translates to:
  /// **'Moving away from the healthy range'**
  String get worsening;

  /// No description provided for @recommendations.
  ///
  /// In en, this message translates to:
  /// **'Detailed recommendations'**
  String get recommendations;

  /// No description provided for @tipsUnderweight.
  ///
  /// In en, this message translates to:
  /// **'Eat five or six smaller meals a day.\nChoose nutrient-dense foods such as nuts, eggs and dairy.\nAdd strength training to build muscle.\nSee a doctor if the weight loss was unintentional.'**
  String get tipsUnderweight;

  /// No description provided for @tipsOverweight.
  ///
  /// In en, this message translates to:
  /// **'Aim for at least 150 minutes of moderate activity a week.\nFill half your plate with vegetables and fruit.\nReplace sugary drinks with water.\nSleep seven to nine hours a night.'**
  String get tipsOverweight;

  /// No description provided for @tipsObese.
  ///
  /// In en, this message translates to:
  /// **'Talk to a doctor before starting a weight-loss plan.\nSet a gradual goal, such as losing 5–10% of your weight.\nStart with low-impact activity like walking or swimming.\nAsk for blood pressure and blood sugar checks.'**
  String get tipsObese;

  /// No description provided for @childNote.
  ///
  /// In en, this message translates to:
  /// **'These ranges are for adults aged 20 and over. For younger people, ask a doctor about BMI-for-age charts.'**
  String get childNote;

  /// No description provided for @doubleTapToCopy.
  ///
  /// In en, this message translates to:
  /// **'Double tap to copy'**
  String get doubleTapToCopy;

  /// No description provided for @bmiLabel.
  ///
  /// In en, this message translates to:
  /// **'Body mass index'**
  String get bmiLabel;

  /// No description provided for @chartLabel.
  ///
  /// In en, this message translates to:
  /// **'BMI trend chart with {count} measurements'**
  String chartLabel(String count);

  /// No description provided for @resetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset values?'**
  String get resetTitle;

  /// No description provided for @resetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Gender, height, weight and age will return to their defaults.'**
  String get resetConfirm;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'حاسبة مؤشر كتلة الجسم';

  @override
  String get male => 'ذكر';

  @override
  String get female => 'أنثى';

  @override
  String get height => 'الطول';

  @override
  String get weight => 'الوزن';

  @override
  String get age => 'العمر';

  @override
  String get calculate => 'احسب';

  @override
  String get yourResult => 'نتيجتك';

  @override
  String get normalRange => 'معدل الجسم الطبيعي:';

  @override
  String get normalRangeValue => '18.5 - 25 كجم/م²';

  @override
  String get recalculate => 'إعادة الحساب';

  @override
  String get cm => 'سم';

  @override
  String get resultUnderweight => 'نحيف';

  @override
  String get resultNormal => 'طبيعي';

  @override
  String get resultOverweight => 'وزن زائد';

  @override
  String get obese => 'سمنة';

  @override
  String get adviceUnderweight =>
      'لديك وزن جسم أقل من الطبيعي. يمكنك أن تأكل أكثر قليلاً.';

  @override
  String get adviceNormal => 'لديك وزن جسم طبيعي. عمل جيد!';

  @override
  String get adviceOverweight =>
      'لديك وزن جسم أعلى من الطبيعي. حاول ممارسة الرياضة أكثر.';

  @override
  String get adviceObese =>
      'وزنك في نطاق السمنة. يرجى استشارة الطبيب أو أخصائي التغذية.';

  @override
  String get history => 'السجل';

  @override
  String get clearHistory => 'مسح السجل';

  @override
  String get clearHistoryConfirm =>
      'هل أنت متأكد من رغبتك في مسح السجل بالكامل؟ لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get cancel => 'إلغاء';

  @override
  String get calculateBmiPrompt => 'احسب مؤشر كتلة جسمك لتشاهد إحصائياتك هنا!';

  @override
  String get settings => 'الإعدادات';

  @override
  String get enableSound => 'المؤثرات الصوتية';

  @override
  String get enableHaptic => 'الاهتزاز التفاعلي';

  @override
  String get enableParticles => 'خلفية الجسيمات';

  @override
  String get theme => 'المظهر';

  @override
  String get language => 'اللغة';

  @override
  String get statistics => 'الإحصائيات';

  @override
  String get noHistory => 'لا توجد سجلات محفوظة.';

  @override
  String get errorSelectGender => 'يرجى اختيار جنسك أولاً!';

  @override
  String get errorInvalidHeight => 'يجب أن يكون الطول بين 50 و 250 سم!';

  @override
  String get errorInvalidWeight => 'يجب أن يكون الوزن بين 10 و 300 كجم!';

  @override
  String get errorInvalidAge => 'يجب أن يكون العمر بين 1 و 120 سنة!';

  @override
  String shareText(String bmi, String category) {
    return 'مؤشر كتلة جسمي هو $bmi ($category). تم حسابه بتطبيق حاسبة مؤشر الكتلة.';
  }

  @override
  String get appName => 'حاسبة مؤشر الكتلة';

  @override
  String get premiumEdition => 'النسخة المميزة';

  @override
  String get kg => 'كجم';

  @override
  String get years => 'سنة';

  @override
  String get darkMode => 'داكن';

  @override
  String get lightMode => 'فاتح';

  @override
  String get systemMode => 'حسب النظام';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'English';

  @override
  String get appearance => 'المظهر العام';

  @override
  String get audioHaptics => 'الصوت والاهتزاز';

  @override
  String get visualEffects => 'المؤثرات البصرية';

  @override
  String get about => 'حول التطبيق';

  @override
  String get version => 'الإصدار';

  @override
  String get developer => 'المطور';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get privacyPolicyBody =>
      'تُحفظ جميع القياسات والإعدادات على هذا الجهاز فقط. لا يجمع التطبيق أي بيانات ولا يرسل شيئاً عبر الإنترنت، ولا يحتوي على إعلانات أو أدوات تتبع. لا تغادر البيانات جهازك إلا عندما تختار مشاركتها أو تصديرها، ويمكنك حذفها في أي وقت من الإعدادات.';

  @override
  String get licenses => 'تراخيص المصادر المفتوحة';

  @override
  String get close => 'إغلاق';

  @override
  String get back => 'رجوع';

  @override
  String get delete => 'حذف';

  @override
  String get share => 'مشاركة';

  @override
  String get copy => 'نسخ';

  @override
  String get save => 'حفظ';

  @override
  String get saved => 'تم الحفظ';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get resultSaved => 'تم حفظ النتيجة في السجل';

  @override
  String get copied => 'تم النسخ إلى الحافظة';

  @override
  String get historyCleared => 'تم مسح السجل';

  @override
  String get toggleTheme => 'تبديل المظهر';

  @override
  String increase(String field) {
    return 'زيادة $field';
  }

  @override
  String decrease(String field) {
    return 'إنقاص $field';
  }

  @override
  String get highest => 'الأعلى';

  @override
  String get lowest => 'الأدنى';

  @override
  String get average => 'المتوسط';

  @override
  String get totalMeasurements => 'القياسات';

  @override
  String get filterWeek => 'أسبوع';

  @override
  String get filterMonth => 'شهر';

  @override
  String get filterThreeMonths => '٣ أشهر';

  @override
  String get filterAll => 'الكل';

  @override
  String get noResultsInRange => 'لا توجد قياسات في هذه الفترة.';

  @override
  String get exportCsv => 'تصدير CSV';

  @override
  String get exportFailed => 'تعذّر تصدير بياناتك. حاول مرة أخرى.';

  @override
  String get shareHistoryText => 'سجل مؤشر كتلة جسمي';

  @override
  String get shareFailed => 'تعذّر فتح المشاركة على هذا الجهاز.';

  @override
  String get historyLoadFailed => 'تعذّر تحميل السجل.';

  @override
  String get loading => 'جارٍ التحميل';

  @override
  String get deleteRecordTitle => 'حذف القياس؟';

  @override
  String get deleteRecordConfirm => 'سيتم حذف هذا القياس نهائياً.';

  @override
  String comparedToLast(String delta) {
    return '$delta مقارنة بآخر قياس';
  }

  @override
  String get sameAsLast => 'مطابق لآخر قياس';

  @override
  String get improving => 'تقترب من النطاق الصحي';

  @override
  String get worsening => 'تبتعد عن النطاق الصحي';

  @override
  String get recommendations => 'توصيات مفصّلة';

  @override
  String get tipsUnderweight =>
      'تناول خمس أو ست وجبات صغيرة يومياً.\nاختر أطعمة غنية بالعناصر الغذائية كالمكسرات والبيض والألبان.\nأضف تمارين القوة لبناء العضلات.\nراجع الطبيب إذا كان فقدان الوزن غير مقصود.';

  @override
  String get tipsOverweight =>
      'مارس نشاطاً متوسطاً لا يقل عن 150 دقيقة أسبوعياً.\nاملأ نصف طبقك بالخضروات والفواكه.\nاستبدل المشروبات السكرية بالماء.\nنم من سبع إلى تسع ساعات ليلاً.';

  @override
  String get tipsObese =>
      'استشر الطبيب قبل بدء خطة لإنقاص الوزن.\nضع هدفاً تدريجياً مثل إنقاص 5–10% من وزنك.\nابدأ بنشاط خفيف كالمشي أو السباحة.\nاطلب فحص ضغط الدم وسكر الدم.';

  @override
  String get childNote =>
      'هذه النطاقات للبالغين من عمر 20 سنة فأكثر. لمن هم أصغر سناً، استشر الطبيب بشأن مخططات المؤشر حسب العمر.';

  @override
  String get doubleTapToCopy => 'اضغط مرتين للنسخ';

  @override
  String get bmiLabel => 'مؤشر كتلة الجسم';

  @override
  String chartLabel(String count) {
    return 'رسم بياني لتطور المؤشر يضم $count قياسات';
  }

  @override
  String get resetTitle => 'إعادة تعيين القيم؟';

  @override
  String get resetConfirm =>
      'سيعود الجنس والطول والوزن والعمر إلى القيم الافتراضية.';

  @override
  String get reset => 'إعادة تعيين';
}

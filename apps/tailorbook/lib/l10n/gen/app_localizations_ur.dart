// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Urdu (`ur`).
class AppLocalizationsUr extends AppLocalizations {
  AppLocalizationsUr([String locale = 'ur']) : super(locale);

  @override
  String get appTitle => 'ٹیلر بک';

  @override
  String get navSettings => 'ترتیبات';

  @override
  String get actionSave => 'محفوظ کریں';

  @override
  String get actionDelete => 'مٹائیں';

  @override
  String get actionCancel => 'رہنے دیں';

  @override
  String get actionRetry => 'دوبارہ کوشش کریں';

  @override
  String get actionRefresh => 'تازہ کریں';

  @override
  String get errorGeneric => 'کچھ غلط ہو گیا۔ دوبارہ کوشش کریں۔';

  @override
  String get errorOffline => 'انٹرنیٹ نہیں ہے۔ کنکشن دیکھیں۔';

  @override
  String get errorTimeout => 'سرور جواب دینے میں دیر کر رہا ہے۔';

  @override
  String get errorServer => 'سرور میں مسئلہ ہے۔ تھوڑی دیر بعد کوشش کریں۔';

  @override
  String get errorSession => 'آپ کا سیشن ختم ہو گیا۔ دوبارہ لاگ اِن کریں۔';

  @override
  String get errorNotFound => 'یہ چیز اب موجود نہیں۔';

  @override
  String get errorConflict =>
      'یہ کسی اور ڈیوائس پر بدلا گیا۔ تازہ کر کے دوبارہ کوشش کریں۔';

  @override
  String get errorStorage => 'اس فون پر محفوظ نہیں ہو سکا۔ کیا جگہ بھر گئی ہے؟';

  @override
  String get errorValidation => 'نشان زدہ خانے دیکھیں۔';

  @override
  String get settingsTitle => 'ترتیبات';

  @override
  String get settingsAppearance => 'شکل و صورت';

  @override
  String get settingsTheme => 'تھیم';

  @override
  String get themeSystem => 'سسٹم';

  @override
  String get themeLight => 'روشن';

  @override
  String get themeDark => 'گہرا';

  @override
  String get settingsLanguage => 'زبان';

  @override
  String get languageSystem => 'سسٹم';

  @override
  String get settingsData => 'ڈیٹا';

  @override
  String get dataModeOffline => 'آف لائن — ڈیٹا اسی فون پر';

  @override
  String get dataModeOnline => 'آن لائن — ڈیٹا سرور پر';

  @override
  String get dataModeHybrid => 'ہائبرڈ — آف لائن چلے، نیٹ آنے پر سنک';

  @override
  String get syncNow => 'ابھی سنک کریں';

  @override
  String get syncNever => 'ابھی سنک نہیں ہوا';

  @override
  String get syncInProgress => 'سنک ہو رہا ہے…';

  @override
  String syncLastAt(DateTime time) {
    final intl.DateFormat timeDateFormat = intl.DateFormat(
      'yMMMd Hm',
      localeName,
    );
    final String timeString = timeDateFormat.format(time);

    return 'آخری سنک $timeString';
  }

  @override
  String syncPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تبدیلیاں باقی',
      one: '1 تبدیلی باقی',
      zero: 'سب تبدیلیاں سنک ہو گئیں',
    );
    return '$_temp0';
  }

  @override
  String get offlineBannerOnline =>
      'آپ آف لائن ہیں۔ کچھ کاموں کے لیے انٹرنیٹ چاہیے۔';

  @override
  String get offlineBannerHybrid =>
      'آپ آف لائن ہیں۔ تبدیلیاں محفوظ ہیں اور بعد میں سنک ہو جائیں گی۔';

  @override
  String get settingsAccount => 'اکاؤنٹ';

  @override
  String get settingsBackup => 'بیک اپ';

  @override
  String get loginTitle => 'سائن اِن';

  @override
  String get loginEmail => 'ای میل';

  @override
  String get loginEmailInvalid => 'درست ای میل لکھیں';

  @override
  String get loginPassword => 'پاس ورڈ';

  @override
  String get loginPasswordRequired => 'اپنا پاس ورڈ لکھیں';

  @override
  String get loginSubmit => 'سائن اِن';

  @override
  String get loginWrongCredentials => 'ای میل یا پاس ورڈ غلط ہے۔';

  @override
  String get signOut => 'سائن آؤٹ';

  @override
  String get signOutTitle => 'سائن آؤٹ کریں؟';

  @override
  String get signOutMessage =>
      'ایپ استعمال کرنے کے لیے دوبارہ سائن اِن کرنا ہوگا۔';

  @override
  String get onboarding1Title => 'تیز اور آسان';

  @override
  String get onboarding1Body => 'ہر چیز بس ایک ٹیپ کی دوری پر۔';

  @override
  String get onboarding2Title => 'انٹرنیٹ کے بغیر بھی';

  @override
  String get onboarding2Body =>
      'آف لائن کام جاری رکھیں۔ آپ کا ڈیٹا ڈیوائس پر محفوظ ہے۔';

  @override
  String get onboarding3Title => 'آپ کا اور نجی';

  @override
  String get onboarding3Body => 'آپ کا ڈیٹا محفوظ اور آپ کے اختیار میں ہے۔';

  @override
  String get onboardingSkip => 'چھوڑیں';

  @override
  String get onboardingNext => 'اگلا';

  @override
  String get onboardingStart => 'شروع کریں';

  @override
  String get backupExport => 'فائل میں بیک اپ';

  @override
  String get backupExportHint =>
      'سارا ڈیٹا محفوظ کریں اور فائل سنبھال کر رکھیں۔';

  @override
  String get backupRestore => 'فائل سے واپس لائیں';

  @override
  String get backupRestoreHint => 'اس ڈیوائس کا ڈیٹا بیک اپ سے بدل دیں۔';

  @override
  String get backupRestoreTitle => 'سارا ڈیٹا بدل دیں؟';

  @override
  String get backupRestoreMessage =>
      'اس ڈیوائس کی ہر چیز بیک اپ سے بدل جائے گی۔ یہ واپس نہیں ہو سکتا۔';

  @override
  String backupRestored(int rows) {
    return '$rows ریکارڈ واپس آ گئے';
  }

  @override
  String get updateRequiredTitle => 'اپ ڈیٹ ضروری ہے';

  @override
  String get updateRequiredMessage =>
      'یہ ورژن اب نہیں چلتا۔ جاری رکھنے کے لیے اپ ڈیٹ کریں۔';

  @override
  String get updateNow => 'اپ ڈیٹ';

  @override
  String get updateAvailable => 'نیا ورژن آ گیا ہے';

  @override
  String get updateLater => 'بعد میں';

  @override
  String get settingsSecurity => 'حفاظت';

  @override
  String get settingsNotifications => 'اطلاعات';

  @override
  String get appLockSwitch => 'فنگر پرنٹ یا چہرے سے لاک';

  @override
  String get appLockHint =>
      'ایپ کھلنے پر یا 30 سیکنڈ بعد واپس آنے پر ان لاک مانگیں۔';

  @override
  String get appLockUnavailable =>
      'اس ڈیوائس پر فنگر پرنٹ، چہرہ یا پن لاک نہیں ہے۔';

  @override
  String get appLockTitle => 'ایپ لاک ہے';

  @override
  String get appLockUnlock => 'ان لاک کریں';

  @override
  String get appLockReason => 'جاری رکھنے کے لیے ان لاک کریں';

  @override
  String get notificationsAllow => 'اطلاعات کی اجازت دیں';

  @override
  String get notificationsAllowed => 'اطلاعات آن ہیں';

  @override
  String get notificationsDenied =>
      'اطلاعات بند ہیں۔ سسٹم سیٹنگز سے آن کر سکتے ہیں۔';

  @override
  String get notificationsTest => 'آزمائشی یاد دہانی بھیجیں';

  @override
  String get notificationsTestHint =>
      '5 سیکنڈ میں آئے گی، چاہے ایپ بند کر دیں۔';

  @override
  String get notificationsTestScheduled =>
      'یاد دہانی 5 سیکنڈ بعد کے لیے لگ گئی';

  @override
  String get notificationsTestTitle => 'کام کر رہا ہے!';

  @override
  String get notificationsTestBody => 'سیٹنگز کھولنے کے لیے ٹیپ کریں۔';

  @override
  String get deleteAccount => 'اکاؤنٹ ختم کریں';

  @override
  String get deleteAccountTitle => 'اپنا اکاؤنٹ ختم کریں؟';

  @override
  String get deleteAccountMessage =>
      'آپ کا اکاؤنٹ اور اس کا ڈیٹا سرور اور اس ڈیوائس سے ہٹا دیا جائے گا۔ یہ واپس نہیں ہو سکتا۔';

  @override
  String get settingsPrivacy => 'پرائیویسی';

  @override
  String get settingsAbout => 'ایپ کے بارے میں';

  @override
  String get privacyAnalytics => 'استعمال کے اعداد و شمار بھیجیں';

  @override
  String get privacyAnalyticsHint =>
      'گمنام اسکرینز اور کام، ایپ بہتر بنانے کے لیے۔';

  @override
  String get privacyCrashReports => 'خرابی کی رپورٹ بھیجیں';

  @override
  String get privacyCrashReportsHint =>
      'کچھ ٹوٹنے پر تکنیکی تفصیل۔ کوئی ذاتی ڈیٹا نہیں۔';

  @override
  String get aboutPrivacyPolicy => 'پرائیویسی پالیسی';

  @override
  String get aboutTerms => 'استعمال کی شرائط';

  @override
  String get aboutLicenses => 'اوپن سورس لائسنس';

  @override
  String get aboutVersion => 'ورژن';

  @override
  String get reviewSection => 'رائے';

  @override
  String get reviewRateApp => 'ایپ کو ریٹ کریں';

  @override
  String get reviewRateAppHint =>
      'آپ کا ریویو دوسروں کو ایپ ڈھونڈنے میں مدد دیتا ہے';

  @override
  String get notificationsWhy =>
      'ہم نوٹیفکیشن صرف آپ کی اپنی لگائی یاد دہانیوں کے لیے استعمال کرتے ہیں۔ آپ انہیں کبھی بھی بند کر سکتے ہیں۔';

  @override
  String get permissionContinue => 'جاری رکھیں';

  @override
  String get permissionNotNow => 'ابھی نہیں';

  @override
  String get permissionBlocked =>
      'یہ اجازت بند ہے۔ آپ اسے اس ایپ کی سسٹم سیٹنگز میں کھول سکتے ہیں۔';

  @override
  String get permissionOpenSettings => 'سیٹنگز کھولیں';

  @override
  String get debugMenu => 'ڈیولپر مینو';

  @override
  String get debugMenuHint =>
      'سرور، نیٹ ورک لاگ، سنک اور ٹیسٹ ٹولز۔ پروڈکشن بلڈ میں نہیں۔';

  @override
  String get debugBuild => 'بلڈ';

  @override
  String get debugEnvironment => 'انوائرنمنٹ';

  @override
  String get debugDataMode => 'ڈیٹا موڈ';

  @override
  String get debugServer => 'سرور';

  @override
  String get debugBaseUrl => 'API بیس URL';

  @override
  String get debugBaseUrlHint => 'خالی = env فائل والا';

  @override
  String get debugMockServer => 'موک سرور';

  @override
  String get debugMockServerHint =>
      'ہر درخواست کا جواب میموری سے، بیک اینڈ کی ضرورت نہیں';

  @override
  String get debugSave => 'محفوظ کریں';

  @override
  String get debugReset => 'ری سیٹ';

  @override
  String get debugRestartToApply =>
      'محفوظ ہو گیا۔ لاگو کرنے کے لیے ایپ دوبارہ کھولیں۔';

  @override
  String get debugSlowNetwork => 'سست نیٹ ورک (2 سیکنڈ)';

  @override
  String get debugFlakyNetwork => 'کمزور نیٹ ورک (30% ناکام)';

  @override
  String get debugClearMockData => 'موک سرور کا ڈیٹا صاف کریں';

  @override
  String get debugCleared => 'صاف ہو گیا';

  @override
  String get debugNetworkLog => 'نیٹ ورک لاگ';

  @override
  String debugRequestCount(int count) {
    return '$count درخواستیں';
  }

  @override
  String get debugNoRequests => 'ابھی کوئی درخواست نہیں';

  @override
  String get debugClear => 'صاف کریں';

  @override
  String get debugSync => 'سنک';

  @override
  String get debugPending => 'سنک کے انتظار میں';

  @override
  String get debugLastSynced => 'آخری سنک';

  @override
  String get debugNever => 'کبھی نہیں';

  @override
  String get debugSyncNow => 'ابھی سنک کریں';

  @override
  String get debugFlags => 'ریموٹ کنفگ';

  @override
  String get debugNoFlags => 'کوئی فلیگ نہیں';

  @override
  String get debugRefresh => 'تازہ کریں';

  @override
  String get debugTools => 'ٹولز';

  @override
  String get debugTestNotification => 'ٹیسٹ نوٹیفکیشن دکھائیں';

  @override
  String get debugTestCrash => 'ٹیسٹ کریش رپورٹ بھیجیں';

  @override
  String get debugTestCrashSent =>
      'ٹیسٹ کریش رپورٹ بھیج دی (اگر کریش رپورٹس آن ہیں)';

  @override
  String get businessSectionTitle => 'کاروبار';

  @override
  String get businessProfileTitle => 'دکان کی معلومات';

  @override
  String get businessProfileHint => 'نام، رابطہ، کرنسی، رسید';

  @override
  String get businessProfileSaved => 'دکان کی معلومات محفوظ ہو گئیں';

  @override
  String get businessCountrySearch => 'ملک یا کرنسی تلاش کریں';

  @override
  String get businessCurrencySymbol => 'کرنسی کی علامت';

  @override
  String get businessOrdersSection => 'آرڈر';

  @override
  String get businessOrderPrefix => 'آرڈر نمبر کا سابقہ';

  @override
  String businessNextOrder(String number) {
    return 'اگلا آرڈر: $number';
  }

  @override
  String get businessPrefixRequired => 'سابقہ لکھیں، مثلاً TB-';

  @override
  String get businessDeliveryDays => 'عام ترسیل کا وقت';

  @override
  String businessDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دن',
      one: '1 دن',
      zero: 'اسی دن',
    );
    return '$_temp0';
  }

  @override
  String get businessTax => 'ٹیکس';

  @override
  String get businessTaxHint =>
      'نئے آرڈرز میں شامل ہوگا۔ نہ ہو تو خالی چھوڑ دیں۔';

  @override
  String get businessReminderTime => 'روزانہ یاد دہانی';

  @override
  String get businessReminderHint => 'واجب آرڈرز کی یاد دہانی کب ہو';

  @override
  String get businessInvoiceSection => 'رسیدیں';

  @override
  String get businessInvoiceTerms => 'رسید پر شرائط';

  @override
  String get businessInvoiceTermsHint =>
      'مثلاً براہ کرم 30 دن کے اندر وصول کریں۔';

  @override
  String get garmentLibraryTitle => 'لباس اور قیمتیں';

  @override
  String get garmentLibraryHint =>
      'قیمتیں طے کریں، چھپائیں، اپنے ڈیزائن شامل کریں';

  @override
  String garmentLibrarySummary(int total, int hidden) {
    return '$total لباس · $hidden چھپے ہوئے';
  }

  @override
  String get garmentNew => 'نیا لباس';

  @override
  String garmentFieldCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ناپ',
      one: '1 ناپ',
    );
    return '$_temp0';
  }

  @override
  String get garmentNoPrice => 'قیمت نہیں';

  @override
  String get garmentSaved => 'لباس محفوظ ہو گیا';

  @override
  String get garmentDeleted => 'لباس حذف ہو گیا';

  @override
  String get garmentDeleteTitle => 'یہ لباس حذف کریں؟';

  @override
  String get garmentDeleteMessage => 'پرانے آرڈرز کی تفصیل محفوظ رہے گی۔';

  @override
  String get garmentDetails => 'تفصیل';

  @override
  String get garmentName => 'لباس کا نام';

  @override
  String get garmentNameRequired => 'براہ کرم نام لکھیں';

  @override
  String get garmentCategory => 'قسم';

  @override
  String get garmentBuiltInHint =>
      'پہلے سے موجود لباس۔ آپ اس کی قیمت اور اضافی ناپ شامل کر سکتے ہیں۔';

  @override
  String get garmentPricing => 'قیمت';

  @override
  String get garmentPrice => 'فی جوڑا سلائی';

  @override
  String get garmentPriceHint => 'نئے آرڈرز میں خود بخود لگ جائے گی';

  @override
  String get garmentShowWhenOrdering => 'آرڈر بک کرتے وقت دکھائیں';

  @override
  String garmentFieldsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ناپ',
      one: '1 ناپ',
    );
    return '$_temp0';
  }

  @override
  String get garmentFieldsRequired => 'کم از کم ایک ناپ شامل کریں';

  @override
  String get garmentAddField => 'ناپ شامل کریں';

  @override
  String get garmentCreateField => 'نیا ناپ بنائیں';

  @override
  String get garmentNewFieldName => 'ناپ کا نام';

  @override
  String get garmentFieldRegion => 'جسم کا حصہ';

  @override
  String get garmentStylesTitle => 'ڈیزائن کے انتخاب';

  @override
  String get expensesTitle => 'اخراجات';

  @override
  String get expensesHint => 'کرایہ، تنخواہیں، سامان';

  @override
  String get expensesMonthTotal => 'اس ماہ خرچ';

  @override
  String get expensesEmpty => 'کوئی خرچ درج نہیں';

  @override
  String get expensesEmptyHint =>
      'اصل منافع دیکھنے کے لیے کرایہ، تنخواہیں اور سامان درج کریں۔';

  @override
  String get expenseNew => 'خرچ شامل کریں';

  @override
  String get expenseEdit => 'خرچ میں ترمیم';

  @override
  String get expenseAmount => 'رقم';

  @override
  String get expenseAmountRequired => 'رقم لکھیں';

  @override
  String get expenseCategory => 'قسم';

  @override
  String get expenseDate => 'تاریخ';

  @override
  String get expenseSaved => 'خرچ محفوظ ہو گیا';

  @override
  String get expenseDeleteTitle => 'یہ خرچ حذف کریں؟';

  @override
  String get expensePreviousMonth => 'پچھلا مہینہ';

  @override
  String get expenseNextMonth => 'اگلا مہینہ';

  @override
  String get reportsTitle => 'رپورٹس';

  @override
  String get reportsHint => 'آمدنی، اخراجات، منافع، مقبول لباس';

  @override
  String get reportsThisMonth => 'اس ماہ';

  @override
  String get reportsLastMonth => 'پچھلے ماہ';

  @override
  String get reportsLast3Months => '3 ماہ';

  @override
  String get reportsThisYear => 'اس سال';

  @override
  String get reportsRevenue => 'وصولی';

  @override
  String get reportsExpenses => 'اخراجات';

  @override
  String get reportsProfit => 'منافع';

  @override
  String get reportsBookedValue => 'آرڈرز کی مالیت';

  @override
  String get reportsOrdersBooked => 'بک شدہ آرڈر';

  @override
  String get reportsOrdersDelivered => 'حوالے کیے گئے';

  @override
  String get reportsOutstanding => 'باقی رقم';

  @override
  String get reportsPieces => 'جوڑے';

  @override
  String get reportsTopGarments => 'سب سے زیادہ آرڈر';

  @override
  String get reportsByMethod => 'ادائیگی کا طریقہ';

  @override
  String get reportsExpensesByCategory => 'اخراجات بلحاظ قسم';

  @override
  String get reportsNoOrders => 'اس مدت میں کوئی آرڈر نہیں';

  @override
  String get reportsNoPayments => 'اس مدت میں کوئی ادائیگی نہیں';

  @override
  String get reportsExport => 'پی ڈی ایف شیئر کریں';

  @override
  String get reportsExportFailed => 'پی ڈی ایف نہیں بن سکی';

  @override
  String get reportsPdfFooter => 'ٹیلر بک سے تیار کردہ — آف لائن';

  @override
  String get businessExpressPercent => 'ایکسپریس اضافی چارج';

  @override
  String get businessExpressPercentHint =>
      'ایکسپریس آرڈر پر سلائی کی قیمت کا اتنا فیصد خود بخود لگے گا۔ 0 = بند۔';

  @override
  String get importTitle => 'ایکسل / CSV سے لائیں';

  @override
  String get importHint => 'اپنا پرانا گاہکوں کا رجسٹر ایپ میں لائیں';

  @override
  String get importIntroTitle => 'اپنا رجسٹر ساتھ لائیں';

  @override
  String get importIntroBody =>
      'نام، فون نمبر اور ناپ سیدھے شیٹ سے آ جاتے ہیں۔ فائل آپ کے فون پر ہی رہتی ہے۔';

  @override
  String get importStep1 =>
      'ایکسل یا گوگل شیٹس میں شیٹ کو CSV (UTF-8) کے طور پر محفوظ کریں۔';

  @override
  String get importStep2 => 'یہاں فائل چنیں۔';

  @override
  String get importStep3 => 'ہر کالم کیا ہے، دیکھ لیں، پھر لے آئیں۔';

  @override
  String get importPick => 'CSV فائل چنیں';

  @override
  String get importTemplate => 'نمونہ فائل شیئر کریں';

  @override
  String get importUnreadable =>
      'یہ فائل پڑھی نہیں جا سکی۔ اسے CSV میں محفوظ کر کے دوبارہ کوشش کریں۔';

  @override
  String get importEmpty =>
      'فائل میں سرخیوں کی ایک قطار اور کم از کم ایک گاہک ہونا چاہیے۔';

  @override
  String importRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count قطاریں',
      one: '1 قطار',
    );
    return '$_temp0';
  }

  @override
  String get importChangeFile => 'فائل بدلیں';

  @override
  String get importGarment => 'ناپ کس لباس کے ہیں';

  @override
  String get importGarmentNone => 'ناپ نہیں';

  @override
  String get importGarmentHint =>
      'ناپ والے کالم (چھاتی، کمر…) اس لباس کے لیے محفوظ ہوں گے۔';

  @override
  String get importColumns => 'کالم';

  @override
  String importColumnSample(String sample) {
    return 'مثلاً $sample';
  }

  @override
  String get importIgnore => 'یہ کالم چھوڑ دیں';

  @override
  String get importNeedsName => 'بتائیں کس کالم میں گاہکوں کے نام ہیں۔';

  @override
  String get importPreview => 'جھلک';

  @override
  String importMeasurementsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ناپ',
      one: '1 ناپ',
    );
    return '$_temp0';
  }

  @override
  String importAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count گاہک لائیں',
      one: '1 گاہک لائیں',
    );
    return '$_temp0';
  }

  @override
  String importProgress(int done, int total) {
    return '$total میں سے $done آ گئے…';
  }

  @override
  String get importDoneTitle => 'رجسٹر آ گیا';

  @override
  String get importDoneImported => 'نئے گاہک';

  @override
  String get importDoneDuplicates => 'پہلے سے موجود (وہی فون)';

  @override
  String get importDoneEmpty => 'نام نہیں تھا، چھوڑ دیے';

  @override
  String get importDoneFailed => 'محفوظ نہ ہو سکے';

  @override
  String get importDoneMeasurements => 'ناپ کے ریکارڈ';

  @override
  String get importViewCustomers => 'گاہک دیکھیں';

  @override
  String get importAnother => 'ایک اور فائل لائیں';

  @override
  String get importColName => 'نام';

  @override
  String get importColPhone => 'فون';

  @override
  String get importColWhatsApp => 'واٹس ایپ';

  @override
  String get importColAddress => 'پتہ';

  @override
  String get importColNotes => 'نوٹس';

  @override
  String get businessShopSectionHint => 'انوائس اور پیغامات پر چھپتا ہے';

  @override
  String get businessContactSectionHint => 'گاہک یہ ہر انوائس پر دیکھتے ہیں';

  @override
  String get businessRegionSectionHint => 'رقم اور ناپ کا انداز';

  @override
  String get businessOrdersSectionHint => 'نمبر، ڈیلیوری کا وقت اور چارجز';

  @override
  String get businessInvoiceSectionHint => 'ہر انوائس کے نیچے دکھائی دیتا ہے';

  @override
  String get businessCountry => 'ملک';

  @override
  String get businessUnit => 'ناپ کی اکائی';

  @override
  String get garmentDetailsHint => 'آرڈر بُک کرتے وقت ایسے نظر آئے گا';

  @override
  String get garmentPricingHint => 'اس کپڑے کا آپ کا عام ریٹ';

  @override
  String get garmentFieldsHint => 'اس کپڑے کے لیے آپ کیا ناپتے ہیں';

  @override
  String get garmentStylesHint => 'ہر پیس پر ڈیزائن کے انتخاب';

  @override
  String get garmentNameHint => 'مثلاً شیروانی';

  @override
  String get navHome => 'ہوم';

  @override
  String get navCustomers => 'گاہک';

  @override
  String get navOrders => 'آرڈرز';

  @override
  String get navWorkshop => 'ورکشاپ';

  @override
  String get navMore => 'مزید';

  @override
  String get actionAdd => 'شامل کریں';

  @override
  String get actionEdit => 'ترمیم';

  @override
  String get actionDone => 'مکمل';

  @override
  String get actionNext => 'اگلا';

  @override
  String get actionBack => 'واپس';

  @override
  String get actionShare => 'شیئر';

  @override
  String get actionPrint => 'پرنٹ';

  @override
  String get actionCall => 'کال';

  @override
  String get actionWhatsApp => 'واٹس ایپ';

  @override
  String get actionSearch => 'تلاش';

  @override
  String get actionClear => 'صاف کریں';

  @override
  String get actionSeeAll => 'سب دیکھیں';

  @override
  String get actionCopy => 'کاپی';

  @override
  String get actionClose => 'بند کریں';

  @override
  String get actionConfirm => 'تصدیق';

  @override
  String get actionUndo => 'واپس لیں';

  @override
  String get commonNotes => 'نوٹس';

  @override
  String get commonOptional => 'اختیاری';

  @override
  String get commonToday => 'آج';

  @override
  String get commonTomorrow => 'کل';

  @override
  String get commonYesterday => 'گزشتہ کل';

  @override
  String get commonTotal => 'کل رقم';

  @override
  String get commonPaid => 'ادا شدہ';

  @override
  String get commonBalance => 'بقایا';

  @override
  String get commonDue => 'ڈلیوری';

  @override
  String get commonNone => 'کوئی نہیں';

  @override
  String commonPieces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count پیس',
      one: '1 پیس',
    );
    return '$_temp0';
  }

  @override
  String commonDaysLate(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days دن لیٹ',
      one: '1 دن لیٹ',
    );
    return '$_temp0';
  }

  @override
  String commonInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days دن میں',
      one: 'کل',
      zero: 'آج',
    );
    return '$_temp0';
  }

  @override
  String get whatsAppMissing => 'اس گاہک کا فون نمبر موجود نہیں۔';

  @override
  String get openFailed => 'اس فون پر ایپ نہیں کھل سکی۔';

  @override
  String get unitInch => 'انچ';

  @override
  String get unitCm => 'سینٹی میٹر';

  @override
  String get genderUnspecified => 'نامعلوم';

  @override
  String get genderMale => 'مرد';

  @override
  String get genderFemale => 'خاتون';

  @override
  String get genderOther => 'دیگر';

  @override
  String get fitSlim => 'سلم فٹ';

  @override
  String get fitRegular => 'ریگولر فٹ';

  @override
  String get fitLoose => 'کھلی فٹنگ';

  @override
  String get statusBooked => 'بک';

  @override
  String get statusInProgress => 'تیاری میں';

  @override
  String get statusTrial => 'ٹرائل';

  @override
  String get statusReady => 'تیار';

  @override
  String get statusDelivered => 'ڈلیور';

  @override
  String get statusCancelled => 'منسوخ';

  @override
  String get stageReceived => 'وصول';

  @override
  String get stageCutting => 'کٹنگ';

  @override
  String get stageStitching => 'سلائی';

  @override
  String get stageFinishing => 'فنشنگ';

  @override
  String get stageTrial => 'ٹرائل فٹنگ';

  @override
  String get stageReady => 'تیار';

  @override
  String get stageDelivered => 'ڈلیور';

  @override
  String get methodCash => 'نقد';

  @override
  String get methodBankTransfer => 'بینک ٹرانسفر';

  @override
  String get methodCard => 'کارڈ';

  @override
  String get methodMobileWallet => 'موبائل والٹ';

  @override
  String get methodOther => 'دیگر';

  @override
  String get paymentKindAdvance => 'ایڈوانس';

  @override
  String get paymentKindPayment => 'ادائیگی';

  @override
  String get paymentKindRefund => 'واپسی';

  @override
  String get fabricCustomer => 'گاہک کا کپڑا';

  @override
  String get fabricShop => 'دکان کا کپڑا';

  @override
  String get expenseRent => 'کرایہ';

  @override
  String get expenseElectricity => 'بجلی';

  @override
  String get expenseSalaries => 'تنخواہیں اور اجرت';

  @override
  String get expenseFabric => 'کپڑے کی خریداری';

  @override
  String get expenseMaterials => 'بٹن، دھاگا اور لیس';

  @override
  String get expenseTransport => 'ٹرانسپورٹ';

  @override
  String get expenseMachinery => 'مشینری';

  @override
  String get expenseMaintenance => 'مرمت';

  @override
  String get expensePackaging => 'پیکنگ';

  @override
  String get expenseMarketing => 'مارکیٹنگ';

  @override
  String get expenseOther => 'دیگر';

  @override
  String get categoryPakistani => 'پاکستانی';

  @override
  String get categoryIndian => 'انڈین';

  @override
  String get categoryArabic => 'عربی';

  @override
  String get categoryFormal => 'فارمل اور آفس';

  @override
  String get categoryWesternMen => 'مغربی مردانہ';

  @override
  String get categoryWesternWomen => 'مغربی زنانہ';

  @override
  String get categoryAfrican => 'افریقی';

  @override
  String get categoryBridal => 'دلہن / دولہا';

  @override
  String get categoryKids => 'بچے';

  @override
  String get categoryUniform => 'یونیفارم';

  @override
  String get categorySportswear => 'اسپورٹس';

  @override
  String get categoryAlteration => 'آلٹریشن';

  @override
  String get categoryCustom => 'میرے ڈیزائن';

  @override
  String get audienceMen => 'مرد';

  @override
  String get audienceWomen => 'خواتین';

  @override
  String get audienceKids => 'بچے';

  @override
  String get audienceUnisex => 'سب';

  @override
  String get regionNeck => 'گلا';

  @override
  String get regionTorso => 'چھاتی اور تیرا';

  @override
  String get regionArm => 'بازو';

  @override
  String get regionWaist => 'کمر اور ہپ';

  @override
  String get regionLeg => 'ٹانگیں';

  @override
  String get regionLength => 'لمبائیاں';

  @override
  String get regionOther => 'دیگر';

  @override
  String get garmentPickerTitle => 'لباس منتخب کریں';

  @override
  String get garmentPickerSearch => 'تلاش: قمیض، سوٹ، عبایا…';

  @override
  String get garmentPickerAll => 'سب';

  @override
  String get garmentPickerEmpty => 'کوئی لباس نہیں ملا';

  @override
  String get customersTitle => 'گاہک';

  @override
  String customersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count گاہک',
      one: '1 گاہک',
      zero: 'ابھی کوئی گاہک نہیں',
    );
    return '$_temp0';
  }

  @override
  String get customersSearchHint => 'نام، فون یا C-کوڈ تلاش کریں';

  @override
  String get customersFilterAll => 'سب';

  @override
  String get customersFilterVip => 'VIP';

  @override
  String get customersFilterBalance => 'بقایا والے';

  @override
  String get customersNoResults => 'کوئی گاہک نہیں ملا';

  @override
  String get customersEmptyTitle => 'آپ کی گاہک ڈائری خالی ہے';

  @override
  String get customersEmptyMessage =>
      'پہلا گاہک شامل کریں تاکہ اس کا ناپ اور آرڈر محفوظ ہوں۔ سب کچھ اسی فون میں رہتا ہے۔';

  @override
  String customerOpenOrders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count جاری آرڈر',
      one: '1 جاری آرڈر',
    );
    return '$_temp0';
  }

  @override
  String get customerNew => 'نیا گاہک';

  @override
  String get customerEdit => 'گاہک میں ترمیم';

  @override
  String get customerNewFamily => 'خاندان کا نیا فرد';

  @override
  String get customerEditFamily => 'خاندان کے فرد میں ترمیم';

  @override
  String get customerSaved => 'گاہک محفوظ ہو گیا';

  @override
  String get customerDeleted => 'گاہک حذف ہو گیا';

  @override
  String get customerDeleteTitle => 'یہ گاہک حذف کریں؟';

  @override
  String get customerDeleteMessage =>
      'اس کے آرڈر اور ادائیگیاں آپ کے ریکارڈ میں رہیں گی۔';

  @override
  String get customerNameRequired => 'گاہک کا نام لکھیں';

  @override
  String get customerPhoneInvalid => 'درست فون نمبر لکھیں';

  @override
  String get customerEmailInvalid => 'درست ای میل لکھیں';

  @override
  String customerFamilyOf(String name) {
    return '$name کا خاندان';
  }

  @override
  String get customerSectionContact => 'رابطہ';

  @override
  String get customerSectionPersonal => 'ذاتی معلومات';

  @override
  String get customerName => 'پورا نام';

  @override
  String get customerRelation => 'رشتہ';

  @override
  String get customerRelationHint => 'بیٹا، بیوی، بھائی…';

  @override
  String get customerPhone => 'فون نمبر';

  @override
  String get customerWhatsApp => 'واٹس ایپ نمبر';

  @override
  String get customerWhatsAppSame => 'اسی نمبر پر واٹس ایپ ہے';

  @override
  String get customerEmail => 'ای میل';

  @override
  String get customerAddress => 'پتہ';

  @override
  String get customerBirthday => 'سالگرہ';

  @override
  String get customerBirthdayNotSet =>
      'درج نہیں — مبارکباد بھیجنے کے لیے شامل کریں';

  @override
  String get customerVip => 'VIP گاہک';

  @override
  String get customerVipHint => 'ستارے کے ساتھ نمایاں';

  @override
  String get customerNotesHint => 'پسند، جسم کی ساخت، پسندیدہ ڈیزائن…';

  @override
  String get customerDuplicateTitle => 'یہ نمبر پہلے سے محفوظ ہے';

  @override
  String customerDuplicateMessage(String name, String code) {
    return '$name ($code) کا یہی نمبر ہے۔';
  }

  @override
  String get customerDuplicateOpen => 'کھولیں';

  @override
  String get customerNewOrder => 'نیا آرڈر';

  @override
  String customerWhatsAppGreeting(String name, String shop) {
    return 'السلام علیکم $name، میں $shop سے بات کر رہا ہوں۔';
  }

  @override
  String get customerMeasure => 'ناپ';

  @override
  String get customerTotalOrdered => 'کل آرڈر';

  @override
  String get customerMeasurements => 'ناپ';

  @override
  String get customerNoMeasurements => 'ابھی کوئی ناپ نہیں۔';

  @override
  String get customerTakeMeasurements => 'ابھی لیں';

  @override
  String customerVersions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ورژن',
      one: '1 ورژن',
    );
    return '$_temp0';
  }

  @override
  String get customerUpdateMeasurements => 'ناپ اپ ڈیٹ کریں';

  @override
  String get customerOrders => 'آرڈرز';

  @override
  String get customerNoOrders => 'ابھی کوئی آرڈر نہیں۔';

  @override
  String get customerFamily => 'خاندان';

  @override
  String get customerAddFamily => 'فرد شامل کریں';

  @override
  String get customerNoFamily =>
      'خاندان کے افراد شامل کریں تاکہ سب کے ناپ ایک جگہ رہیں۔';

  @override
  String get customerAbout => 'تفصیلات';

  @override
  String get customerBalanceDue => 'باقی رقم';

  @override
  String get customerSendReminder => 'واٹس ایپ پر باقی رقم کی یاد دہانی بھیجیں';

  @override
  String customerPaymentReminderMessage(
    String name,
    String amount,
    String shop,
  ) {
    return 'السلام علیکم $name، $shop کی طرف سے یاد دہانی: آپ کی باقی رقم $amount ہے۔ شکریہ!';
  }

  @override
  String get customerLedger => 'کھاتہ';

  @override
  String get customerLedgerLess => 'کم دکھائیں';

  @override
  String customerLedgerOrder(String number) {
    return 'آرڈر $number';
  }

  @override
  String customerLedgerBalance(String amount) {
    return 'باقی $amount';
  }

  @override
  String get customerSectionContactHint =>
      'کال، واٹس ایپ اپڈیٹس اور یاد دہانی کے لیے';

  @override
  String get customerSectionPersonalHint =>
      'خوش آمدید کہنے اور ان کی پسند یاد رکھنے میں مدد';

  @override
  String get customerNotesSectionHint => 'یہ صرف آپ دیکھ سکتے ہیں';

  @override
  String get customerPhoneHint => '0300 1234567';

  @override
  String get customerNameHint => 'مثلاً محمد عثمان';

  @override
  String get dashboardNewOrder => 'نیا آرڈر';

  @override
  String get dashboardAtAGlance => 'ایک نظر میں';

  @override
  String get dashboardDueSoon => 'جلد تیار ہونے والے';

  @override
  String get dashboardNothingDue => 'اگلے چند دنوں میں کوئی آرڈر واجب نہیں۔';

  @override
  String get dashboardOverdueTitle => 'تاخیر والے آرڈر';

  @override
  String get dashboardPipelineTitle => 'ورکشاپ کی صورتحال';

  @override
  String get dashboardWeekTitle => 'اس ہفتے کی بکنگ';

  @override
  String dashboardWeekSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'اس ہفتے $count آرڈر بک ہوئے',
      one: 'اس ہفتے 1 آرڈر بک ہوا',
    );
    return '$_temp0';
  }

  @override
  String get dashboardGoodMorning => 'صبح بخیر';

  @override
  String get dashboardGoodAfternoon => 'سہ پہر بخیر';

  @override
  String get dashboardGoodEvening => 'شام بخیر';

  @override
  String get dashboardOfflineBadge => 'آف لائن چلتی ہے';

  @override
  String get dashboardNewCustomer => 'گاہک';

  @override
  String get dashboardMeasure => 'ناپ';

  @override
  String get dashboardActiveOrders => 'جاری آرڈر';

  @override
  String get dashboardDueToday => 'آج تیار';

  @override
  String get dashboardOverdue => 'تاخیر';

  @override
  String get dashboardReady => 'وصولی کے لیے تیار';

  @override
  String get dashboardMonthRevenue => 'اس ماہ وصولی';

  @override
  String get dashboardOutstanding => 'باقی رقم';

  @override
  String get dashboardStepCustomer => 'گاہک شامل کریں';

  @override
  String get dashboardStepMeasure => 'ناپ لیں';

  @override
  String get dashboardStepOrder => 'آرڈر بک کریں';

  @override
  String get dashboardFirstRunTitle => 'آپ کی دکان تیار ہے';

  @override
  String get dashboardFirstRunBody =>
      'پہلے آرڈر تک صرف تین قدم۔ سب کچھ اسی فون پر محفوظ ہوتا ہے۔';

  @override
  String get dashboardFirstRunAction => 'پہلا گاہک شامل کریں';

  @override
  String get dashboardCalendar => 'کیلنڈر';

  @override
  String get dashboardBackupTitle => 'اپنی ڈائری محفوظ رکھیں';

  @override
  String get dashboardBackupNever =>
      'سارا ریکارڈ صرف اسی فون میں ہے۔ فون گم ہونے یا بدلنے کی صورت کے لیے بیک اپ فائل محفوظ کر لیں۔';

  @override
  String dashboardBackupDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'آخری بیک اپ $days دن پہلے بنا تھا۔ نیا بیک اپ بنا لیں۔',
      one: 'آخری بیک اپ 1 دن پہلے بنا تھا۔ نیا بیک اپ بنا لیں۔',
    );
    return '$_temp0';
  }

  @override
  String get dashboardBackupAction => 'ابھی بیک اپ بنائیں';

  @override
  String dashboardOldestWaiting(int days) {
    return 'سب سے پرانا $days دن';
  }

  @override
  String get guideTitle => 'سیکھیں';

  @override
  String get guideSectionTitle => 'سیکھیں';

  @override
  String get guideMoreTitle => 'سیکھیں اور نئے ٹرینڈز';

  @override
  String get guideMoreHint => 'سلائی کے سبق اور اس سیزن میں کیا چل رہا ہے';

  @override
  String guideUpdated(String date) {
    return 'اپ ڈیٹ: $date';
  }

  @override
  String get guideOffline =>
      'بغیر انٹرنیٹ چلتا ہے · نئے ٹرینڈز ایپ اپ ڈیٹ کے ساتھ آتے ہیں';

  @override
  String get guideSearchHint => 'سبق اور ٹرینڈز تلاش کریں';

  @override
  String get guideTabLessons => 'سبق';

  @override
  String get guideTabTrends => 'ٹرینڈز';

  @override
  String get guideTabSaved => 'محفوظ';

  @override
  String guideProgress(int done, int total) {
    return '$total میں سے $done سبق مکمل';
  }

  @override
  String get guideProgressHint =>
      'طریقہ سیکھیں، مشق کریں، پھر مکمل کا نشان لگائیں';

  @override
  String get guideAllCategories => 'سب';

  @override
  String get guideLevelBeginner => 'آسان';

  @override
  String get guideLevelIntermediate => 'درمیانہ';

  @override
  String get guideLevelAdvanced => 'ماہر';

  @override
  String guideMinutes(int count) {
    return '$count منٹ';
  }

  @override
  String guideStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مراحل',
      one: '1 مرحلہ',
    );
    return '$_temp0';
  }

  @override
  String get guideTools => 'کیا چاہیے';

  @override
  String get guideStepsTitle => 'مرحلہ وار طریقہ';

  @override
  String guideStepLabel(int number) {
    return 'مرحلہ $number';
  }

  @override
  String get guideMistakes => 'عام غلطیاں';

  @override
  String get guideProTips => 'ماہرانہ مشورے';

  @override
  String get guideMarkDone => 'مکمل کا نشان لگائیں';

  @override
  String get guideDone => 'مکمل';

  @override
  String get guideDoneUndo => 'مکمل — واپس لینے کے لیے دبائیں';

  @override
  String get guideNextLesson => 'اگلا سبق';

  @override
  String get guideSave => 'محفوظ کریں';

  @override
  String get guideUnsave => 'محفوظ سے ہٹائیں';

  @override
  String get guideAudienceAll => 'سب کے لیے';

  @override
  String get guideAudienceMen => 'مرد';

  @override
  String get guideAudienceWomen => 'خواتین';

  @override
  String get guideAudienceKids => 'بچے';

  @override
  String get guideHeat1 => 'ابھرتا ہوا';

  @override
  String get guideHeat2 => 'مقبول';

  @override
  String get guideHeat3 => 'بہت مقبول';

  @override
  String get guideTrendLook => 'انداز';

  @override
  String get guideTrendMeasurements => 'کون سے ناپ لیں';

  @override
  String get guideTrendStitching => 'سلائی کا طریقہ';

  @override
  String get guideTrendFabrics => 'کپڑا';

  @override
  String get guideTrendColors => 'رنگ';

  @override
  String get guideTrendBusiness => 'کاروباری مشورہ';

  @override
  String get guideRelatedLessons => 'متعلقہ سبق';

  @override
  String get guideRelatedHint => 'اس انداز کے پیچھے بنیادی طریقہ';

  @override
  String get guideShare => 'شیئر کریں';

  @override
  String guideShareFooter(String shop) {
    return '$shop کی طرف سے';
  }

  @override
  String get guideEmpty => 'کچھ نہیں ملا';

  @override
  String get guideEmptyHint => 'کوئی اور لفظ آزمائیں یا فلٹر ہٹائیں';

  @override
  String get guideSavedEmpty => 'ابھی کچھ محفوظ نہیں';

  @override
  String get guideSavedEmptyHint =>
      'کسی سبق یا ٹرینڈ پر بُک مارک دبائیں، وہ یہاں آ جائے گا';

  @override
  String get guideNotFound => 'یہ مواد دستیاب نہیں';

  @override
  String get guideUnavailable => 'گائیڈ نہیں کھل سکی';

  @override
  String get guideTipOfDay => 'آج کا مشورہ';

  @override
  String get guideSeasonTrends => 'سیزن کے ٹرینڈز';

  @override
  String get guideOpen => 'گائیڈ کھولیں';

  @override
  String get guideFor => 'کس کے لیے';

  @override
  String guideTrendsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ٹرینڈز',
      one: '1 ٹرینڈ',
    );
    return '$_temp0';
  }

  @override
  String guideLessonsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count سبق',
      one: '1 سبق',
    );
    return '$_temp0';
  }

  @override
  String get guideTabDesigns => 'ڈیزائن';

  @override
  String get guideDesignsHint => 'مشہور روایتی انداز اور ان کی سلائی';

  @override
  String get guideClassic1 => 'روایتی';

  @override
  String get guideClassic2 => 'مقبول';

  @override
  String get guideClassic3 => 'ہمیشہ کا پسندیدہ';

  @override
  String get guideClassicLabel => 'روایتی ڈیزائن';

  @override
  String guideDesignsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ڈیزائن',
      one: '1 ڈیزائن',
    );
    return '$_temp0';
  }

  @override
  String guideArtCounter(int index, int total) {
    return '$index / $total';
  }

  @override
  String get guideShowCustomer => 'گاہک کو دکھائیں';

  @override
  String get guideDictionaryTitle => 'تصویری لغت';

  @override
  String get guideDictionaryHint =>
      'گلے، کالر، بازو… گاہک کو دکھا کر ڈیزائن چنوائیں';

  @override
  String guideDictionaryMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نتائج',
      one: '1 نتیجہ',
    );
    return '$_temp0';
  }

  @override
  String guideItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ڈیزائن',
      one: '1 ڈیزائن',
    );
    return '$_temp0';
  }

  @override
  String get guideChartsTitle => 'ناپ کے چارٹ';

  @override
  String get guideChartsHint => 'فیتہ کہاں رکھنا ہے، ایک ایک کر کے';

  @override
  String guidePointsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ناپ',
      one: '1 ناپ',
    );
    return '$_temp0';
  }

  @override
  String get guideChartPoints => 'ناپ کی جگہیں';

  @override
  String get measureTitle => 'ناپ';

  @override
  String get measureSaved => 'ناپ محفوظ ہو گیا';

  @override
  String get measureSave => 'ناپ محفوظ کریں';

  @override
  String get measureHistory => 'تاریخ';

  @override
  String get measureMore => 'مزید اختیارات';

  @override
  String get measureChangeGarment => 'لباس تبدیل کریں';

  @override
  String get measureClearAll => 'تمام ناپ صاف کریں';

  @override
  String get measureChooseGarmentTitle => 'کس لباس کا ناپ لینا ہے؟';

  @override
  String get measureChooseGarmentMessage =>
      'لباس منتخب کریں تاکہ صرف اسی کے ضروری ناپ نظر آئیں۔';

  @override
  String get measureChooseGarment => 'لباس منتخب کریں';

  @override
  String get measureChange => 'تبدیل';

  @override
  String measureProgress(int filled, int total) {
    return '$total میں سے $filled مکمل';
  }

  @override
  String measureLastTaken(String date) {
    return 'آخری ناپ $date';
  }

  @override
  String measureChangedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ناپ بدلے',
      one: '1 ناپ بدلا',
    );
    return '$_temp0';
  }

  @override
  String get measureCopyPrevious => 'پچھلا لیں';

  @override
  String measureLast(String value) {
    return 'پچھلا $value';
  }

  @override
  String measureTooLarge(String max) {
    return 'بہت زیادہ (زیادہ سے زیادہ $max)';
  }

  @override
  String get measureNeedOne => 'کم از کم ایک ناپ لکھیں۔';

  @override
  String get measureNotesHint => 'جسم کی ساخت، دائیں بائیں فرق، فٹنگ نوٹس…';

  @override
  String get measureFit => 'فٹنگ';

  @override
  String get measureStepDown => 'ایک کم';

  @override
  String get measureStepUp => 'ایک زیادہ';

  @override
  String measureSetFraction(String fraction) {
    return 'کسر $fraction لگائیں';
  }

  @override
  String get measureNewVersion => 'نیا ناپ';

  @override
  String get measureHistoryEmpty => 'اس لباس کا کوئی ناپ محفوظ نہیں۔';

  @override
  String get measureCompareHint => 'موازنے کے لیے دو ورژن منتخب کریں۔';

  @override
  String measureVersions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ورژن',
      one: '1 ورژن',
    );
    return '$_temp0';
  }

  @override
  String get measureCompare => 'موازنہ';

  @override
  String get measureNoChanges => 'کوئی تبدیلی نہیں';

  @override
  String get measureCurrent => 'موجودہ';

  @override
  String measureFieldCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ناپ',
      one: '1 ناپ',
    );
    return '$_temp0';
  }

  @override
  String get measureSelectToCompare => 'موازنے کے لیے منتخب کریں';

  @override
  String get measureStartFromThis => 'اسی سے نیا شروع کریں';

  @override
  String get measureDeleteTitle => 'یہ ورژن حذف کریں؟';

  @override
  String get measureDeleteMessage =>
      'بک شدہ آرڈرز میں ان ناپوں کی اپنی کاپی محفوظ رہے گی۔';

  @override
  String get measureShareTitle => 'ناپ شیئر کریں';

  @override
  String get measureShareWhatsApp => 'واٹس ایپ پر بھیجیں';

  @override
  String get measureShareWhatsAppHint =>
      'گاہک کی چیٹ تیار پیغام کے ساتھ کھلے گی';

  @override
  String get measureShareCopy => 'ٹیکسٹ کاپی کریں';

  @override
  String get measureSharePdf => 'PDF شیئر کریں';

  @override
  String get measureCopied => 'کاپی ہو گیا';

  @override
  String get measurePrintOn => 'پرنٹ کریں';

  @override
  String get measurePaperA4 => 'A4';

  @override
  String get measurePaperA5 => 'A5';

  @override
  String get measurePaperThermal => 'تھرمل 80 ملی میٹر';

  @override
  String measureShareHeading(String garment) {
    return '$garment کا ناپ';
  }

  @override
  String get measureSheetTitle => 'ناپ';

  @override
  String get measureSheetCustomer => 'گاہک';

  @override
  String get measureSheetPhone => 'فون';

  @override
  String get measureSheetGarment => 'لباس';

  @override
  String get measureField => 'ناپ';

  @override
  String get measureValue => 'پیمائش';

  @override
  String get measurePrevious => 'پچھلا';

  @override
  String get measureFitHint => 'گاہک کو کیسی فٹنگ پسند ہے';

  @override
  String measureRegionCount(int filled, int total) {
    return '$filled از $total';
  }

  @override
  String get onboardingDiaryTitle => 'آپ کی درزی ڈائری، اب ڈیجیٹل';

  @override
  String get onboardingDiaryBody =>
      'گاہک، ناپ، آرڈر اور ادائیگیاں ایک جگہ — کسی بھی گاہک کا ناپ سیکنڈوں میں تلاش کریں۔';

  @override
  String get onboardingGarmentsTitle => 'ہر لباس، ہر ڈیزائن';

  @override
  String get onboardingGarmentsBody =>
      'شلوار قمیض، کرتا، شیروانی، سوٹ، شرٹ، پتلون، عبایا، لہنگا، اسکول اور دفتری یونیفارم — یا اپنا لباس شامل کریں۔';

  @override
  String get onboardingOfflineTitle => 'نجی اور آف لائن';

  @override
  String get onboardingOfflineBody =>
      'نہ اکاؤنٹ، نہ انٹرنیٹ کی ضرورت۔ آپ کا ڈیٹا اسی فون پر رہتا ہے؛ جب چاہیں فائل میں بیک اپ کریں۔';

  @override
  String get setupTitle => 'دکان کی ترتیب';

  @override
  String get setupHeadline => 'اپنی دکان کے بارے میں بتائیں';

  @override
  String get setupSubtitle =>
      'یہ رسیدوں اور پیغامات پر نظر آئے گا۔ آپ اسے بعد میں بدل سکتے ہیں۔';

  @override
  String get setupGuestNote =>
      'سائن اپ کی ضرورت نہیں۔ سب کچھ آپ کے فون پر رہتا ہے۔';

  @override
  String get setupShopSection => 'دکان';

  @override
  String get setupShopName => 'دکان کا نام';

  @override
  String get setupShopNameHint => 'مثلاً رائل ٹیلرز';

  @override
  String get setupNameRequired => 'براہ کرم دکان کا نام لکھیں';

  @override
  String get setupOwnerName => 'مالک کا نام';

  @override
  String get setupContactSection => 'رابطہ';

  @override
  String get setupPhone => 'فون';

  @override
  String get setupWhatsApp => 'واٹس ایپ';

  @override
  String get setupPhoneInvalid => 'یہ نمبر درست نہیں لگتا';

  @override
  String get setupAddress => 'پتا';

  @override
  String get setupRegionSection => 'ملک اور پیمائش';

  @override
  String get setupCountrySearch => 'ملک یا کرنسی تلاش کریں';

  @override
  String get setupUnit => 'ناپ کی اکائی';

  @override
  String get setupSubmit => 'میری دکان کھولیں';

  @override
  String get setupShopSectionHint => 'آپ کی انوائس پر چھپتا ہے';

  @override
  String get setupContactSectionHint => 'تاکہ گاہک آپ سے رابطہ کر سکیں';

  @override
  String get setupRegionSectionHint => 'رقم اور ناپ کا انداز';

  @override
  String get setupCountry => 'ملک';

  @override
  String get ordersTitle => 'آرڈرز';

  @override
  String get ordersSearchHint => 'نام، فون یا آرڈر نمبر تلاش کریں';

  @override
  String get ordersFilterActive => 'جاری';

  @override
  String get ordersFilterReady => 'تیار';

  @override
  String get ordersFilterOverdue => 'تاخیر شدہ';

  @override
  String get ordersFilterDelivered => 'ڈیلیور شدہ';

  @override
  String get ordersFilterCancelled => 'منسوخ';

  @override
  String get ordersFilterAll => 'تمام';

  @override
  String get ordersNoResults => 'کوئی آرڈر نہیں ملا';

  @override
  String get ordersEmptyTitle => 'ابھی کوئی آرڈر نہیں';

  @override
  String get ordersEmptyMessage =>
      'اپنا پہلا آرڈر بُک کریں — گاہک، کپڑے، تاریخ، بس۔';

  @override
  String get orderNew => 'نیا آرڈر';

  @override
  String get orderEdit => 'آرڈر میں تبدیلی';

  @override
  String get orderBook => 'آرڈر بُک کریں';

  @override
  String get orderBooked => 'آرڈر بُک ہو گیا';

  @override
  String get orderUpdated => 'آرڈر اپ ڈیٹ ہو گیا';

  @override
  String get orderStepCustomer => 'گاہک';

  @override
  String get orderStepPieces => 'کپڑے';

  @override
  String get orderStepDates => 'تاریخیں';

  @override
  String get orderStepPayment => 'قیمت اور ادائیگی';

  @override
  String get orderPickCustomer => 'گاہک منتخب کریں';

  @override
  String get orderPickCustomerHint => 'فہرست میں تلاش کریں یا نیا شامل کریں';

  @override
  String get orderCustomerRequired => 'پہلے گاہک منتخب کریں';

  @override
  String get orderSearchCustomer => 'نام، فون یا کوڈ';

  @override
  String get orderNoCustomerFound => 'کوئی گاہک نہیں ملا';

  @override
  String get orderQuickAddCustomer => 'نیا گاہک';

  @override
  String get orderCustomerName => 'نام';

  @override
  String get orderCustomerNameRequired => 'نام درج کریں';

  @override
  String get orderCustomerPhone => 'فون';

  @override
  String get orderCustomerPhoneInvalid => 'فون نمبر چیک کریں';

  @override
  String get orderChange => 'تبدیل';

  @override
  String get orderAddFirstPiece => 'کپڑا شامل کریں (سوٹ، شرٹ، پینٹ…)';

  @override
  String get orderAddPiece => 'ایک اور کپڑا شامل کریں';

  @override
  String get orderItemsRequired => 'کم از کم ایک کپڑا شامل کریں';

  @override
  String get orderRemovePiece => 'کپڑا ہٹائیں';

  @override
  String orderPieceSizesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ناپ',
      one: '1 ناپ',
      zero: 'ابھی ناپ نہیں',
    );
    return '$_temp0';
  }

  @override
  String orderPieceStylesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ڈیزائن',
      one: '1 ڈیزائن',
    );
    return '$_temp0';
  }

  @override
  String get orderPiecePrice => 'فی کپڑا قیمت';

  @override
  String get orderQty => 'تعداد';

  @override
  String get orderQtyLess => 'ایک کم';

  @override
  String get orderQtyMore => 'ایک زیادہ';

  @override
  String get orderPieceMeasurements => 'ناپ';

  @override
  String get orderPieceTakeNew => 'نیا ناپ لیں';

  @override
  String orderPieceMeasuredOn(String date) {
    return '$date کے ناپ سے';
  }

  @override
  String get orderPieceDesign => 'ڈیزائن';

  @override
  String get orderPieceFabric => 'کپڑا';

  @override
  String get orderPieceFabricNotes => 'کپڑے کی تفصیل';

  @override
  String get orderPieceFabricHint => 'مثلاً 4.5 میٹر سفید واش اینڈ وئیر';

  @override
  String get orderPieceNotes => 'کٹر کے لیے ہدایات';

  @override
  String get orderPieceNotesHint => 'اس کپڑے کی کوئی خاص بات';

  @override
  String get orderPieceSave => 'کپڑا محفوظ کریں';

  @override
  String get orderDueDate => 'ڈیلیوری کی تاریخ';

  @override
  String orderDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days دن',
      one: '1 دن',
    );
    return '$_temp0';
  }

  @override
  String get orderDueBeforeBooking => 'ڈیلیوری بُکنگ سے پہلے نہیں ہو سکتی';

  @override
  String get orderTrialDate => 'ٹرائل / فٹنگ';

  @override
  String get orderTrialNone => 'ٹرائل نہیں';

  @override
  String get orderBookedOn => 'بُکنگ کی تاریخ';

  @override
  String get orderExpress => 'ارجنٹ';

  @override
  String get orderExpressHint => 'جلدی کا کام، قطار سے پہلے';

  @override
  String get orderSurcharge => 'ارجنٹ چارج';

  @override
  String get orderDiscount => 'رعایت';

  @override
  String get orderTax => 'ٹیکس';

  @override
  String orderTaxLine(String percent) {
    return 'ٹیکس ($percent%)';
  }

  @override
  String get orderSubtotal => 'ذیلی کل';

  @override
  String get orderAdvance => 'ایڈوانس وصول';

  @override
  String get orderAdvanceHint => 'پہلی ادائیگی کے طور پر درج ہوگا';

  @override
  String get orderAmountInvalid => 'رعایت کل رقم سے زیادہ ہے';

  @override
  String get orderNotes => 'آرڈر نوٹس';

  @override
  String get orderNotesHint => 'رسید پر نظر آئیں گے';

  @override
  String get orderPaidInFull => 'مکمل ادا';

  @override
  String get orderProduction => 'کپڑے اور پیش رفت';

  @override
  String get orderMoney => 'رقم';

  @override
  String get orderPayments => 'ادائیگیاں';

  @override
  String get orderDuplicate => 'دوبارہ آرڈر';

  @override
  String get orderCancel => 'آرڈر منسوخ کریں';

  @override
  String get orderCancelTitle => 'یہ آرڈر منسوخ کریں؟';

  @override
  String get orderCancelMessage =>
      'یہ ورکشاپ سے ہٹ جائے گا۔ ادائیگیاں محفوظ رہیں گی۔';

  @override
  String get orderCancelledMessage => 'آرڈر منسوخ ہو گیا';

  @override
  String get orderDeleteTitle => 'یہ آرڈر حذف کریں؟';

  @override
  String get orderDeleteMessage =>
      'آرڈر اور اس کی ادائیگیاں ہمیشہ کے لیے حذف ہو جائیں گی۔';

  @override
  String get orderDeleted => 'آرڈر حذف ہو گیا';

  @override
  String get orderMarkDelivered => 'ڈیلیور کر دیا';

  @override
  String get orderMarkedDelivered => 'ڈیلیور ہو گیا — شکریہ!';

  @override
  String get orderDeliverWithBalanceTitle => 'بقایا ابھی باقی ہے';

  @override
  String orderDeliverWithBalanceMessage(String balance) {
    return '$balance ابھی ادا نہیں ہوئے۔ پھر بھی ڈیلیور کریں؟';
  }

  @override
  String orderReminderTitle(String number) {
    return 'کل ڈیلیوری · $number';
  }

  @override
  String orderReminderBody(String name, String pieces) {
    return '$name — $pieces';
  }

  @override
  String get orderReminderAskTitle => 'ڈیلیوری یاد دہانیاں';

  @override
  String get orderReminderAskMessage =>
      'ہر ڈیلیوری سے ایک دن پہلے یاد دہانی پائیں تاکہ کوئی آرڈر لیٹ نہ ہو۔ نوٹیفکیشن کی اجازت دیں؟';

  @override
  String get orderMsgTitle => 'واٹس ایپ پر بھیجیں';

  @override
  String get orderMsgConfirmLabel => 'آرڈر کی تصدیق';

  @override
  String get orderMsgReadyLabel => 'تیار ہے';

  @override
  String get orderMsgPaymentLabel => 'ادائیگی کی یاد دہانی';

  @override
  String get orderMsgThanksLabel => 'شکریہ';

  @override
  String orderMsgConfirm(
    String name,
    String number,
    String shop,
    String pieces,
    String total,
    String paid,
    String balance,
    String due,
  ) {
    return 'السلام علیکم $name،\n$shop پر آپ کا آرڈر $number بُک ہو گیا ہے۔\n$pieces · کل $total\nادا $paid · بقایا $balance\nڈیلیوری: $due';
  }

  @override
  String orderMsgReady(String name, String number, String shop) {
    return 'السلام علیکم $name،\nخوشخبری! آپ کا آرڈر $number $shop پر تیار ہے۔';
  }

  @override
  String orderMsgBalanceLine(String balance) {
    return 'بقایا: $balance';
  }

  @override
  String orderMsgPayment(
    String name,
    String balance,
    String number,
    String shop,
  ) {
    return 'السلام علیکم $name،\nیاد دہانی: آرڈر $number پر $balance باقی ہیں۔\n— $shop';
  }

  @override
  String orderMsgThanks(String name, String shop, String number) {
    return '$name، $shop کا انتخاب کرنے کا شکریہ! امید ہے آرڈر $number آپ کو پسند آئے گا۔';
  }

  @override
  String get paymentReceive => 'وصول کریں';

  @override
  String get paymentReceiveTitle => 'ادائیگی وصول کریں';

  @override
  String get paymentRefund => 'واپسی';

  @override
  String get paymentRefundTitle => 'رقم واپس کریں';

  @override
  String paymentBalanceHint(String balance) {
    return 'بقایا $balance';
  }

  @override
  String get paymentAmount => 'رقم';

  @override
  String get paymentAmountRequired => 'رقم درج کریں';

  @override
  String get paymentFull => 'پورا بقایا';

  @override
  String get paymentHalf => 'آدھا';

  @override
  String get paymentMethod => 'ادائیگی کا طریقہ';

  @override
  String get paymentNote => 'نوٹ';

  @override
  String get paymentSave => 'ادائیگی محفوظ کریں';

  @override
  String get paymentRefundSave => 'واپسی محفوظ کریں';

  @override
  String get paymentSaved => 'ادائیگی محفوظ ہو گئی';

  @override
  String get paymentDeleted => 'ادائیگی حذف ہو گئی';

  @override
  String get paymentDeleteTitle => 'یہ ادائیگی حذف کریں؟';

  @override
  String paymentDeleteMessage(String amount) {
    return '$amount اس آرڈر سے ہٹا دیے جائیں گے۔';
  }

  @override
  String get invoiceTitle => 'رسید';

  @override
  String get invoiceShare => 'پی ڈی ایف شیئر کریں';

  @override
  String get invoiceShareHint => 'واٹس ایپ، ای میل یا محفوظ کریں';

  @override
  String get invoicePrintA4 => 'A4 پرنٹ';

  @override
  String get invoicePrintA5 => 'A5 پرنٹ';

  @override
  String get invoicePrintThermal => 'رسید پرنٹ (80 ملی میٹر)';

  @override
  String get invoiceFailed => 'رسید نہیں بن سکی';

  @override
  String get invoiceBillTo => 'بنام';

  @override
  String get invoiceBooked => 'بُکنگ';

  @override
  String get invoiceTrial => 'ٹرائل';

  @override
  String get invoiceDelivery => 'ڈیلیوری';

  @override
  String get invoiceItem => 'آئٹم';

  @override
  String get invoiceQty => 'تعداد';

  @override
  String get invoiceRate => 'ریٹ';

  @override
  String get invoiceAmount => 'رقم';

  @override
  String get invoicePayments => 'ادائیگیاں';

  @override
  String get invoiceTerms => 'شرائط';

  @override
  String get invoiceThanks => 'آپ کے آرڈر کا شکریہ!';

  @override
  String get invoiceToken => 'وصولی ٹوکن';

  @override
  String get ordersFilterDueToday => 'آج دینے ہیں';

  @override
  String ordersSummary(int open) {
    String _temp0 = intl.Intl.pluralLogic(
      open,
      locale: localeName,
      other: '$open کھلے آرڈر',
      one: '1 کھلا آرڈر',
      zero: 'کوئی کھلا آرڈر نہیں',
    );
    return '$_temp0';
  }

  @override
  String ordersSummaryCollect(int open, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      open,
      locale: localeName,
      other: '$open کھلے آرڈر',
      one: '1 کھلا آرڈر',
    );
    return '$_temp0 · $amount وصول کرنے ہیں';
  }

  @override
  String get ordersCalendarTooltip => 'ڈیلیوری کیلنڈر';

  @override
  String orderMsgStatus(
    String name,
    String number,
    String shop,
    String status,
    String due,
  ) {
    return 'السلام علیکم $name،\n$shop پر آپ کا آرڈر $number اب اس مرحلے میں ہے: $status۔\nڈیلیوری: $due';
  }

  @override
  String get orderQuickWhatsApp => 'واٹس ایپ پر پیغام';

  @override
  String get orderSwipeAdvance => 'اگلا مرحلہ';

  @override
  String get orderSwipeDeliver => 'حوالے کریں';

  @override
  String get orderSwipeWhatsApp => 'واٹس ایپ';

  @override
  String orderAdvancedMessage(String number) {
    return '$number اگلے مرحلے میں چلا گیا';
  }

  @override
  String orderDeliveredMessage(String number) {
    return '$number حوالے کر دیا گیا';
  }

  @override
  String get calendarTitle => 'ڈیلیوری کیلنڈر';

  @override
  String get calendarPrevMonth => 'پچھلا مہینہ';

  @override
  String get calendarNextMonth => 'اگلا مہینہ';

  @override
  String get calendarNothingDue => 'اس دن کچھ نہیں دینا';

  @override
  String calendarDayOrders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count آرڈر دینے ہیں',
      one: '1 آرڈر دینا ہے',
    );
    return '$_temp0';
  }

  @override
  String calendarBusyDay(int pieces) {
    return 'مصروف دن · $pieces پیس دینے ہیں';
  }

  @override
  String get calendarLegendLate => 'لیٹ';

  @override
  String get calendarLegendBusy => 'مصروف دن';

  @override
  String orderEditorDayLoad(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'اس دن پہلے سے $count آرڈر دینے ہیں',
      one: 'اس دن پہلے سے 1 آرڈر دینا ہے',
      zero: 'اس دن کوئی اور آرڈر نہیں',
    );
    return '$_temp0';
  }

  @override
  String orderWaitingDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days دن سے منتظر',
      one: '1 دن سے منتظر',
      zero: 'آج تیار ہوا',
    );
    return '$_temp0';
  }

  @override
  String orderRackLabel(String rack) {
    return 'ریک $rack';
  }

  @override
  String ordersWaitingBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count آرڈر لینے کے منتظر ہیں',
      one: '1 آرڈر لینے کا منتظر ہے',
    );
    return '$_temp0';
  }

  @override
  String ordersWaitingBannerHint(int days) {
    return '$days دن سے زیادہ سے تیار ہیں۔ نہ لیے گئے کپڑوں میں آپ کے پیسے پھنسے ہیں۔';
  }

  @override
  String get ordersWaitingBannerAction => 'یاد دہانی بھیجیں';

  @override
  String get ordersWaitingSheetTitle => 'لینے کے منتظر آرڈر';

  @override
  String get ordersWaitingSheetHint =>
      'ہر بٹن واٹس ایپ پر نرم سی یاد دہانی کھولتا ہے۔ بھیجنا آپ کے ہاتھ میں ہے۔';

  @override
  String get orderRemind => 'یاد دلائیں';

  @override
  String get orderReminded => 'بھیج دیا';

  @override
  String orderMsgPickup(String name, String number, String shop, int days) {
    return 'السلام علیکم $name،\nیاد دہانی: آپ کا آرڈر $number $shop پر $days دن سے تیار ہے۔ براہ کرم اپنی سہولت سے لے جائیں۔';
  }

  @override
  String get orderSetRack => 'ریک لکھیں';

  @override
  String get orderRackTitle => 'ریک / خانہ';

  @override
  String get orderRackHint => 'مثلاً B-12';

  @override
  String get orderRackHelp =>
      'تیار کپڑے کہاں رکھے ہیں، تاکہ لینے کے وقت کوئی بھی ڈھونڈ لے۔';

  @override
  String get orderRackRecent => 'حال ہی میں استعمال شدہ';

  @override
  String get orderRackClear => 'ریک ہٹائیں';

  @override
  String get orderRackSaved => 'ریک محفوظ ہو گیا';

  @override
  String orderKarigar(String name) {
    return 'کاریگر: $name';
  }

  @override
  String orderExpressAuto(int percent) {
    return 'ایکسپریس +$percent%';
  }

  @override
  String get orderExpressAutoHint =>
      'ایکسپریس چارج خود بخود لگ گیا۔ چاہیں تو بدل دیں۔';

  @override
  String get orderStepCustomerHint => 'یہ آرڈر کس کا ہے؟';

  @override
  String get orderStepPiecesHint => 'ہر پیس کا اپنا ناپ اور ڈیزائن';

  @override
  String get orderStepDatesHint => 'ڈیلیوری، ٹرائل اور جلدی کا کام';

  @override
  String get orderStepPaymentHint => 'رعایت، ایڈوانس اور بل کے لیے نوٹ';

  @override
  String get orderBillSummary => 'بل کا خلاصہ';

  @override
  String get orderDueQuick => 'تیار ہو گا';

  @override
  String get orderPiecePriceSection => 'قیمت اور تعداد';

  @override
  String get workersTitle => 'کاریگر';

  @override
  String get workersSectionTitle => 'ٹیم';

  @override
  String get workersMoreTitle => 'کاریگر اور اُجرت';

  @override
  String get workersMoreHint => 'فی پیس ریٹ، ایڈوانس اور پرچی';

  @override
  String get workersAdd => 'کاریگر شامل کریں';

  @override
  String get workersTotalPayable => 'کُل ادائیگی باقی';

  @override
  String workersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count کاریگر',
      one: '1 کاریگر',
      zero: 'کوئی کاریگر نہیں',
    );
    return '$_temp0';
  }

  @override
  String workersAdvanceOut(String amount) {
    return '$amount ایڈوانس میں دیے ہوئے';
  }

  @override
  String get workersEmptyTitle => 'کاریگروں کو فی پیس اُجرت دیں';

  @override
  String get workersEmptyMessage =>
      'اپنے کاریگر اور ہر کپڑے کا ریٹ شامل کریں۔ ورکشاپ بورڈ پر پیس دیں — ہر سلا ہوا پیس خود اُجرت میں جُڑ جائے گا اور ایڈوانس خود کٹ جائے گا۔';

  @override
  String workerToPay(String amount) {
    return '$amount دینے ہیں';
  }

  @override
  String workerAdvanceBalance(String amount) {
    return 'ایڈوانس $amount';
  }

  @override
  String get workerSettled => 'حساب برابر';

  @override
  String workerInHandCount(int count) {
    return '$count ہاتھ میں';
  }

  @override
  String workerDoneCount(int count) {
    return '$count مکمل';
  }

  @override
  String get workerInactive => 'غیر فعال';

  @override
  String get workerNew => 'نیا کاریگر';

  @override
  String get workerEdit => 'کاریگر میں ترمیم';

  @override
  String get workerName => 'نام';

  @override
  String get workerNameRequired => 'کاریگر کا نام لکھیں';

  @override
  String get workerPhone => 'فون';

  @override
  String get workerSkill => 'مہارت';

  @override
  String get workerSkillHint => 'مثلاً شلوار قمیض، واسکٹ';

  @override
  String get workerActive => 'فعال';

  @override
  String get workerActiveHint =>
      'غیر فعال کاریگر کام دیتے وقت نظر نہیں آئیں گے';

  @override
  String get workerNotes => 'نوٹس';

  @override
  String get workerDetailsTitle => 'تفصیل';

  @override
  String get workerRatesTitle => 'فی پیس ریٹ';

  @override
  String get workerRatesHint =>
      'پیس دیتے وقت خود لگ جائے گا۔ جو کپڑا نہیں سیتے اسے خالی چھوڑ دیں۔';

  @override
  String get workerRateInvalid => 'ریٹ منفی نہیں ہو سکتا';

  @override
  String get workerSaved => 'کاریگر محفوظ ہو گیا';

  @override
  String get workerDeleted => 'کاریگر ہٹا دیا گیا';

  @override
  String get workerDeleteTitle => 'یہ کاریگر ہٹا دیں؟';

  @override
  String get workerDeleteMessage =>
      'جو پیس ابھی نہیں سِلے وہ کسی کے نام نہیں رہیں گے۔';

  @override
  String get workerBalanceOwed => 'آپ نے دینے ہیں';

  @override
  String get workerBalanceAdvance => 'ایڈوانس دیا ہوا';

  @override
  String get workerBalanceSettled => 'حساب برابر';

  @override
  String get workerPeriodThisWeek => 'یہ ہفتہ';

  @override
  String get workerPeriodLastWeek => 'پچھلا ہفتہ';

  @override
  String get workerPeriodThisMonth => 'یہ مہینہ';

  @override
  String get workerPeriodAll => 'شروع سے';

  @override
  String get workerSummaryPieces => 'سِلے ہوئے پیس';

  @override
  String get workerSummaryEarned => 'اُجرت';

  @override
  String get workerSummaryAdvances => 'ایڈوانس';

  @override
  String get workerSummaryPayouts => 'ادا کیا';

  @override
  String get workerSummaryBonus => 'انعام';

  @override
  String get workerSummaryDeductions => 'کٹوتی';

  @override
  String get workerSummaryNet => 'اس مدت کا خالص';

  @override
  String get workerInHandTitle => 'ہاتھ میں';

  @override
  String get workerInHandEmpty =>
      'ہاتھ میں کوئی پیس نہیں۔ ورکشاپ بورڈ سے پیس دیں۔';

  @override
  String get workerDoneTitle => 'سِلے ہوئے';

  @override
  String get workerDoneEmpty => 'اس مدت میں کچھ نہیں سِلا';

  @override
  String get workerPaymentsTitle => 'لین دین';

  @override
  String get workerPaymentsEmpty => 'اس مدت میں کوئی ایڈوانس یا ادائیگی نہیں';

  @override
  String workerDue(String date) {
    return 'ڈیلیوری $date';
  }

  @override
  String get workerPay => 'ادائیگی / ایڈوانس';

  @override
  String get workerShareSlip => 'پرچی بھیجیں';

  @override
  String get workerSlipWhatsApp => 'واٹس ایپ پر بھیجیں';

  @override
  String get workerSlipWhatsAppHint => 'کاریگر کے لیے حساب کا پیغام';

  @override
  String get workerSlipPdf => 'پی ڈی ایف پرچی';

  @override
  String get workerSlipPdfHint => 'اُجرت کی پرچی پرنٹ یا شیئر کریں';

  @override
  String get workerEntryAdvance => 'ایڈوانس';

  @override
  String get workerEntryPayout => 'ادائیگی';

  @override
  String get workerEntryBonus => 'انعام';

  @override
  String get workerEntryDeduction => 'کٹوتی';

  @override
  String get workerEntryAmount => 'رقم';

  @override
  String get workerEntryDate => 'تاریخ';

  @override
  String get workerEntryNote => 'نوٹ (اختیاری)';

  @override
  String get workerEntryAmountRequired => 'رقم لکھیں';

  @override
  String workerEntryBalanceHint(String amount) {
    return 'موجودہ بقایا: $amount';
  }

  @override
  String workerEntrySaved(String kind, String amount) {
    return '$kind $amount محفوظ';
  }

  @override
  String get workerEntryDeleted => 'اندراج حذف ہو گیا';

  @override
  String get workerEntryDeleteTitle => 'یہ اندراج حذف کریں؟';

  @override
  String get workerEntryDeleteMessage => 'کاریگر کا حساب دوبارہ بن جائے گا۔';

  @override
  String get workerSlipTitle => 'اُجرت کی پرچی';

  @override
  String workerSlipHeading(String name) {
    return '$name — کام کا حساب';
  }

  @override
  String get workerSlipPeriod => 'مدت';

  @override
  String get workerSlipGarment => 'کپڑا';

  @override
  String get workerSlipQty => 'تعداد';

  @override
  String get workerSlipRate => 'ریٹ';

  @override
  String get workerSlipAmount => 'رقم';

  @override
  String get workerSlipBalance => 'موجودہ بقایا';

  @override
  String get workerSlipFooter => 'آپ کی محنت کا شکریہ۔';

  @override
  String get workerSlipFailed => 'پرچی نہیں بن سکی';

  @override
  String workerPieces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count پیس',
      one: '1 پیس',
    );
    return '$_temp0';
  }

  @override
  String get workerPerPiece => 'فی پیس';

  @override
  String get workerEntryFullBalance => 'پورا بقایا';

  @override
  String get workshopTitle => 'ورکشاپ';

  @override
  String get workshopInWorkshop => 'ورکشاپ میں';

  @override
  String get workshopDueToday => 'آج ڈیلیوری';

  @override
  String get workshopOverdue => 'تاخیر شدہ';

  @override
  String get workshopColumnEmpty => 'یہاں کچھ نہیں — کپڑا یہاں چھوڑیں';

  @override
  String get workshopEmptyTitle => 'ورکشاپ خالی ہے';

  @override
  String get workshopEmptyMessage =>
      'نئے آرڈرز کے کپڑے یہاں مرحلہ وار نظر آئیں گے۔';

  @override
  String get workshopNewOrder => 'آرڈر بُک کریں';

  @override
  String workshopMoved(String piece, String stage) {
    return '$piece ← $stage';
  }

  @override
  String workshopMoveNext(String stage) {
    return '$stage پر لے جانے کے لیے ٹیپ کریں';
  }

  @override
  String get workshopMoveTo => 'منتقل کریں…';

  @override
  String get workshopOpenOrder => 'آرڈر کھولیں';

  @override
  String workshopSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count پیسز پر کام جاری ہے',
      one: '1 پیس پر کام جاری ہے',
      zero: 'کوئی کام جاری نہیں',
    );
    return '$_temp0';
  }

  @override
  String get workshopKarigars => 'کاریگر';

  @override
  String get workshopAssign => 'کاریگر کو دیں';

  @override
  String get workshopAssignTitle => 'یہ کون سیئے گا؟';

  @override
  String get workshopUnassign => 'کاریگر ہٹائیں';

  @override
  String get workshopAssignRate => 'فی پیس ریٹ';

  @override
  String workshopAssignTotal(int qty, String rate, String total) {
    return '$qty × $rate = $total';
  }

  @override
  String get workshopAssignConfirm => 'دے دیں';

  @override
  String workshopAssigned(String piece, String name) {
    return '$piece ← $name';
  }

  @override
  String workshopUnassigned(String piece) {
    return '$piece سے کاریگر ہٹا دیا';
  }

  @override
  String get workshopAssignEmpty =>
      'ابھی کوئی کاریگر نہیں۔ فی پیس اُجرت کے لیے شامل کریں۔';

  @override
  String get workshopFilterAll => 'سب';

  @override
  String get workshopFilterUnassigned => 'بغیر کاریگر';

  @override
  String get workshopPerPiece => 'فی پیس';
}

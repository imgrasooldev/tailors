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
}

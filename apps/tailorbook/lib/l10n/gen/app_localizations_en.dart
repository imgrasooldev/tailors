// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'TailorBook';

  @override
  String get navSettings => 'Settings';

  @override
  String get actionSave => 'Save';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionRetry => 'Try again';

  @override
  String get actionRefresh => 'Refresh';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorOffline => 'You are offline. Check your connection.';

  @override
  String get errorTimeout =>
      'The server is taking too long. Try again shortly.';

  @override
  String get errorServer => 'The server had a problem. Try again shortly.';

  @override
  String get errorSession => 'Your session has expired. Please sign in again.';

  @override
  String get errorNotFound => 'This item no longer exists.';

  @override
  String get errorConflict =>
      'This was changed on another device. Refresh and try again.';

  @override
  String get errorStorage => 'Could not save on this device. Is storage full?';

  @override
  String get errorValidation => 'Please check the highlighted fields.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get languageSystem => 'System';

  @override
  String get settingsData => 'Data';

  @override
  String get dataModeOffline => 'Offline — data stays on this device';

  @override
  String get dataModeOnline => 'Online — data lives on the server';

  @override
  String get dataModeHybrid => 'Hybrid — works offline, syncs when online';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncNever => 'Not synced yet';

  @override
  String get syncInProgress => 'Syncing…';

  @override
  String syncLastAt(DateTime time) {
    final intl.DateFormat timeDateFormat = intl.DateFormat(
      'yMMMd Hm',
      localeName,
    );
    final String timeString = timeDateFormat.format(time);

    return 'Last synced $timeString';
  }

  @override
  String syncPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes waiting',
      one: '1 change waiting',
      zero: 'All changes synced',
    );
    return '$_temp0';
  }

  @override
  String get offlineBannerOnline =>
      'You\'re offline. Some actions need a connection.';

  @override
  String get offlineBannerHybrid =>
      'You\'re offline. Changes are saved and will sync later.';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsBackup => 'Backup';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginEmail => 'Email';

  @override
  String get loginEmailInvalid => 'Enter a valid email address';

  @override
  String get loginPassword => 'Password';

  @override
  String get loginPasswordRequired => 'Enter your password';

  @override
  String get loginSubmit => 'Sign in';

  @override
  String get loginWrongCredentials => 'Email or password is incorrect.';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutTitle => 'Sign out?';

  @override
  String get signOutMessage => 'You will need to sign in again to use the app.';

  @override
  String get onboarding1Title => 'Fast and simple';

  @override
  String get onboarding1Body => 'Everything you need, one tap away.';

  @override
  String get onboarding2Title => 'Works without internet';

  @override
  String get onboarding2Body =>
      'Keep working offline. Your data is saved on the device.';

  @override
  String get onboarding3Title => 'Yours and private';

  @override
  String get onboarding3Body => 'Your data stays safe and under your control.';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingStart => 'Get started';

  @override
  String get backupExport => 'Back up to a file';

  @override
  String get backupExportHint =>
      'Save all your data and keep the file somewhere safe.';

  @override
  String get backupRestore => 'Restore from a file';

  @override
  String get backupRestoreHint =>
      'Replace the data on this device with a backup.';

  @override
  String get backupRestoreTitle => 'Replace all data?';

  @override
  String get backupRestoreMessage =>
      'Everything on this device will be replaced by the backup. This cannot be undone.';

  @override
  String backupRestored(int rows) {
    return 'Restored $rows records';
  }

  @override
  String get updateRequiredTitle => 'Update required';

  @override
  String get updateRequiredMessage =>
      'This version is no longer supported. Please update to continue.';

  @override
  String get updateNow => 'Update';

  @override
  String get updateAvailable => 'A new version is available';

  @override
  String get updateLater => 'Later';

  @override
  String get settingsSecurity => 'Security';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get appLockSwitch => 'Lock with fingerprint or face';

  @override
  String get appLockHint =>
      'Ask to unlock when the app opens or returns after 30 seconds.';

  @override
  String get appLockUnavailable =>
      'This device has no fingerprint, face or PIN lock.';

  @override
  String get appLockTitle => 'App locked';

  @override
  String get appLockUnlock => 'Unlock';

  @override
  String get appLockReason => 'Unlock to continue';

  @override
  String get notificationsAllow => 'Allow notifications';

  @override
  String get notificationsAllowed => 'Notifications are on';

  @override
  String get notificationsDenied =>
      'Notifications are off. You can turn them on in system settings.';

  @override
  String get notificationsTest => 'Send a test reminder';

  @override
  String get notificationsTestHint =>
      'Arrives in 5 seconds, even if you close the app.';

  @override
  String get notificationsTestScheduled =>
      'Reminder set for 5 seconds from now';

  @override
  String get notificationsTestTitle => 'It works!';

  @override
  String get notificationsTestBody => 'Tap to open Settings.';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountTitle => 'Delete your account?';

  @override
  String get deleteAccountMessage =>
      'Your account and its data will be removed from the server and this device. This cannot be undone.';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsAbout => 'About';

  @override
  String get privacyAnalytics => 'Share usage statistics';

  @override
  String get privacyAnalyticsHint =>
      'Anonymous screens and actions, to improve the app.';

  @override
  String get privacyCrashReports => 'Send crash reports';

  @override
  String get privacyCrashReportsHint =>
      'Technical details when something breaks. No personal data.';

  @override
  String get aboutPrivacyPolicy => 'Privacy policy';

  @override
  String get aboutTerms => 'Terms of use';

  @override
  String get aboutLicenses => 'Open-source licences';

  @override
  String get aboutVersion => 'Version';

  @override
  String get reviewSection => 'Feedback';

  @override
  String get reviewRateApp => 'Rate this app';

  @override
  String get reviewRateAppHint => 'A review helps others find the app';

  @override
  String get notificationsWhy =>
      'We use notifications only for reminders you set yourself. You can turn them off any time.';

  @override
  String get permissionContinue => 'Continue';

  @override
  String get permissionNotNow => 'Not now';

  @override
  String get permissionBlocked =>
      'This permission is turned off. You can allow it in the system settings for this app.';

  @override
  String get permissionOpenSettings => 'Open settings';

  @override
  String get debugMenu => 'Developer menu';

  @override
  String get debugMenuHint =>
      'Server, network log, sync and test tools. Not in production builds.';

  @override
  String get debugBuild => 'Build';

  @override
  String get debugEnvironment => 'Environment';

  @override
  String get debugDataMode => 'Data mode';

  @override
  String get debugServer => 'Server';

  @override
  String get debugBaseUrl => 'API base URL';

  @override
  String get debugBaseUrlHint => 'Empty = the env file\'s value';

  @override
  String get debugMockServer => 'Mock server';

  @override
  String get debugMockServerHint =>
      'Answer every request from memory, no backend needed';

  @override
  String get debugSave => 'Save';

  @override
  String get debugReset => 'Reset';

  @override
  String get debugRestartToApply => 'Saved. Restart the app to apply.';

  @override
  String get debugSlowNetwork => 'Slow network (2 s)';

  @override
  String get debugFlakyNetwork => 'Flaky network (30% fail)';

  @override
  String get debugClearMockData => 'Clear mock server data';

  @override
  String get debugCleared => 'Cleared';

  @override
  String get debugNetworkLog => 'Network log';

  @override
  String debugRequestCount(int count) {
    return '$count requests';
  }

  @override
  String get debugNoRequests => 'No requests yet';

  @override
  String get debugClear => 'Clear';

  @override
  String get debugSync => 'Sync';

  @override
  String get debugPending => 'Waiting to sync';

  @override
  String get debugLastSynced => 'Last synced';

  @override
  String get debugNever => 'Never';

  @override
  String get debugSyncNow => 'Sync now';

  @override
  String get debugFlags => 'Remote config';

  @override
  String get debugNoFlags => 'No flags';

  @override
  String get debugRefresh => 'Refresh';

  @override
  String get debugTools => 'Tools';

  @override
  String get debugTestNotification => 'Show a test notification';

  @override
  String get debugTestCrash => 'Send a test crash report';

  @override
  String get debugTestCrashSent =>
      'Test crash report sent (if crash reports are on)';

  @override
  String get businessSectionTitle => 'Business';

  @override
  String get businessProfileTitle => 'Shop profile';

  @override
  String get businessProfileHint => 'Name, contact, currency, invoices';

  @override
  String get businessProfileSaved => 'Shop profile saved';

  @override
  String get businessCountrySearch => 'Search country or currency';

  @override
  String get businessCurrencySymbol => 'Currency symbol';

  @override
  String get businessOrdersSection => 'Orders';

  @override
  String get businessOrderPrefix => 'Order number prefix';

  @override
  String businessNextOrder(String number) {
    return 'Next order: $number';
  }

  @override
  String get businessPrefixRequired => 'Enter a prefix, e.g. TB-';

  @override
  String get businessDeliveryDays => 'Usual delivery time';

  @override
  String businessDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
      zero: 'Same day',
    );
    return '$_temp0';
  }

  @override
  String get businessTax => 'Tax';

  @override
  String get businessTaxHint => 'Added to new orders. Leave empty for none.';

  @override
  String get businessReminderTime => 'Daily reminder';

  @override
  String get businessReminderHint => 'When to remind you about due orders';

  @override
  String get businessInvoiceSection => 'Invoices';

  @override
  String get businessInvoiceTerms => 'Terms printed on invoices';

  @override
  String get businessInvoiceTermsHint => 'e.g. Please collect within 30 days.';

  @override
  String get garmentLibraryTitle => 'Garments and prices';

  @override
  String get garmentLibraryHint =>
      'Set prices, hide items, add your own designs';

  @override
  String garmentLibrarySummary(int total, int hidden) {
    return '$total garments · $hidden hidden';
  }

  @override
  String get garmentNew => 'New garment';

  @override
  String garmentFieldCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count measurements',
      one: '1 measurement',
    );
    return '$_temp0';
  }

  @override
  String get garmentNoPrice => 'No price';

  @override
  String get garmentSaved => 'Garment saved';

  @override
  String get garmentDeleted => 'Garment deleted';

  @override
  String get garmentDeleteTitle => 'Delete this garment?';

  @override
  String get garmentDeleteMessage => 'Existing orders keep their details.';

  @override
  String get garmentDetails => 'Details';

  @override
  String get garmentName => 'Garment name';

  @override
  String get garmentNameRequired => 'Please enter a name';

  @override
  String get garmentCategory => 'Category';

  @override
  String get garmentBuiltInHint =>
      'Built-in garment. You can set its price and add measurements.';

  @override
  String get garmentPricing => 'Price';

  @override
  String get garmentPrice => 'Stitching price per piece';

  @override
  String get garmentPriceHint => 'Filled in automatically on new orders';

  @override
  String get garmentShowWhenOrdering => 'Show when booking orders';

  @override
  String garmentFieldsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count measurements',
      one: '1 measurement',
    );
    return '$_temp0';
  }

  @override
  String get garmentFieldsRequired => 'Add at least one measurement';

  @override
  String get garmentAddField => 'Add measurement';

  @override
  String get garmentCreateField => 'Create a new measurement';

  @override
  String get garmentNewFieldName => 'Measurement name';

  @override
  String get garmentFieldRegion => 'Body area';

  @override
  String get garmentStylesTitle => 'Design options';

  @override
  String get expensesTitle => 'Expenses';

  @override
  String get expensesHint => 'Rent, salaries, materials';

  @override
  String get expensesMonthTotal => 'Spent this month';

  @override
  String get expensesEmpty => 'No expenses recorded';

  @override
  String get expensesEmptyHint =>
      'Track rent, salaries and materials to see your real profit.';

  @override
  String get expenseNew => 'Add expense';

  @override
  String get expenseEdit => 'Edit expense';

  @override
  String get expenseAmount => 'Amount';

  @override
  String get expenseAmountRequired => 'Enter an amount';

  @override
  String get expenseCategory => 'Category';

  @override
  String get expenseDate => 'Date';

  @override
  String get expenseSaved => 'Expense saved';

  @override
  String get expenseDeleteTitle => 'Delete this expense?';

  @override
  String get expensePreviousMonth => 'Previous month';

  @override
  String get expenseNextMonth => 'Next month';

  @override
  String get reportsTitle => 'Reports';

  @override
  String get reportsHint => 'Income, expenses, profit, best sellers';

  @override
  String get reportsThisMonth => 'This month';

  @override
  String get reportsLastMonth => 'Last month';

  @override
  String get reportsLast3Months => '3 months';

  @override
  String get reportsThisYear => 'This year';

  @override
  String get reportsRevenue => 'Collected';

  @override
  String get reportsExpenses => 'Expenses';

  @override
  String get reportsProfit => 'Profit';

  @override
  String get reportsBookedValue => 'Orders value';

  @override
  String get reportsOrdersBooked => 'Orders booked';

  @override
  String get reportsOrdersDelivered => 'Delivered';

  @override
  String get reportsOutstanding => 'Still to collect';

  @override
  String get reportsPieces => 'Pieces';

  @override
  String get reportsTopGarments => 'Most ordered';

  @override
  String get reportsByMethod => 'Payments by method';

  @override
  String get reportsExpensesByCategory => 'Expenses by category';

  @override
  String get reportsNoOrders => 'No orders in this period';

  @override
  String get reportsNoPayments => 'No payments in this period';

  @override
  String get reportsExport => 'Share as PDF';

  @override
  String get reportsExportFailed => 'Couldn\'t create the PDF';

  @override
  String get reportsPdfFooter => 'Made with TailorBook — works offline';

  @override
  String get businessExpressPercent => 'Express surcharge';

  @override
  String get businessExpressPercentHint =>
      'Added automatically to express orders, as % of the stitching price. 0 = off.';

  @override
  String get importTitle => 'Import from Excel / CSV';

  @override
  String get importHint => 'Bring your old customer register in';

  @override
  String get importIntroTitle => 'Bring your register with you';

  @override
  String get importIntroBody =>
      'Names, phone numbers and measurements come straight in from a spreadsheet. The file stays on your phone.';

  @override
  String get importStep1 =>
      'In Excel or Google Sheets, save the sheet as CSV (UTF-8).';

  @override
  String get importStep2 => 'Pick the file here.';

  @override
  String get importStep3 => 'Check what each column is, then import.';

  @override
  String get importPick => 'Choose CSV file';

  @override
  String get importTemplate => 'Share a sample file';

  @override
  String get importUnreadable =>
      'This file could not be read. Save it as CSV and try again.';

  @override
  String get importEmpty =>
      'The file needs a header row and at least one customer.';

  @override
  String importRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows',
      one: '1 row',
    );
    return '$_temp0';
  }

  @override
  String get importChangeFile => 'Change file';

  @override
  String get importGarment => 'Measurements are for';

  @override
  String get importGarmentNone => 'No measurements';

  @override
  String get importGarmentHint =>
      'Columns named like a measurement (Chest, Waist…) are saved for this garment.';

  @override
  String get importColumns => 'Columns';

  @override
  String importColumnSample(String sample) {
    return 'e.g. $sample';
  }

  @override
  String get importIgnore => 'Skip this column';

  @override
  String get importNeedsName => 'Choose which column has the customer names.';

  @override
  String get importPreview => 'Preview';

  @override
  String importMeasurementsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count measurements',
      one: '1 measurement',
    );
    return '$_temp0';
  }

  @override
  String importAction(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count customers',
      one: 'Import 1 customer',
    );
    return '$_temp0';
  }

  @override
  String importProgress(int done, int total) {
    return 'Importing $done of $total…';
  }

  @override
  String get importDoneTitle => 'Import finished';

  @override
  String get importDoneImported => 'New customers';

  @override
  String get importDoneDuplicates => 'Already in your book (same phone)';

  @override
  String get importDoneEmpty => 'Skipped, no name';

  @override
  String get importDoneFailed => 'Could not be saved';

  @override
  String get importDoneMeasurements => 'Measurement records';

  @override
  String get importViewCustomers => 'View customers';

  @override
  String get importAnother => 'Import another file';

  @override
  String get importColName => 'Name';

  @override
  String get importColPhone => 'Phone';

  @override
  String get importColWhatsApp => 'WhatsApp';

  @override
  String get importColAddress => 'Address';

  @override
  String get importColNotes => 'Notes';

  @override
  String get businessShopSectionHint => 'Printed on invoices and messages';

  @override
  String get businessContactSectionHint =>
      'Customers see these on every invoice';

  @override
  String get businessRegionSectionHint => 'Money and measurement format';

  @override
  String get businessOrdersSectionHint => 'Numbers, delivery time and charges';

  @override
  String get businessInvoiceSectionHint =>
      'Shown at the bottom of every invoice';

  @override
  String get businessCountry => 'Country';

  @override
  String get businessUnit => 'Measure in';

  @override
  String get garmentDetailsHint => 'How it appears when booking an order';

  @override
  String get garmentPricingHint => 'Your standard rate for this garment';

  @override
  String get garmentFieldsHint => 'What you measure for this garment';

  @override
  String get garmentStylesHint => 'Design choices offered on each piece';

  @override
  String get garmentNameHint => 'e.g. Sherwani';

  @override
  String get navHome => 'Home';

  @override
  String get navCustomers => 'Customers';

  @override
  String get navOrders => 'Orders';

  @override
  String get navWorkshop => 'Workshop';

  @override
  String get navMore => 'More';

  @override
  String get actionAdd => 'Add';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionDone => 'Done';

  @override
  String get actionNext => 'Next';

  @override
  String get actionBack => 'Back';

  @override
  String get actionShare => 'Share';

  @override
  String get actionPrint => 'Print';

  @override
  String get actionCall => 'Call';

  @override
  String get actionWhatsApp => 'WhatsApp';

  @override
  String get actionSearch => 'Search';

  @override
  String get actionClear => 'Clear';

  @override
  String get actionSeeAll => 'See all';

  @override
  String get actionCopy => 'Copy';

  @override
  String get actionClose => 'Close';

  @override
  String get actionConfirm => 'Confirm';

  @override
  String get actionUndo => 'Undo';

  @override
  String get commonNotes => 'Notes';

  @override
  String get commonOptional => 'Optional';

  @override
  String get commonToday => 'Today';

  @override
  String get commonTomorrow => 'Tomorrow';

  @override
  String get commonYesterday => 'Yesterday';

  @override
  String get commonTotal => 'Total';

  @override
  String get commonPaid => 'Paid';

  @override
  String get commonBalance => 'Balance';

  @override
  String get commonDue => 'Due';

  @override
  String get commonNone => 'None';

  @override
  String commonPieces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pieces',
      one: '1 piece',
    );
    return '$_temp0';
  }

  @override
  String commonDaysLate(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days late',
      one: '1 day late',
    );
    return '$_temp0';
  }

  @override
  String commonInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'In $days days',
      one: 'Tomorrow',
      zero: 'Today',
    );
    return '$_temp0';
  }

  @override
  String get whatsAppMissing => 'This customer has no phone number yet.';

  @override
  String get openFailed => 'Could not open the app on this phone.';

  @override
  String get unitInch => 'Inches';

  @override
  String get unitCm => 'Centimetres';

  @override
  String get genderUnspecified => 'Not set';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get genderOther => 'Other';

  @override
  String get fitSlim => 'Slim fit';

  @override
  String get fitRegular => 'Regular fit';

  @override
  String get fitLoose => 'Loose fit';

  @override
  String get statusBooked => 'Booked';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get statusTrial => 'Trial';

  @override
  String get statusReady => 'Ready';

  @override
  String get statusDelivered => 'Delivered';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get stageReceived => 'Received';

  @override
  String get stageCutting => 'Cutting';

  @override
  String get stageStitching => 'Stitching';

  @override
  String get stageFinishing => 'Finishing';

  @override
  String get stageTrial => 'Trial fitting';

  @override
  String get stageReady => 'Ready';

  @override
  String get stageDelivered => 'Delivered';

  @override
  String get methodCash => 'Cash';

  @override
  String get methodBankTransfer => 'Bank transfer';

  @override
  String get methodCard => 'Card';

  @override
  String get methodMobileWallet => 'Mobile wallet';

  @override
  String get methodOther => 'Other';

  @override
  String get paymentKindAdvance => 'Advance';

  @override
  String get paymentKindPayment => 'Payment';

  @override
  String get paymentKindRefund => 'Refund';

  @override
  String get fabricCustomer => 'Customer\'s fabric';

  @override
  String get fabricShop => 'Shop\'s fabric';

  @override
  String get expenseRent => 'Rent';

  @override
  String get expenseElectricity => 'Electricity';

  @override
  String get expenseSalaries => 'Salaries & wages';

  @override
  String get expenseFabric => 'Fabric purchase';

  @override
  String get expenseMaterials => 'Buttons, thread & lace';

  @override
  String get expenseTransport => 'Transport';

  @override
  String get expenseMachinery => 'Machinery';

  @override
  String get expenseMaintenance => 'Maintenance';

  @override
  String get expensePackaging => 'Packaging';

  @override
  String get expenseMarketing => 'Marketing';

  @override
  String get expenseOther => 'Other';

  @override
  String get categoryPakistani => 'Pakistani';

  @override
  String get categoryIndian => 'Indian';

  @override
  String get categoryArabic => 'Arabic';

  @override
  String get categoryFormal => 'Formal & office';

  @override
  String get categoryWesternMen => 'Western men';

  @override
  String get categoryWesternWomen => 'Western women';

  @override
  String get categoryAfrican => 'African';

  @override
  String get categoryBridal => 'Bridal';

  @override
  String get categoryKids => 'Kids';

  @override
  String get categoryUniform => 'Uniforms';

  @override
  String get categorySportswear => 'Sportswear';

  @override
  String get categoryAlteration => 'Alterations';

  @override
  String get categoryCustom => 'My garments';

  @override
  String get audienceMen => 'Men';

  @override
  String get audienceWomen => 'Women';

  @override
  String get audienceKids => 'Kids';

  @override
  String get audienceUnisex => 'Everyone';

  @override
  String get regionNeck => 'Neck';

  @override
  String get regionTorso => 'Chest & shoulders';

  @override
  String get regionArm => 'Arms';

  @override
  String get regionWaist => 'Waist & hip';

  @override
  String get regionLeg => 'Legs';

  @override
  String get regionLength => 'Lengths';

  @override
  String get regionOther => 'Other';

  @override
  String get garmentPickerTitle => 'Choose a garment';

  @override
  String get garmentPickerSearch => 'Search: kameez, suit, abaya…';

  @override
  String get garmentPickerAll => 'All';

  @override
  String get garmentPickerEmpty => 'No garment matches';

  @override
  String get customersTitle => 'Customers';

  @override
  String customersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count customers',
      one: '1 customer',
      zero: 'No customers yet',
    );
    return '$_temp0';
  }

  @override
  String get customersSearchHint => 'Search name, phone or C-code';

  @override
  String get customersFilterAll => 'All';

  @override
  String get customersFilterVip => 'VIP';

  @override
  String get customersFilterBalance => 'Has balance';

  @override
  String get customersNoResults => 'No customer matches';

  @override
  String get customersEmptyTitle => 'Your customer diary is empty';

  @override
  String get customersEmptyMessage =>
      'Add your first customer to save their measurements and orders. Everything stays on this phone.';

  @override
  String customerOpenOrders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open orders',
      one: '1 open order',
    );
    return '$_temp0';
  }

  @override
  String get customerNew => 'New customer';

  @override
  String get customerEdit => 'Edit customer';

  @override
  String get customerNewFamily => 'New family member';

  @override
  String get customerEditFamily => 'Edit family member';

  @override
  String get customerSaved => 'Customer saved';

  @override
  String get customerDeleted => 'Customer deleted';

  @override
  String get customerDeleteTitle => 'Delete this customer?';

  @override
  String get customerDeleteMessage =>
      'Their orders and payments stay in your records.';

  @override
  String get customerNameRequired => 'Please enter the customer\'s name';

  @override
  String get customerPhoneInvalid => 'Enter a valid phone number';

  @override
  String get customerEmailInvalid => 'Enter a valid email address';

  @override
  String customerFamilyOf(String name) {
    return 'Family of $name';
  }

  @override
  String get customerSectionContact => 'Contact';

  @override
  String get customerSectionPersonal => 'Personal';

  @override
  String get customerName => 'Full name';

  @override
  String get customerRelation => 'Relation';

  @override
  String get customerRelationHint => 'Son, wife, brother…';

  @override
  String get customerPhone => 'Phone number';

  @override
  String get customerWhatsApp => 'WhatsApp number';

  @override
  String get customerWhatsAppSame => 'WhatsApp on the same number';

  @override
  String get customerEmail => 'Email';

  @override
  String get customerAddress => 'Address';

  @override
  String get customerBirthday => 'Birthday';

  @override
  String get customerBirthdayNotSet =>
      'Not set — add it to send birthday wishes';

  @override
  String get customerVip => 'VIP customer';

  @override
  String get customerVipHint => 'Shown with a star and first in your mind';

  @override
  String get customerNotesHint =>
      'Preferences, body posture, favourite styles…';

  @override
  String get customerDuplicateTitle => 'Number already saved';

  @override
  String customerDuplicateMessage(String name, String code) {
    return '$name ($code) has this number.';
  }

  @override
  String get customerDuplicateOpen => 'Open';

  @override
  String get customerNewOrder => 'New order';

  @override
  String customerWhatsAppGreeting(String name, String shop) {
    return 'Assalam-o-Alaikum $name, this is $shop.';
  }

  @override
  String get customerMeasure => 'Measure';

  @override
  String get customerTotalOrdered => 'Total orders';

  @override
  String get customerMeasurements => 'Measurements';

  @override
  String get customerNoMeasurements => 'No measurements yet.';

  @override
  String get customerTakeMeasurements => 'Take now';

  @override
  String customerVersions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versions',
      one: '1 version',
    );
    return '$_temp0';
  }

  @override
  String get customerUpdateMeasurements => 'Update measurements';

  @override
  String get customerOrders => 'Orders';

  @override
  String get customerNoOrders => 'No orders yet.';

  @override
  String get customerFamily => 'Family';

  @override
  String get customerAddFamily => 'Add member';

  @override
  String get customerNoFamily =>
      'Add family members to keep everyone\'s sizes in one place.';

  @override
  String get customerAbout => 'Details';

  @override
  String get customerBalanceDue => 'Balance due';

  @override
  String get customerSendReminder => 'Send balance reminder on WhatsApp';

  @override
  String customerPaymentReminderMessage(
    String name,
    String amount,
    String shop,
  ) {
    return 'Assalam-o-Alaikum $name, a gentle reminder from $shop: your remaining balance is $amount. Thank you!';
  }

  @override
  String get customerLedger => 'Account (khata)';

  @override
  String get customerLedgerLess => 'Show less';

  @override
  String customerLedgerOrder(String number) {
    return 'Order $number';
  }

  @override
  String customerLedgerBalance(String amount) {
    return 'Bal $amount';
  }

  @override
  String get customerSectionContactHint =>
      'For calls, WhatsApp updates and reminders';

  @override
  String get customerSectionPersonalHint =>
      'Helps you greet them and remember what they like';

  @override
  String get customerNotesSectionHint => 'Only you can see these';

  @override
  String get customerPhoneHint => '0300 1234567';

  @override
  String get customerNameHint => 'e.g. Muhammad Usman';

  @override
  String get dashboardNewOrder => 'New order';

  @override
  String get dashboardAtAGlance => 'At a glance';

  @override
  String get dashboardDueSoon => 'Due soon';

  @override
  String get dashboardNothingDue => 'Nothing due in the next few days.';

  @override
  String get dashboardOverdueTitle => 'Late orders';

  @override
  String get dashboardPipelineTitle => 'Workshop pipeline';

  @override
  String get dashboardWeekTitle => 'Bookings this week';

  @override
  String dashboardWeekSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orders booked this week',
      one: '1 order booked this week',
    );
    return '$_temp0';
  }

  @override
  String get dashboardGoodMorning => 'Good morning';

  @override
  String get dashboardGoodAfternoon => 'Good afternoon';

  @override
  String get dashboardGoodEvening => 'Good evening';

  @override
  String get dashboardOfflineBadge => 'Works offline';

  @override
  String get dashboardNewCustomer => 'Customer';

  @override
  String get dashboardMeasure => 'Measure';

  @override
  String get dashboardActiveOrders => 'Active orders';

  @override
  String get dashboardDueToday => 'Due today';

  @override
  String get dashboardOverdue => 'Late';

  @override
  String get dashboardReady => 'Ready to collect';

  @override
  String get dashboardMonthRevenue => 'Collected this month';

  @override
  String get dashboardOutstanding => 'Still to collect';

  @override
  String get dashboardStepCustomer => 'Add a customer';

  @override
  String get dashboardStepMeasure => 'Take measurements';

  @override
  String get dashboardStepOrder => 'Book the order';

  @override
  String get dashboardFirstRunTitle => 'Your shop is ready';

  @override
  String get dashboardFirstRunBody =>
      'Three steps to your first order. Everything is saved on this phone.';

  @override
  String get dashboardFirstRunAction => 'Add first customer';

  @override
  String get dashboardCalendar => 'Calendar';

  @override
  String get dashboardBackupTitle => 'Keep your diary safe';

  @override
  String get dashboardBackupNever =>
      'Everything lives only on this phone. Save a backup file in case the phone is lost or changed.';

  @override
  String dashboardBackupDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Last backup was $days days ago. Save a fresh copy.',
      one: 'Last backup was 1 day ago. Save a fresh copy.',
    );
    return '$_temp0';
  }

  @override
  String get dashboardBackupAction => 'Back up now';

  @override
  String dashboardOldestWaiting(int days) {
    return 'oldest ${days}d';
  }

  @override
  String get guideTitle => 'Learn';

  @override
  String get guideSectionTitle => 'Learn';

  @override
  String get guideMoreTitle => 'Learn & trends';

  @override
  String get guideMoreHint => 'Stitching lessons and what\'s in this season';

  @override
  String guideUpdated(String date) {
    return 'Updated $date';
  }

  @override
  String get guideOffline =>
      'Works offline · new trends arrive with app updates';

  @override
  String get guideSearchHint => 'Search lessons and trends';

  @override
  String get guideTabLessons => 'Lessons';

  @override
  String get guideTabTrends => 'Trends';

  @override
  String get guideTabSaved => 'Saved';

  @override
  String guideProgress(int done, int total) {
    return '$done of $total lessons done';
  }

  @override
  String get guideProgressHint =>
      'Learn a technique, practise it, then mark it done';

  @override
  String get guideAllCategories => 'All';

  @override
  String get guideLevelBeginner => 'Beginner';

  @override
  String get guideLevelIntermediate => 'Intermediate';

  @override
  String get guideLevelAdvanced => 'Advanced';

  @override
  String guideMinutes(int count) {
    return '$count min';
  }

  @override
  String guideStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps',
      one: '1 step',
    );
    return '$_temp0';
  }

  @override
  String get guideTools => 'What you need';

  @override
  String get guideStepsTitle => 'Step by step';

  @override
  String guideStepLabel(int number) {
    return 'Step $number';
  }

  @override
  String get guideMistakes => 'Common mistakes';

  @override
  String get guideProTips => 'Pro tips';

  @override
  String get guideMarkDone => 'Mark as done';

  @override
  String get guideDone => 'Done';

  @override
  String get guideDoneUndo => 'Done — tap to undo';

  @override
  String get guideNextLesson => 'Next lesson';

  @override
  String get guideSave => 'Save';

  @override
  String get guideUnsave => 'Remove from saved';

  @override
  String get guideAudienceAll => 'Everyone';

  @override
  String get guideAudienceMen => 'Men';

  @override
  String get guideAudienceWomen => 'Women';

  @override
  String get guideAudienceKids => 'Kids';

  @override
  String get guideHeat1 => 'Rising';

  @override
  String get guideHeat2 => 'Popular';

  @override
  String get guideHeat3 => 'Very hot';

  @override
  String get guideTrendLook => 'The look';

  @override
  String get guideTrendMeasurements => 'Measurements to take';

  @override
  String get guideTrendStitching => 'How to stitch it';

  @override
  String get guideTrendFabrics => 'Fabrics';

  @override
  String get guideTrendColors => 'Colours';

  @override
  String get guideTrendBusiness => 'Business tip';

  @override
  String get guideRelatedLessons => 'Related lessons';

  @override
  String get guideRelatedHint => 'The base technique behind this look';

  @override
  String get guideShare => 'Share';

  @override
  String guideShareFooter(String shop) {
    return 'From $shop';
  }

  @override
  String get guideEmpty => 'Nothing matches';

  @override
  String get guideEmptyHint => 'Try another word or clear the filter';

  @override
  String get guideSavedEmpty => 'Nothing saved yet';

  @override
  String get guideSavedEmptyHint =>
      'Tap the bookmark on a lesson or trend to keep it here';

  @override
  String get guideNotFound => 'This guide item is not available';

  @override
  String get guideUnavailable => 'The guide could not be loaded';

  @override
  String get guideTipOfDay => 'Tip of the day';

  @override
  String get guideSeasonTrends => 'Season trends';

  @override
  String get guideOpen => 'Open guide';

  @override
  String get guideFor => 'For';

  @override
  String guideTrendsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trends',
      one: '1 trend',
    );
    return '$_temp0';
  }

  @override
  String guideLessonsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lessons',
      one: '1 lesson',
    );
    return '$_temp0';
  }

  @override
  String get guideTabDesigns => 'Designs';

  @override
  String get guideDesignsHint => 'Classic styles and how to stitch them';

  @override
  String get guideClassic1 => 'Classic';

  @override
  String get guideClassic2 => 'Popular';

  @override
  String get guideClassic3 => 'All-time favourite';

  @override
  String get guideClassicLabel => 'Classic design';

  @override
  String guideDesignsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count designs',
      one: '1 design',
    );
    return '$_temp0';
  }

  @override
  String guideArtCounter(int index, int total) {
    return '$index / $total';
  }

  @override
  String get guideShowCustomer => 'Show to customer';

  @override
  String get guideDictionaryTitle => 'Visual dictionary';

  @override
  String get guideDictionaryHint =>
      'Necklines, collars, sleeves… show customers to choose';

  @override
  String guideDictionaryMatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matches',
      one: '1 match',
    );
    return '$_temp0';
  }

  @override
  String guideItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count styles',
      one: '1 style',
    );
    return '$_temp0';
  }

  @override
  String get guideChartsTitle => 'Measuring charts';

  @override
  String get guideChartsHint => 'Where to place the tape, point by point';

  @override
  String guidePointsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count points',
      one: '1 point',
    );
    return '$_temp0';
  }

  @override
  String get guideChartPoints => 'Measuring points';

  @override
  String get measureTitle => 'Measurements';

  @override
  String get measureSaved => 'Measurements saved';

  @override
  String get measureSave => 'Save measurements';

  @override
  String get measureHistory => 'History';

  @override
  String get measureMore => 'More options';

  @override
  String get measureChangeGarment => 'Change garment';

  @override
  String get measureClearAll => 'Clear all values';

  @override
  String get measureChooseGarmentTitle => 'What are we measuring?';

  @override
  String get measureChooseGarmentMessage =>
      'Pick a garment to see exactly the measurements it needs.';

  @override
  String get measureChooseGarment => 'Choose garment';

  @override
  String get measureChange => 'Change';

  @override
  String measureProgress(int filled, int total) {
    return '$filled of $total filled';
  }

  @override
  String measureLastTaken(String date) {
    return 'Last taken $date';
  }

  @override
  String measureChangedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count values changed',
      one: '1 value changed',
    );
    return '$_temp0';
  }

  @override
  String get measureCopyPrevious => 'Copy last';

  @override
  String measureLast(String value) {
    return 'Last $value';
  }

  @override
  String measureTooLarge(String max) {
    return 'Too large (max $max)';
  }

  @override
  String get measureNeedOne => 'Enter at least one measurement.';

  @override
  String get measureNotesHint =>
      'Posture, left/right difference, fitting notes…';

  @override
  String get measureFit => 'Fit';

  @override
  String get measureStepDown => 'Minus one';

  @override
  String get measureStepUp => 'Plus one';

  @override
  String measureSetFraction(String fraction) {
    return 'Set fraction $fraction';
  }

  @override
  String get measureNewVersion => 'New measurements';

  @override
  String get measureHistoryEmpty => 'No measurements saved for this garment.';

  @override
  String get measureCompareHint => 'Tap two versions to compare them.';

  @override
  String measureVersions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versions',
      one: '1 version',
    );
    return '$_temp0';
  }

  @override
  String get measureCompare => 'Compare';

  @override
  String get measureNoChanges => 'No changes';

  @override
  String get measureCurrent => 'Current';

  @override
  String measureFieldCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count measurements',
      one: '1 measurement',
    );
    return '$_temp0';
  }

  @override
  String get measureSelectToCompare => 'Select to compare';

  @override
  String get measureStartFromThis => 'Start new from this';

  @override
  String get measureDeleteTitle => 'Delete this version?';

  @override
  String get measureDeleteMessage =>
      'Orders already booked keep their own copy of these sizes.';

  @override
  String get measureShareTitle => 'Share measurements';

  @override
  String get measureShareWhatsApp => 'Send on WhatsApp';

  @override
  String get measureShareWhatsAppHint =>
      'Opens a chat with the customer, ready to send';

  @override
  String get measureShareCopy => 'Copy as text';

  @override
  String get measureSharePdf => 'Share as PDF';

  @override
  String get measureCopied => 'Copied';

  @override
  String get measurePrintOn => 'Print on';

  @override
  String get measurePaperA4 => 'A4';

  @override
  String get measurePaperA5 => 'A5';

  @override
  String get measurePaperThermal => 'Thermal 80 mm';

  @override
  String measureShareHeading(String garment) {
    return '$garment measurements';
  }

  @override
  String get measureSheetTitle => 'Measurements';

  @override
  String get measureSheetCustomer => 'Customer';

  @override
  String get measureSheetPhone => 'Phone';

  @override
  String get measureSheetGarment => 'Garment';

  @override
  String get measureField => 'Measurement';

  @override
  String get measureValue => 'Value';

  @override
  String get measurePrevious => 'Previous';

  @override
  String get measureFitHint => 'How the customer likes it to sit';

  @override
  String measureRegionCount(int filled, int total) {
    return '$filled of $total';
  }

  @override
  String get onboardingDiaryTitle => 'Your tailor diary, digital';

  @override
  String get onboardingDiaryBody =>
      'Customers, measurements, orders and payments in one place — find any customer\'s size in seconds.';

  @override
  String get onboardingGarmentsTitle => 'Every garment, every style';

  @override
  String get onboardingGarmentsBody =>
      'Shalwar kameez, kurta, sherwani, suits, shirts, trousers, abaya, lehenga, school and office uniforms — or add your own.';

  @override
  String get onboardingOfflineTitle => 'Private and offline';

  @override
  String get onboardingOfflineBody =>
      'No account, no internet needed. Your data stays on this phone; back it up to a file whenever you like.';

  @override
  String get setupTitle => 'Shop setup';

  @override
  String get setupHeadline => 'Tell us about your shop';

  @override
  String get setupSubtitle =>
      'This appears on invoices and messages. You can change it later.';

  @override
  String get setupGuestNote =>
      'No sign-up needed. Everything stays on your phone.';

  @override
  String get setupShopSection => 'Shop';

  @override
  String get setupShopName => 'Shop name';

  @override
  String get setupShopNameHint => 'e.g. Royal Tailors';

  @override
  String get setupNameRequired => 'Please enter the shop name';

  @override
  String get setupOwnerName => 'Owner name';

  @override
  String get setupContactSection => 'Contact';

  @override
  String get setupPhone => 'Phone';

  @override
  String get setupWhatsApp => 'WhatsApp';

  @override
  String get setupPhoneInvalid => 'This number doesn\'t look right';

  @override
  String get setupAddress => 'Address';

  @override
  String get setupRegionSection => 'Country and units';

  @override
  String get setupCountrySearch => 'Search country or currency';

  @override
  String get setupUnit => 'Measure in';

  @override
  String get setupSubmit => 'Open my shop';

  @override
  String get setupShopSectionHint => 'Printed on your invoices';

  @override
  String get setupContactSectionHint => 'So customers can reach you';

  @override
  String get setupRegionSectionHint => 'Money and measurement format';

  @override
  String get setupCountry => 'Country';

  @override
  String get ordersTitle => 'Orders';

  @override
  String get ordersSearchHint => 'Search name, phone or order no.';

  @override
  String get ordersFilterActive => 'Active';

  @override
  String get ordersFilterReady => 'Ready';

  @override
  String get ordersFilterOverdue => 'Overdue';

  @override
  String get ordersFilterDelivered => 'Delivered';

  @override
  String get ordersFilterCancelled => 'Cancelled';

  @override
  String get ordersFilterAll => 'All';

  @override
  String get ordersNoResults => 'No orders match';

  @override
  String get ordersEmptyTitle => 'No orders yet';

  @override
  String get ordersEmptyMessage =>
      'Book your first order — customer, pieces, due date, done.';

  @override
  String get orderNew => 'New order';

  @override
  String get orderEdit => 'Edit order';

  @override
  String get orderBook => 'Book order';

  @override
  String get orderBooked => 'Order booked';

  @override
  String get orderUpdated => 'Order updated';

  @override
  String get orderStepCustomer => 'Customer';

  @override
  String get orderStepPieces => 'Pieces';

  @override
  String get orderStepDates => 'Dates';

  @override
  String get orderStepPayment => 'Price & payment';

  @override
  String get orderPickCustomer => 'Choose customer';

  @override
  String get orderPickCustomerHint => 'Search your book or add a new one';

  @override
  String get orderCustomerRequired => 'Choose a customer first';

  @override
  String get orderSearchCustomer => 'Name, phone or code';

  @override
  String get orderNoCustomerFound => 'No customer found';

  @override
  String get orderQuickAddCustomer => 'New customer';

  @override
  String get orderCustomerName => 'Name';

  @override
  String get orderCustomerNameRequired => 'Enter a name';

  @override
  String get orderCustomerPhone => 'Phone';

  @override
  String get orderCustomerPhoneInvalid => 'Check the phone number';

  @override
  String get orderChange => 'Change';

  @override
  String get orderAddFirstPiece => 'Add a piece (suit, shirt, pant…)';

  @override
  String get orderAddPiece => 'Add another piece';

  @override
  String get orderItemsRequired => 'Add at least one piece';

  @override
  String get orderRemovePiece => 'Remove piece';

  @override
  String orderPieceSizesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sizes',
      one: '1 size',
      zero: 'No sizes yet',
    );
    return '$_temp0';
  }

  @override
  String orderPieceStylesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count design choices',
      one: '1 design choice',
    );
    return '$_temp0';
  }

  @override
  String get orderPiecePrice => 'Price per piece';

  @override
  String get orderQty => 'Quantity';

  @override
  String get orderQtyLess => 'One less';

  @override
  String get orderQtyMore => 'One more';

  @override
  String get orderPieceMeasurements => 'Measurements';

  @override
  String get orderPieceTakeNew => 'Take new';

  @override
  String orderPieceMeasuredOn(String date) {
    return 'From measurements of $date';
  }

  @override
  String get orderPieceDesign => 'Design';

  @override
  String get orderPieceFabric => 'Fabric';

  @override
  String get orderPieceFabricNotes => 'Fabric details';

  @override
  String get orderPieceFabricHint => 'e.g. 4.5 m white wash-n-wear';

  @override
  String get orderPieceNotes => 'Notes for the cutter';

  @override
  String get orderPieceNotesHint => 'Anything special about this piece';

  @override
  String get orderPieceSave => 'Save piece';

  @override
  String get orderDueDate => 'Delivery date';

  @override
  String orderDueInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get orderDueBeforeBooking => 'Delivery can\'t be before booking';

  @override
  String get orderTrialDate => 'Trial / fitting';

  @override
  String get orderTrialNone => 'No trial';

  @override
  String get orderBookedOn => 'Booked on';

  @override
  String get orderExpress => 'Express';

  @override
  String get orderExpressHint => 'Rush job, ahead of the queue';

  @override
  String get orderSurcharge => 'Express charge';

  @override
  String get orderDiscount => 'Discount';

  @override
  String get orderTax => 'Tax';

  @override
  String orderTaxLine(String percent) {
    return 'Tax ($percent%)';
  }

  @override
  String get orderSubtotal => 'Subtotal';

  @override
  String get orderAdvance => 'Advance received';

  @override
  String get orderAdvanceHint => 'Recorded as the first payment';

  @override
  String get orderAmountInvalid => 'Discount is more than the total';

  @override
  String get orderNotes => 'Order notes';

  @override
  String get orderNotesHint => 'Visible on the invoice';

  @override
  String get orderPaidInFull => 'Paid in full';

  @override
  String get orderProduction => 'Pieces & progress';

  @override
  String get orderMoney => 'Money';

  @override
  String get orderPayments => 'Payments';

  @override
  String get orderDuplicate => 'Repeat order';

  @override
  String get orderCancel => 'Cancel order';

  @override
  String get orderCancelTitle => 'Cancel this order?';

  @override
  String get orderCancelMessage =>
      'It leaves the workshop. Payments stay recorded.';

  @override
  String get orderCancelledMessage => 'Order cancelled';

  @override
  String get orderDeleteTitle => 'Delete this order?';

  @override
  String get orderDeleteMessage =>
      'The order and its payments are removed for good.';

  @override
  String get orderDeleted => 'Order deleted';

  @override
  String get orderMarkDelivered => 'Mark delivered';

  @override
  String get orderMarkedDelivered => 'Delivered — thank you!';

  @override
  String get orderDeliverWithBalanceTitle => 'Balance still due';

  @override
  String orderDeliverWithBalanceMessage(String balance) {
    return '$balance is unpaid. Deliver anyway?';
  }

  @override
  String orderReminderTitle(String number) {
    return 'Delivery tomorrow · $number';
  }

  @override
  String orderReminderBody(String name, String pieces) {
    return '$name — $pieces';
  }

  @override
  String get orderReminderAskTitle => 'Delivery reminders';

  @override
  String get orderReminderAskMessage =>
      'Get a reminder the day before each delivery, so no order is late. Allow notifications?';

  @override
  String get orderMsgTitle => 'Send on WhatsApp';

  @override
  String get orderMsgConfirmLabel => 'Order confirmation';

  @override
  String get orderMsgReadyLabel => 'Ready for pickup';

  @override
  String get orderMsgPaymentLabel => 'Payment reminder';

  @override
  String get orderMsgThanksLabel => 'Thank you';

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
    return 'Assalam o Alaikum $name,\nYour order $number at $shop is booked.\n$pieces · Total $total\nPaid $paid · Balance $balance\nDelivery: $due';
  }

  @override
  String orderMsgReady(String name, String number, String shop) {
    return 'Assalam o Alaikum $name,\nGood news! Your order $number is ready at $shop.';
  }

  @override
  String orderMsgBalanceLine(String balance) {
    return 'Balance due: $balance';
  }

  @override
  String orderMsgPayment(
    String name,
    String balance,
    String number,
    String shop,
  ) {
    return 'Assalam o Alaikum $name,\nA gentle reminder: $balance is due on order $number.\n— $shop';
  }

  @override
  String orderMsgThanks(String name, String shop, String number) {
    return 'Thank you $name for choosing $shop! We hope you love order $number.';
  }

  @override
  String get paymentReceive => 'Receive';

  @override
  String get paymentReceiveTitle => 'Receive payment';

  @override
  String get paymentRefund => 'Refund';

  @override
  String get paymentRefundTitle => 'Give a refund';

  @override
  String paymentBalanceHint(String balance) {
    return 'Balance due $balance';
  }

  @override
  String get paymentAmount => 'Amount';

  @override
  String get paymentAmountRequired => 'Enter an amount';

  @override
  String get paymentFull => 'Full balance';

  @override
  String get paymentHalf => 'Half';

  @override
  String get paymentMethod => 'Paid by';

  @override
  String get paymentNote => 'Note';

  @override
  String get paymentSave => 'Save payment';

  @override
  String get paymentRefundSave => 'Save refund';

  @override
  String get paymentSaved => 'Payment saved';

  @override
  String get paymentDeleted => 'Payment removed';

  @override
  String get paymentDeleteTitle => 'Remove this payment?';

  @override
  String paymentDeleteMessage(String amount) {
    return '$amount will be taken off this order.';
  }

  @override
  String get invoiceTitle => 'Invoice';

  @override
  String get invoiceShare => 'Share PDF';

  @override
  String get invoiceShareHint => 'WhatsApp, email or save';

  @override
  String get invoicePrintA4 => 'Print A4';

  @override
  String get invoicePrintA5 => 'Print A5';

  @override
  String get invoicePrintThermal => 'Print receipt (80 mm)';

  @override
  String get invoiceFailed => 'Couldn\'t create the invoice';

  @override
  String get invoiceBillTo => 'Bill to';

  @override
  String get invoiceBooked => 'Booked';

  @override
  String get invoiceTrial => 'Trial';

  @override
  String get invoiceDelivery => 'Delivery';

  @override
  String get invoiceItem => 'Item';

  @override
  String get invoiceQty => 'Qty';

  @override
  String get invoiceRate => 'Rate';

  @override
  String get invoiceAmount => 'Amount';

  @override
  String get invoicePayments => 'Payments';

  @override
  String get invoiceTerms => 'Terms';

  @override
  String get invoiceThanks => 'Thank you for your order!';

  @override
  String get invoiceToken => 'Pickup token';

  @override
  String get ordersFilterDueToday => 'Due today';

  @override
  String ordersSummary(int open) {
    String _temp0 = intl.Intl.pluralLogic(
      open,
      locale: localeName,
      other: '$open open',
      one: '1 open',
      zero: 'No open orders',
    );
    return '$_temp0';
  }

  @override
  String ordersSummaryCollect(int open, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      open,
      locale: localeName,
      other: '$open open',
      one: '1 open',
    );
    return '$_temp0 · $amount to collect';
  }

  @override
  String get ordersCalendarTooltip => 'Delivery calendar';

  @override
  String orderMsgStatus(
    String name,
    String number,
    String shop,
    String status,
    String due,
  ) {
    return 'Assalam o Alaikum $name,\nYour order $number at $shop is now: $status.\nDelivery: $due';
  }

  @override
  String get orderQuickWhatsApp => 'Message on WhatsApp';

  @override
  String get orderSwipeAdvance => 'Next stage';

  @override
  String get orderSwipeDeliver => 'Hand over';

  @override
  String get orderSwipeWhatsApp => 'WhatsApp';

  @override
  String orderAdvancedMessage(String number) {
    return '$number moved to the next stage';
  }

  @override
  String orderDeliveredMessage(String number) {
    return '$number handed over';
  }

  @override
  String get calendarTitle => 'Delivery calendar';

  @override
  String get calendarPrevMonth => 'Previous month';

  @override
  String get calendarNextMonth => 'Next month';

  @override
  String get calendarNothingDue => 'Nothing due this day';

  @override
  String calendarDayOrders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orders due',
      one: '1 order due',
    );
    return '$_temp0';
  }

  @override
  String calendarBusyDay(int pieces) {
    return 'Busy day · $pieces pieces due';
  }

  @override
  String get calendarLegendLate => 'Late';

  @override
  String get calendarLegendBusy => 'Busy day';

  @override
  String orderEditorDayLoad(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orders already due that day',
      one: '1 order already due that day',
      zero: 'No other orders due that day',
    );
    return '$_temp0';
  }

  @override
  String orderWaitingDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Waiting $days days',
      one: 'Waiting 1 day',
      zero: 'Ready today',
    );
    return '$_temp0';
  }

  @override
  String orderRackLabel(String rack) {
    return 'Rack $rack';
  }

  @override
  String ordersWaitingBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orders waiting to be collected',
      one: '1 order waiting to be collected',
    );
    return '$_temp0';
  }

  @override
  String ordersWaitingBannerHint(int days) {
    return 'Ready for $days+ days. Uncollected clothes keep your money stuck.';
  }

  @override
  String get ordersWaitingBannerAction => 'Send reminders';

  @override
  String get ordersWaitingSheetTitle => 'Waiting to be collected';

  @override
  String get ordersWaitingSheetHint =>
      'Each button opens WhatsApp with a polite pickup reminder. You tap send.';

  @override
  String get orderRemind => 'Remind';

  @override
  String get orderReminded => 'Sent';

  @override
  String orderMsgPickup(String name, String number, String shop, int days) {
    return 'Assalam o Alaikum $name,\nA gentle reminder: your order $number has been ready at $shop for $days days. Please collect it at your convenience.';
  }

  @override
  String get orderSetRack => 'Set rack';

  @override
  String get orderRackTitle => 'Rack / shelf';

  @override
  String get orderRackHint => 'e.g. B-12';

  @override
  String get orderRackHelp =>
      'Where the finished clothes are kept, so anyone can find them at pickup.';

  @override
  String get orderRackRecent => 'Recently used';

  @override
  String get orderRackClear => 'Clear rack';

  @override
  String get orderRackSaved => 'Rack saved';

  @override
  String orderKarigar(String name) {
    return 'Karigar: $name';
  }

  @override
  String orderExpressAuto(int percent) {
    return 'Express +$percent%';
  }

  @override
  String get orderExpressAutoHint =>
      'Express charge added automatically. Edit it if needed.';

  @override
  String get orderStepCustomerHint => 'Who is this order for?';

  @override
  String get orderStepPiecesHint => 'Each piece keeps its own sizes and style';

  @override
  String get orderStepDatesHint => 'Promised delivery, fitting and rush';

  @override
  String get orderStepPaymentHint =>
      'Discount, advance and a note for the bill';

  @override
  String get orderBillSummary => 'Bill summary';

  @override
  String get orderDueQuick => 'Ready in';

  @override
  String get orderPiecePriceSection => 'Price & quantity';

  @override
  String get workersTitle => 'Karigars';

  @override
  String get workersSectionTitle => 'Team';

  @override
  String get workersMoreTitle => 'Karigars & wages';

  @override
  String get workersMoreHint => 'Piece rates, advances and pay slips';

  @override
  String get workersAdd => 'Add karigar';

  @override
  String get workersTotalPayable => 'Total to pay';

  @override
  String workersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count karigars',
      one: '1 karigar',
      zero: 'No karigars',
    );
    return '$_temp0';
  }

  @override
  String workersAdvanceOut(String amount) {
    return '$amount out as advance';
  }

  @override
  String get workersEmptyTitle => 'Pay karigars by the piece';

  @override
  String get workersEmptyMessage =>
      'Add your karigars with a rate for each garment. Assign pieces on the workshop board — every stitched piece adds to their wages and advances are subtracted for you.';

  @override
  String workerToPay(String amount) {
    return '$amount to pay';
  }

  @override
  String workerAdvanceBalance(String amount) {
    return 'Advance $amount';
  }

  @override
  String get workerSettled => 'Settled';

  @override
  String workerInHandCount(int count) {
    return '$count in hand';
  }

  @override
  String workerDoneCount(int count) {
    return '$count done';
  }

  @override
  String get workerInactive => 'Inactive';

  @override
  String get workerNew => 'New karigar';

  @override
  String get workerEdit => 'Edit karigar';

  @override
  String get workerName => 'Name';

  @override
  String get workerNameRequired => 'Enter the karigar\'s name';

  @override
  String get workerPhone => 'Phone';

  @override
  String get workerSkill => 'Skill';

  @override
  String get workerSkillHint => 'e.g. Shalwar kameez, waistcoat';

  @override
  String get workerActive => 'Active';

  @override
  String get workerActiveHint =>
      'Inactive karigars are not offered when assigning work';

  @override
  String get workerNotes => 'Notes';

  @override
  String get workerDetailsTitle => 'Details';

  @override
  String get workerRatesTitle => 'Rates per piece';

  @override
  String get workerRatesHint =>
      'Filled in when you assign a piece. Leave blank for garments they don\'t make.';

  @override
  String get workerRateInvalid => 'Rates can\'t be negative';

  @override
  String get workerSaved => 'Karigar saved';

  @override
  String get workerDeleted => 'Karigar removed';

  @override
  String get workerDeleteTitle => 'Remove this karigar?';

  @override
  String get workerDeleteMessage =>
      'Pieces they haven\'t stitched yet become unassigned.';

  @override
  String get workerBalanceOwed => 'You owe';

  @override
  String get workerBalanceAdvance => 'Paid in advance';

  @override
  String get workerBalanceSettled => 'All settled';

  @override
  String get workerPeriodThisWeek => 'This week';

  @override
  String get workerPeriodLastWeek => 'Last week';

  @override
  String get workerPeriodThisMonth => 'This month';

  @override
  String get workerPeriodAll => 'All time';

  @override
  String get workerSummaryPieces => 'Pieces stitched';

  @override
  String get workerSummaryEarned => 'Earned';

  @override
  String get workerSummaryAdvances => 'Advances';

  @override
  String get workerSummaryPayouts => 'Paid';

  @override
  String get workerSummaryBonus => 'Bonus';

  @override
  String get workerSummaryDeductions => 'Deductions';

  @override
  String get workerSummaryNet => 'Net for period';

  @override
  String get workerInHandTitle => 'In hand';

  @override
  String get workerInHandEmpty =>
      'No pieces in hand. Assign pieces from the workshop board.';

  @override
  String get workerDoneTitle => 'Stitched';

  @override
  String get workerDoneEmpty => 'Nothing stitched in this period';

  @override
  String get workerPaymentsTitle => 'Payments';

  @override
  String get workerPaymentsEmpty => 'No advances or payments in this period';

  @override
  String workerDue(String date) {
    return 'Due $date';
  }

  @override
  String get workerPay => 'Pay / Advance';

  @override
  String get workerShareSlip => 'Share slip';

  @override
  String get workerSlipWhatsApp => 'Send on WhatsApp';

  @override
  String get workerSlipWhatsAppHint => 'Text summary for the karigar';

  @override
  String get workerSlipPdf => 'Share PDF slip';

  @override
  String get workerSlipPdfHint => 'Print or share a wage slip';

  @override
  String get workerEntryAdvance => 'Advance';

  @override
  String get workerEntryPayout => 'Payment';

  @override
  String get workerEntryBonus => 'Bonus';

  @override
  String get workerEntryDeduction => 'Deduction';

  @override
  String get workerEntryAmount => 'Amount';

  @override
  String get workerEntryDate => 'Date';

  @override
  String get workerEntryNote => 'Note (optional)';

  @override
  String get workerEntryAmountRequired => 'Enter an amount';

  @override
  String workerEntryBalanceHint(String amount) {
    return 'Balance now: $amount';
  }

  @override
  String workerEntrySaved(String kind, String amount) {
    return '$kind of $amount saved';
  }

  @override
  String get workerEntryDeleted => 'Entry deleted';

  @override
  String get workerEntryDeleteTitle => 'Delete this entry?';

  @override
  String get workerEntryDeleteMessage =>
      'The karigar\'s balance will be recalculated.';

  @override
  String get workerSlipTitle => 'Wage slip';

  @override
  String workerSlipHeading(String name) {
    return '$name — work summary';
  }

  @override
  String get workerSlipPeriod => 'Period';

  @override
  String get workerSlipGarment => 'Garment';

  @override
  String get workerSlipQty => 'Qty';

  @override
  String get workerSlipRate => 'Rate';

  @override
  String get workerSlipAmount => 'Amount';

  @override
  String get workerSlipBalance => 'Balance now';

  @override
  String get workerSlipFooter => 'Thank you for your hard work.';

  @override
  String get workerSlipFailed => 'Couldn\'t create the slip';

  @override
  String workerPieces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pieces',
      one: '1 piece',
    );
    return '$_temp0';
  }

  @override
  String get workerPerPiece => '/ pc';

  @override
  String get workerEntryFullBalance => 'Full balance';

  @override
  String get workshopTitle => 'Workshop';

  @override
  String get workshopInWorkshop => 'In workshop';

  @override
  String get workshopDueToday => 'Due today';

  @override
  String get workshopOverdue => 'Overdue';

  @override
  String get workshopColumnEmpty => 'Nothing here — drop a piece to move it';

  @override
  String get workshopEmptyTitle => 'Workshop is clear';

  @override
  String get workshopEmptyMessage =>
      'Pieces from new orders appear here, stage by stage.';

  @override
  String get workshopNewOrder => 'Book an order';

  @override
  String workshopMoved(String piece, String stage) {
    return '$piece → $stage';
  }

  @override
  String workshopMoveNext(String stage) {
    return 'Tap to move to $stage';
  }

  @override
  String get workshopMoveTo => 'Move to…';

  @override
  String get workshopOpenOrder => 'Open order';

  @override
  String workshopSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pieces in progress',
      one: '1 piece in progress',
      zero: 'Nothing in progress',
    );
    return '$_temp0';
  }

  @override
  String get workshopKarigars => 'Karigars';

  @override
  String get workshopAssign => 'Assign karigar';

  @override
  String get workshopAssignTitle => 'Who will stitch this?';

  @override
  String get workshopUnassign => 'Unassign';

  @override
  String get workshopAssignRate => 'Rate per piece';

  @override
  String workshopAssignTotal(int qty, String rate, String total) {
    return '$qty × $rate = $total';
  }

  @override
  String get workshopAssignConfirm => 'Assign';

  @override
  String workshopAssigned(String piece, String name) {
    return '$piece → $name';
  }

  @override
  String workshopUnassigned(String piece) {
    return 'Karigar removed from $piece';
  }

  @override
  String get workshopAssignEmpty =>
      'No karigars yet. Add one to track piece-rate wages.';

  @override
  String get workshopFilterAll => 'All';

  @override
  String get workshopFilterUnassigned => 'Unassigned';

  @override
  String get workshopPerPiece => '/ pc';
}

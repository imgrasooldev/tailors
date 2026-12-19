import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
    Locale('en'),
    Locale('ur'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'TailorBook'**
  String get appTitle;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionRetry;

  /// No description provided for @actionRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get actionRefresh;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorOffline.
  ///
  /// In en, this message translates to:
  /// **'You are offline. Check your connection.'**
  String get errorOffline;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server is taking too long. Try again shortly.'**
  String get errorTimeout;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'The server had a problem. Try again shortly.'**
  String get errorServer;

  /// No description provided for @errorSession.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get errorSession;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'This item no longer exists.'**
  String get errorNotFound;

  /// No description provided for @errorConflict.
  ///
  /// In en, this message translates to:
  /// **'This was changed on another device. Refresh and try again.'**
  String get errorConflict;

  /// No description provided for @errorStorage.
  ///
  /// In en, this message translates to:
  /// **'Could not save on this device. Is storage full?'**
  String get errorStorage;

  /// No description provided for @errorValidation.
  ///
  /// In en, this message translates to:
  /// **'Please check the highlighted fields.'**
  String get errorValidation;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @settingsData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsData;

  /// No description provided for @dataModeOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline — data stays on this device'**
  String get dataModeOffline;

  /// No description provided for @dataModeOnline.
  ///
  /// In en, this message translates to:
  /// **'Online — data lives on the server'**
  String get dataModeOnline;

  /// No description provided for @dataModeHybrid.
  ///
  /// In en, this message translates to:
  /// **'Hybrid — works offline, syncs when online'**
  String get dataModeHybrid;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @syncNever.
  ///
  /// In en, this message translates to:
  /// **'Not synced yet'**
  String get syncNever;

  /// No description provided for @syncInProgress.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncInProgress;

  /// No description provided for @syncLastAt.
  ///
  /// In en, this message translates to:
  /// **'Last synced {time}'**
  String syncLastAt(DateTime time);

  /// No description provided for @syncPending.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{All changes synced} =1{1 change waiting} other{{count} changes waiting}}'**
  String syncPending(int count);

  /// No description provided for @offlineBannerOnline.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Some actions need a connection.'**
  String get offlineBannerOnline;

  /// No description provided for @offlineBannerHybrid.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Changes are saved and will sync later.'**
  String get offlineBannerHybrid;

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// No description provided for @settingsBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get settingsBackup;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @loginEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get loginEmail;

  /// No description provided for @loginEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get loginEmailInvalid;

  /// No description provided for @loginPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get loginPassword;

  /// No description provided for @loginPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get loginPasswordRequired;

  /// No description provided for @loginSubmit.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginSubmit;

  /// No description provided for @loginWrongCredentials.
  ///
  /// In en, this message translates to:
  /// **'Email or password is incorrect.'**
  String get loginWrongCredentials;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutTitle;

  /// No description provided for @signOutMessage.
  ///
  /// In en, this message translates to:
  /// **'You will need to sign in again to use the app.'**
  String get signOutMessage;

  /// No description provided for @onboarding1Title.
  ///
  /// In en, this message translates to:
  /// **'Fast and simple'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Body.
  ///
  /// In en, this message translates to:
  /// **'Everything you need, one tap away.'**
  String get onboarding1Body;

  /// No description provided for @onboarding2Title.
  ///
  /// In en, this message translates to:
  /// **'Works without internet'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Body.
  ///
  /// In en, this message translates to:
  /// **'Keep working offline. Your data is saved on the device.'**
  String get onboarding2Body;

  /// No description provided for @onboarding3Title.
  ///
  /// In en, this message translates to:
  /// **'Yours and private'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Body.
  ///
  /// In en, this message translates to:
  /// **'Your data stays safe and under your control.'**
  String get onboarding3Body;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @onboardingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get onboardingNext;

  /// No description provided for @onboardingStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingStart;

  /// No description provided for @backupExport.
  ///
  /// In en, this message translates to:
  /// **'Back up to a file'**
  String get backupExport;

  /// No description provided for @backupExportHint.
  ///
  /// In en, this message translates to:
  /// **'Save all your data and keep the file somewhere safe.'**
  String get backupExportHint;

  /// No description provided for @backupRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore from a file'**
  String get backupRestore;

  /// No description provided for @backupRestoreHint.
  ///
  /// In en, this message translates to:
  /// **'Replace the data on this device with a backup.'**
  String get backupRestoreHint;

  /// No description provided for @backupRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace all data?'**
  String get backupRestoreTitle;

  /// No description provided for @backupRestoreMessage.
  ///
  /// In en, this message translates to:
  /// **'Everything on this device will be replaced by the backup. This cannot be undone.'**
  String get backupRestoreMessage;

  /// No description provided for @backupRestored.
  ///
  /// In en, this message translates to:
  /// **'Restored {rows} records'**
  String backupRestored(int rows);

  /// No description provided for @updateRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get updateRequiredTitle;

  /// No description provided for @updateRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'This version is no longer supported. Please update to continue.'**
  String get updateRequiredMessage;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateNow;

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'A new version is available'**
  String get updateAvailable;

  /// No description provided for @updateLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get updateLater;

  /// No description provided for @settingsSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settingsSecurity;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @appLockSwitch.
  ///
  /// In en, this message translates to:
  /// **'Lock with fingerprint or face'**
  String get appLockSwitch;

  /// No description provided for @appLockHint.
  ///
  /// In en, this message translates to:
  /// **'Ask to unlock when the app opens or returns after 30 seconds.'**
  String get appLockHint;

  /// No description provided for @appLockUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This device has no fingerprint, face or PIN lock.'**
  String get appLockUnavailable;

  /// No description provided for @appLockTitle.
  ///
  /// In en, this message translates to:
  /// **'App locked'**
  String get appLockTitle;

  /// No description provided for @appLockUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get appLockUnlock;

  /// No description provided for @appLockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock to continue'**
  String get appLockReason;

  /// No description provided for @notificationsAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get notificationsAllow;

  /// No description provided for @notificationsAllowed.
  ///
  /// In en, this message translates to:
  /// **'Notifications are on'**
  String get notificationsAllowed;

  /// No description provided for @notificationsDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off. You can turn them on in system settings.'**
  String get notificationsDenied;

  /// No description provided for @notificationsTest.
  ///
  /// In en, this message translates to:
  /// **'Send a test reminder'**
  String get notificationsTest;

  /// No description provided for @notificationsTestHint.
  ///
  /// In en, this message translates to:
  /// **'Arrives in 5 seconds, even if you close the app.'**
  String get notificationsTestHint;

  /// No description provided for @notificationsTestScheduled.
  ///
  /// In en, this message translates to:
  /// **'Reminder set for 5 seconds from now'**
  String get notificationsTestScheduled;

  /// No description provided for @notificationsTestTitle.
  ///
  /// In en, this message translates to:
  /// **'It works!'**
  String get notificationsTestTitle;

  /// No description provided for @notificationsTestBody.
  ///
  /// In en, this message translates to:
  /// **'Tap to open Settings.'**
  String get notificationsTestBody;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountMessage.
  ///
  /// In en, this message translates to:
  /// **'Your account and its data will be removed from the server and this device. This cannot be undone.'**
  String get deleteAccountMessage;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @privacyAnalytics.
  ///
  /// In en, this message translates to:
  /// **'Share usage statistics'**
  String get privacyAnalytics;

  /// No description provided for @privacyAnalyticsHint.
  ///
  /// In en, this message translates to:
  /// **'Anonymous screens and actions, to improve the app.'**
  String get privacyAnalyticsHint;

  /// No description provided for @privacyCrashReports.
  ///
  /// In en, this message translates to:
  /// **'Send crash reports'**
  String get privacyCrashReports;

  /// No description provided for @privacyCrashReportsHint.
  ///
  /// In en, this message translates to:
  /// **'Technical details when something breaks. No personal data.'**
  String get privacyCrashReportsHint;

  /// No description provided for @aboutPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get aboutPrivacyPolicy;

  /// No description provided for @aboutTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get aboutTerms;

  /// No description provided for @aboutLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get aboutLicenses;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get aboutVersion;

  /// No description provided for @reviewSection.
  ///
  /// In en, this message translates to:
  /// **'Feedback'**
  String get reviewSection;

  /// No description provided for @reviewRateApp.
  ///
  /// In en, this message translates to:
  /// **'Rate this app'**
  String get reviewRateApp;

  /// No description provided for @reviewRateAppHint.
  ///
  /// In en, this message translates to:
  /// **'A review helps others find the app'**
  String get reviewRateAppHint;

  /// No description provided for @notificationsWhy.
  ///
  /// In en, this message translates to:
  /// **'We use notifications only for reminders you set yourself. You can turn them off any time.'**
  String get notificationsWhy;

  /// No description provided for @permissionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get permissionContinue;

  /// No description provided for @permissionNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get permissionNotNow;

  /// No description provided for @permissionBlocked.
  ///
  /// In en, this message translates to:
  /// **'This permission is turned off. You can allow it in the system settings for this app.'**
  String get permissionBlocked;

  /// No description provided for @permissionOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get permissionOpenSettings;

  /// No description provided for @debugMenu.
  ///
  /// In en, this message translates to:
  /// **'Developer menu'**
  String get debugMenu;

  /// No description provided for @debugMenuHint.
  ///
  /// In en, this message translates to:
  /// **'Server, network log, sync and test tools. Not in production builds.'**
  String get debugMenuHint;

  /// No description provided for @debugBuild.
  ///
  /// In en, this message translates to:
  /// **'Build'**
  String get debugBuild;

  /// No description provided for @debugEnvironment.
  ///
  /// In en, this message translates to:
  /// **'Environment'**
  String get debugEnvironment;

  /// No description provided for @debugDataMode.
  ///
  /// In en, this message translates to:
  /// **'Data mode'**
  String get debugDataMode;

  /// No description provided for @debugServer.
  ///
  /// In en, this message translates to:
  /// **'Server'**
  String get debugServer;

  /// No description provided for @debugBaseUrl.
  ///
  /// In en, this message translates to:
  /// **'API base URL'**
  String get debugBaseUrl;

  /// No description provided for @debugBaseUrlHint.
  ///
  /// In en, this message translates to:
  /// **'Empty = the env file\'s value'**
  String get debugBaseUrlHint;

  /// No description provided for @debugMockServer.
  ///
  /// In en, this message translates to:
  /// **'Mock server'**
  String get debugMockServer;

  /// No description provided for @debugMockServerHint.
  ///
  /// In en, this message translates to:
  /// **'Answer every request from memory, no backend needed'**
  String get debugMockServerHint;

  /// No description provided for @debugSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get debugSave;

  /// No description provided for @debugReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get debugReset;

  /// No description provided for @debugRestartToApply.
  ///
  /// In en, this message translates to:
  /// **'Saved. Restart the app to apply.'**
  String get debugRestartToApply;

  /// No description provided for @debugSlowNetwork.
  ///
  /// In en, this message translates to:
  /// **'Slow network (2 s)'**
  String get debugSlowNetwork;

  /// No description provided for @debugFlakyNetwork.
  ///
  /// In en, this message translates to:
  /// **'Flaky network (30% fail)'**
  String get debugFlakyNetwork;

  /// No description provided for @debugClearMockData.
  ///
  /// In en, this message translates to:
  /// **'Clear mock server data'**
  String get debugClearMockData;

  /// No description provided for @debugCleared.
  ///
  /// In en, this message translates to:
  /// **'Cleared'**
  String get debugCleared;

  /// No description provided for @debugNetworkLog.
  ///
  /// In en, this message translates to:
  /// **'Network log'**
  String get debugNetworkLog;

  /// No description provided for @debugRequestCount.
  ///
  /// In en, this message translates to:
  /// **'{count} requests'**
  String debugRequestCount(int count);

  /// No description provided for @debugNoRequests.
  ///
  /// In en, this message translates to:
  /// **'No requests yet'**
  String get debugNoRequests;

  /// No description provided for @debugClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get debugClear;

  /// No description provided for @debugSync.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get debugSync;

  /// No description provided for @debugPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting to sync'**
  String get debugPending;

  /// No description provided for @debugLastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced'**
  String get debugLastSynced;

  /// No description provided for @debugNever.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get debugNever;

  /// No description provided for @debugSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get debugSyncNow;

  /// No description provided for @debugFlags.
  ///
  /// In en, this message translates to:
  /// **'Remote config'**
  String get debugFlags;

  /// No description provided for @debugNoFlags.
  ///
  /// In en, this message translates to:
  /// **'No flags'**
  String get debugNoFlags;

  /// No description provided for @debugRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get debugRefresh;

  /// No description provided for @debugTools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get debugTools;

  /// No description provided for @debugTestNotification.
  ///
  /// In en, this message translates to:
  /// **'Show a test notification'**
  String get debugTestNotification;

  /// No description provided for @debugTestCrash.
  ///
  /// In en, this message translates to:
  /// **'Send a test crash report'**
  String get debugTestCrash;

  /// No description provided for @debugTestCrashSent.
  ///
  /// In en, this message translates to:
  /// **'Test crash report sent (if crash reports are on)'**
  String get debugTestCrashSent;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navCustomers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get navCustomers;

  /// No description provided for @navOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get navOrders;

  /// No description provided for @navWorkshop.
  ///
  /// In en, this message translates to:
  /// **'Workshop'**
  String get navWorkshop;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @actionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get actionAdd;

  /// No description provided for @actionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// No description provided for @actionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get actionDone;

  /// No description provided for @actionNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get actionNext;

  /// No description provided for @actionBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get actionBack;

  /// No description provided for @actionShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get actionShare;

  /// No description provided for @actionPrint.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get actionPrint;

  /// No description provided for @actionCall.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get actionCall;

  /// No description provided for @actionWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get actionWhatsApp;

  /// No description provided for @actionSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get actionSearch;

  /// No description provided for @actionClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get actionClear;

  /// No description provided for @actionSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get actionSeeAll;

  /// No description provided for @actionCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get actionCopy;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @actionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get actionConfirm;

  /// No description provided for @actionUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get actionUndo;

  /// No description provided for @commonNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get commonNotes;

  /// No description provided for @commonOptional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get commonOptional;

  /// No description provided for @commonToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get commonToday;

  /// No description provided for @commonTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get commonTomorrow;

  /// No description provided for @commonYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get commonYesterday;

  /// No description provided for @commonTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get commonTotal;

  /// No description provided for @commonPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get commonPaid;

  /// No description provided for @commonBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get commonBalance;

  /// No description provided for @commonDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get commonDue;

  /// No description provided for @commonNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get commonNone;

  /// No description provided for @commonPieces.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 piece} other{{count} pieces}}'**
  String commonPieces(int count);

  /// No description provided for @commonDaysLate.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day late} other{{days} days late}}'**
  String commonDaysLate(int days);

  /// No description provided for @commonInDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Today} =1{Tomorrow} other{In {days} days}}'**
  String commonInDays(int days);

  /// No description provided for @whatsAppMissing.
  ///
  /// In en, this message translates to:
  /// **'This customer has no phone number yet.'**
  String get whatsAppMissing;

  /// No description provided for @openFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the app on this phone.'**
  String get openFailed;

  /// No description provided for @unitInch.
  ///
  /// In en, this message translates to:
  /// **'Inches'**
  String get unitInch;

  /// No description provided for @unitCm.
  ///
  /// In en, this message translates to:
  /// **'Centimetres'**
  String get unitCm;

  /// No description provided for @genderUnspecified.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get genderUnspecified;

  /// No description provided for @genderMale.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get genderFemale;

  /// No description provided for @genderOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get genderOther;

  /// No description provided for @fitSlim.
  ///
  /// In en, this message translates to:
  /// **'Slim fit'**
  String get fitSlim;

  /// No description provided for @fitRegular.
  ///
  /// In en, this message translates to:
  /// **'Regular fit'**
  String get fitRegular;

  /// No description provided for @fitLoose.
  ///
  /// In en, this message translates to:
  /// **'Loose fit'**
  String get fitLoose;

  /// No description provided for @statusBooked.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get statusBooked;

  /// No description provided for @statusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get statusInProgress;

  /// No description provided for @statusTrial.
  ///
  /// In en, this message translates to:
  /// **'Trial'**
  String get statusTrial;

  /// No description provided for @statusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get statusReady;

  /// No description provided for @statusDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get statusDelivered;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @stageReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get stageReceived;

  /// No description provided for @stageCutting.
  ///
  /// In en, this message translates to:
  /// **'Cutting'**
  String get stageCutting;

  /// No description provided for @stageStitching.
  ///
  /// In en, this message translates to:
  /// **'Stitching'**
  String get stageStitching;

  /// No description provided for @stageFinishing.
  ///
  /// In en, this message translates to:
  /// **'Finishing'**
  String get stageFinishing;

  /// No description provided for @stageTrial.
  ///
  /// In en, this message translates to:
  /// **'Trial fitting'**
  String get stageTrial;

  /// No description provided for @stageReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get stageReady;

  /// No description provided for @stageDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get stageDelivered;

  /// No description provided for @methodCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get methodCash;

  /// No description provided for @methodBankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get methodBankTransfer;

  /// No description provided for @methodCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get methodCard;

  /// No description provided for @methodMobileWallet.
  ///
  /// In en, this message translates to:
  /// **'Mobile wallet'**
  String get methodMobileWallet;

  /// No description provided for @methodOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get methodOther;

  /// No description provided for @paymentKindAdvance.
  ///
  /// In en, this message translates to:
  /// **'Advance'**
  String get paymentKindAdvance;

  /// No description provided for @paymentKindPayment.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get paymentKindPayment;

  /// No description provided for @paymentKindRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get paymentKindRefund;

  /// No description provided for @fabricCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer\'s fabric'**
  String get fabricCustomer;

  /// No description provided for @fabricShop.
  ///
  /// In en, this message translates to:
  /// **'Shop\'s fabric'**
  String get fabricShop;

  /// No description provided for @expenseRent.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get expenseRent;

  /// No description provided for @expenseElectricity.
  ///
  /// In en, this message translates to:
  /// **'Electricity'**
  String get expenseElectricity;

  /// No description provided for @expenseSalaries.
  ///
  /// In en, this message translates to:
  /// **'Salaries & wages'**
  String get expenseSalaries;

  /// No description provided for @expenseFabric.
  ///
  /// In en, this message translates to:
  /// **'Fabric purchase'**
  String get expenseFabric;

  /// No description provided for @expenseMaterials.
  ///
  /// In en, this message translates to:
  /// **'Buttons, thread & lace'**
  String get expenseMaterials;

  /// No description provided for @expenseTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get expenseTransport;

  /// No description provided for @expenseMachinery.
  ///
  /// In en, this message translates to:
  /// **'Machinery'**
  String get expenseMachinery;

  /// No description provided for @expenseMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get expenseMaintenance;

  /// No description provided for @expensePackaging.
  ///
  /// In en, this message translates to:
  /// **'Packaging'**
  String get expensePackaging;

  /// No description provided for @expenseMarketing.
  ///
  /// In en, this message translates to:
  /// **'Marketing'**
  String get expenseMarketing;

  /// No description provided for @expenseOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get expenseOther;

  /// No description provided for @categoryPakistani.
  ///
  /// In en, this message translates to:
  /// **'Pakistani'**
  String get categoryPakistani;

  /// No description provided for @categoryIndian.
  ///
  /// In en, this message translates to:
  /// **'Indian'**
  String get categoryIndian;

  /// No description provided for @categoryArabic.
  ///
  /// In en, this message translates to:
  /// **'Arabic'**
  String get categoryArabic;

  /// No description provided for @categoryFormal.
  ///
  /// In en, this message translates to:
  /// **'Formal & office'**
  String get categoryFormal;

  /// No description provided for @categoryWesternMen.
  ///
  /// In en, this message translates to:
  /// **'Western men'**
  String get categoryWesternMen;

  /// No description provided for @categoryWesternWomen.
  ///
  /// In en, this message translates to:
  /// **'Western women'**
  String get categoryWesternWomen;

  /// No description provided for @categoryAfrican.
  ///
  /// In en, this message translates to:
  /// **'African'**
  String get categoryAfrican;

  /// No description provided for @categoryBridal.
  ///
  /// In en, this message translates to:
  /// **'Bridal'**
  String get categoryBridal;

  /// No description provided for @categoryKids.
  ///
  /// In en, this message translates to:
  /// **'Kids'**
  String get categoryKids;

  /// No description provided for @categoryUniform.
  ///
  /// In en, this message translates to:
  /// **'Uniforms'**
  String get categoryUniform;

  /// No description provided for @categorySportswear.
  ///
  /// In en, this message translates to:
  /// **'Sportswear'**
  String get categorySportswear;

  /// No description provided for @categoryAlteration.
  ///
  /// In en, this message translates to:
  /// **'Alterations'**
  String get categoryAlteration;

  /// No description provided for @categoryCustom.
  ///
  /// In en, this message translates to:
  /// **'My garments'**
  String get categoryCustom;

  /// No description provided for @audienceMen.
  ///
  /// In en, this message translates to:
  /// **'Men'**
  String get audienceMen;

  /// No description provided for @audienceWomen.
  ///
  /// In en, this message translates to:
  /// **'Women'**
  String get audienceWomen;

  /// No description provided for @audienceKids.
  ///
  /// In en, this message translates to:
  /// **'Kids'**
  String get audienceKids;

  /// No description provided for @audienceUnisex.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get audienceUnisex;

  /// No description provided for @regionNeck.
  ///
  /// In en, this message translates to:
  /// **'Neck'**
  String get regionNeck;

  /// No description provided for @regionTorso.
  ///
  /// In en, this message translates to:
  /// **'Chest & shoulders'**
  String get regionTorso;

  /// No description provided for @regionArm.
  ///
  /// In en, this message translates to:
  /// **'Arms'**
  String get regionArm;

  /// No description provided for @regionWaist.
  ///
  /// In en, this message translates to:
  /// **'Waist & hip'**
  String get regionWaist;

  /// No description provided for @regionLeg.
  ///
  /// In en, this message translates to:
  /// **'Legs'**
  String get regionLeg;

  /// No description provided for @regionLength.
  ///
  /// In en, this message translates to:
  /// **'Lengths'**
  String get regionLength;

  /// No description provided for @regionOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get regionOther;

  /// No description provided for @garmentPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a garment'**
  String get garmentPickerTitle;

  /// No description provided for @garmentPickerSearch.
  ///
  /// In en, this message translates to:
  /// **'Search: kameez, suit, abaya…'**
  String get garmentPickerSearch;

  /// No description provided for @garmentPickerAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get garmentPickerAll;

  /// No description provided for @garmentPickerEmpty.
  ///
  /// In en, this message translates to:
  /// **'No garment matches'**
  String get garmentPickerEmpty;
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
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

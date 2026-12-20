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

  /// No description provided for @businessSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get businessSectionTitle;

  /// No description provided for @businessProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop profile'**
  String get businessProfileTitle;

  /// No description provided for @businessProfileHint.
  ///
  /// In en, this message translates to:
  /// **'Name, contact, currency, invoices'**
  String get businessProfileHint;

  /// No description provided for @businessProfileSaved.
  ///
  /// In en, this message translates to:
  /// **'Shop profile saved'**
  String get businessProfileSaved;

  /// No description provided for @businessCountrySearch.
  ///
  /// In en, this message translates to:
  /// **'Search country or currency'**
  String get businessCountrySearch;

  /// No description provided for @businessCurrencySymbol.
  ///
  /// In en, this message translates to:
  /// **'Currency symbol'**
  String get businessCurrencySymbol;

  /// No description provided for @businessOrdersSection.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get businessOrdersSection;

  /// No description provided for @businessOrderPrefix.
  ///
  /// In en, this message translates to:
  /// **'Order number prefix'**
  String get businessOrderPrefix;

  /// No description provided for @businessNextOrder.
  ///
  /// In en, this message translates to:
  /// **'Next order: {number}'**
  String businessNextOrder(String number);

  /// No description provided for @businessPrefixRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a prefix, e.g. TB-'**
  String get businessPrefixRequired;

  /// No description provided for @businessDeliveryDays.
  ///
  /// In en, this message translates to:
  /// **'Usual delivery time'**
  String get businessDeliveryDays;

  /// No description provided for @businessDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Same day} =1{1 day} other{{count} days}}'**
  String businessDays(int count);

  /// No description provided for @businessTax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get businessTax;

  /// No description provided for @businessTaxHint.
  ///
  /// In en, this message translates to:
  /// **'Added to new orders. Leave empty for none.'**
  String get businessTaxHint;

  /// No description provided for @businessReminderTime.
  ///
  /// In en, this message translates to:
  /// **'Daily reminder'**
  String get businessReminderTime;

  /// No description provided for @businessReminderHint.
  ///
  /// In en, this message translates to:
  /// **'When to remind you about due orders'**
  String get businessReminderHint;

  /// No description provided for @businessInvoiceSection.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get businessInvoiceSection;

  /// No description provided for @businessInvoiceTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms printed on invoices'**
  String get businessInvoiceTerms;

  /// No description provided for @businessInvoiceTermsHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Please collect within 30 days.'**
  String get businessInvoiceTermsHint;

  /// No description provided for @garmentLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Garments and prices'**
  String get garmentLibraryTitle;

  /// No description provided for @garmentLibraryHint.
  ///
  /// In en, this message translates to:
  /// **'Set prices, hide items, add your own designs'**
  String get garmentLibraryHint;

  /// No description provided for @garmentLibrarySummary.
  ///
  /// In en, this message translates to:
  /// **'{total} garments · {hidden} hidden'**
  String garmentLibrarySummary(int total, int hidden);

  /// No description provided for @garmentNew.
  ///
  /// In en, this message translates to:
  /// **'New garment'**
  String get garmentNew;

  /// No description provided for @garmentFieldCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 measurement} other{{count} measurements}}'**
  String garmentFieldCount(int count);

  /// No description provided for @garmentNoPrice.
  ///
  /// In en, this message translates to:
  /// **'No price'**
  String get garmentNoPrice;

  /// No description provided for @garmentSaved.
  ///
  /// In en, this message translates to:
  /// **'Garment saved'**
  String get garmentSaved;

  /// No description provided for @garmentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Garment deleted'**
  String get garmentDeleted;

  /// No description provided for @garmentDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this garment?'**
  String get garmentDeleteTitle;

  /// No description provided for @garmentDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Existing orders keep their details.'**
  String get garmentDeleteMessage;

  /// No description provided for @garmentDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get garmentDetails;

  /// No description provided for @garmentName.
  ///
  /// In en, this message translates to:
  /// **'Garment name'**
  String get garmentName;

  /// No description provided for @garmentNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name'**
  String get garmentNameRequired;

  /// No description provided for @garmentCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get garmentCategory;

  /// No description provided for @garmentBuiltInHint.
  ///
  /// In en, this message translates to:
  /// **'Built-in garment. You can set its price and add measurements.'**
  String get garmentBuiltInHint;

  /// No description provided for @garmentPricing.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get garmentPricing;

  /// No description provided for @garmentPrice.
  ///
  /// In en, this message translates to:
  /// **'Stitching price per piece'**
  String get garmentPrice;

  /// No description provided for @garmentPriceHint.
  ///
  /// In en, this message translates to:
  /// **'Filled in automatically on new orders'**
  String get garmentPriceHint;

  /// No description provided for @garmentShowWhenOrdering.
  ///
  /// In en, this message translates to:
  /// **'Show when booking orders'**
  String get garmentShowWhenOrdering;

  /// No description provided for @garmentFieldsTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 measurement} other{{count} measurements}}'**
  String garmentFieldsTitle(int count);

  /// No description provided for @garmentFieldsRequired.
  ///
  /// In en, this message translates to:
  /// **'Add at least one measurement'**
  String get garmentFieldsRequired;

  /// No description provided for @garmentAddField.
  ///
  /// In en, this message translates to:
  /// **'Add measurement'**
  String get garmentAddField;

  /// No description provided for @garmentCreateField.
  ///
  /// In en, this message translates to:
  /// **'Create a new measurement'**
  String get garmentCreateField;

  /// No description provided for @garmentNewFieldName.
  ///
  /// In en, this message translates to:
  /// **'Measurement name'**
  String get garmentNewFieldName;

  /// No description provided for @garmentFieldRegion.
  ///
  /// In en, this message translates to:
  /// **'Body area'**
  String get garmentFieldRegion;

  /// No description provided for @garmentStylesTitle.
  ///
  /// In en, this message translates to:
  /// **'Design options'**
  String get garmentStylesTitle;

  /// No description provided for @expensesTitle.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expensesTitle;

  /// No description provided for @expensesHint.
  ///
  /// In en, this message translates to:
  /// **'Rent, salaries, materials'**
  String get expensesHint;

  /// No description provided for @expensesMonthTotal.
  ///
  /// In en, this message translates to:
  /// **'Spent this month'**
  String get expensesMonthTotal;

  /// No description provided for @expensesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No expenses recorded'**
  String get expensesEmpty;

  /// No description provided for @expensesEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Track rent, salaries and materials to see your real profit.'**
  String get expensesEmptyHint;

  /// No description provided for @expenseNew.
  ///
  /// In en, this message translates to:
  /// **'Add expense'**
  String get expenseNew;

  /// No description provided for @expenseEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit expense'**
  String get expenseEdit;

  /// No description provided for @expenseAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get expenseAmount;

  /// No description provided for @expenseAmountRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount'**
  String get expenseAmountRequired;

  /// No description provided for @expenseCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get expenseCategory;

  /// No description provided for @expenseDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get expenseDate;

  /// No description provided for @expenseSaved.
  ///
  /// In en, this message translates to:
  /// **'Expense saved'**
  String get expenseSaved;

  /// No description provided for @expenseDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this expense?'**
  String get expenseDeleteTitle;

  /// No description provided for @expensePreviousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get expensePreviousMonth;

  /// No description provided for @expenseNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get expenseNextMonth;

  /// No description provided for @reportsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reportsTitle;

  /// No description provided for @reportsHint.
  ///
  /// In en, this message translates to:
  /// **'Income, expenses, profit, best sellers'**
  String get reportsHint;

  /// No description provided for @reportsThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get reportsThisMonth;

  /// No description provided for @reportsLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Last month'**
  String get reportsLastMonth;

  /// No description provided for @reportsLast3Months.
  ///
  /// In en, this message translates to:
  /// **'3 months'**
  String get reportsLast3Months;

  /// No description provided for @reportsThisYear.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get reportsThisYear;

  /// No description provided for @reportsRevenue.
  ///
  /// In en, this message translates to:
  /// **'Collected'**
  String get reportsRevenue;

  /// No description provided for @reportsExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get reportsExpenses;

  /// No description provided for @reportsProfit.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get reportsProfit;

  /// No description provided for @reportsBookedValue.
  ///
  /// In en, this message translates to:
  /// **'Orders value'**
  String get reportsBookedValue;

  /// No description provided for @reportsOrdersBooked.
  ///
  /// In en, this message translates to:
  /// **'Orders booked'**
  String get reportsOrdersBooked;

  /// No description provided for @reportsOrdersDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get reportsOrdersDelivered;

  /// No description provided for @reportsOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Still to collect'**
  String get reportsOutstanding;

  /// No description provided for @reportsPieces.
  ///
  /// In en, this message translates to:
  /// **'Pieces'**
  String get reportsPieces;

  /// No description provided for @reportsTopGarments.
  ///
  /// In en, this message translates to:
  /// **'Most ordered'**
  String get reportsTopGarments;

  /// No description provided for @reportsByMethod.
  ///
  /// In en, this message translates to:
  /// **'Payments by method'**
  String get reportsByMethod;

  /// No description provided for @reportsExpensesByCategory.
  ///
  /// In en, this message translates to:
  /// **'Expenses by category'**
  String get reportsExpensesByCategory;

  /// No description provided for @reportsNoOrders.
  ///
  /// In en, this message translates to:
  /// **'No orders in this period'**
  String get reportsNoOrders;

  /// No description provided for @reportsNoPayments.
  ///
  /// In en, this message translates to:
  /// **'No payments in this period'**
  String get reportsNoPayments;

  /// No description provided for @reportsExport.
  ///
  /// In en, this message translates to:
  /// **'Share as PDF'**
  String get reportsExport;

  /// No description provided for @reportsExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the PDF'**
  String get reportsExportFailed;

  /// No description provided for @reportsPdfFooter.
  ///
  /// In en, this message translates to:
  /// **'Made with TailorBook — works offline'**
  String get reportsPdfFooter;

  /// No description provided for @businessExpressPercent.
  ///
  /// In en, this message translates to:
  /// **'Express surcharge'**
  String get businessExpressPercent;

  /// No description provided for @businessExpressPercentHint.
  ///
  /// In en, this message translates to:
  /// **'Added automatically to express orders, as % of the stitching price. 0 = off.'**
  String get businessExpressPercentHint;

  /// No description provided for @importTitle.
  ///
  /// In en, this message translates to:
  /// **'Import from Excel / CSV'**
  String get importTitle;

  /// No description provided for @importHint.
  ///
  /// In en, this message translates to:
  /// **'Bring your old customer register in'**
  String get importHint;

  /// No description provided for @importIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Bring your register with you'**
  String get importIntroTitle;

  /// No description provided for @importIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Names, phone numbers and measurements come straight in from a spreadsheet. The file stays on your phone.'**
  String get importIntroBody;

  /// No description provided for @importStep1.
  ///
  /// In en, this message translates to:
  /// **'In Excel or Google Sheets, save the sheet as CSV (UTF-8).'**
  String get importStep1;

  /// No description provided for @importStep2.
  ///
  /// In en, this message translates to:
  /// **'Pick the file here.'**
  String get importStep2;

  /// No description provided for @importStep3.
  ///
  /// In en, this message translates to:
  /// **'Check what each column is, then import.'**
  String get importStep3;

  /// No description provided for @importPick.
  ///
  /// In en, this message translates to:
  /// **'Choose CSV file'**
  String get importPick;

  /// No description provided for @importTemplate.
  ///
  /// In en, this message translates to:
  /// **'Share a sample file'**
  String get importTemplate;

  /// No description provided for @importUnreadable.
  ///
  /// In en, this message translates to:
  /// **'This file could not be read. Save it as CSV and try again.'**
  String get importUnreadable;

  /// No description provided for @importEmpty.
  ///
  /// In en, this message translates to:
  /// **'The file needs a header row and at least one customer.'**
  String get importEmpty;

  /// No description provided for @importRows.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 row} other{{count} rows}}'**
  String importRows(int count);

  /// No description provided for @importChangeFile.
  ///
  /// In en, this message translates to:
  /// **'Change file'**
  String get importChangeFile;

  /// No description provided for @importGarment.
  ///
  /// In en, this message translates to:
  /// **'Measurements are for'**
  String get importGarment;

  /// No description provided for @importGarmentNone.
  ///
  /// In en, this message translates to:
  /// **'No measurements'**
  String get importGarmentNone;

  /// No description provided for @importGarmentHint.
  ///
  /// In en, this message translates to:
  /// **'Columns named like a measurement (Chest, Waist…) are saved for this garment.'**
  String get importGarmentHint;

  /// No description provided for @importColumns.
  ///
  /// In en, this message translates to:
  /// **'Columns'**
  String get importColumns;

  /// No description provided for @importColumnSample.
  ///
  /// In en, this message translates to:
  /// **'e.g. {sample}'**
  String importColumnSample(String sample);

  /// No description provided for @importIgnore.
  ///
  /// In en, this message translates to:
  /// **'Skip this column'**
  String get importIgnore;

  /// No description provided for @importNeedsName.
  ///
  /// In en, this message translates to:
  /// **'Choose which column has the customer names.'**
  String get importNeedsName;

  /// No description provided for @importPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get importPreview;

  /// No description provided for @importMeasurementsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 measurement} other{{count} measurements}}'**
  String importMeasurementsCount(int count);

  /// No description provided for @importAction.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Import 1 customer} other{Import {count} customers}}'**
  String importAction(int count);

  /// No description provided for @importProgress.
  ///
  /// In en, this message translates to:
  /// **'Importing {done} of {total}…'**
  String importProgress(int done, int total);

  /// No description provided for @importDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Import finished'**
  String get importDoneTitle;

  /// No description provided for @importDoneImported.
  ///
  /// In en, this message translates to:
  /// **'New customers'**
  String get importDoneImported;

  /// No description provided for @importDoneDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Already in your book (same phone)'**
  String get importDoneDuplicates;

  /// No description provided for @importDoneEmpty.
  ///
  /// In en, this message translates to:
  /// **'Skipped, no name'**
  String get importDoneEmpty;

  /// No description provided for @importDoneFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not be saved'**
  String get importDoneFailed;

  /// No description provided for @importDoneMeasurements.
  ///
  /// In en, this message translates to:
  /// **'Measurement records'**
  String get importDoneMeasurements;

  /// No description provided for @importViewCustomers.
  ///
  /// In en, this message translates to:
  /// **'View customers'**
  String get importViewCustomers;

  /// No description provided for @importAnother.
  ///
  /// In en, this message translates to:
  /// **'Import another file'**
  String get importAnother;

  /// No description provided for @importColName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get importColName;

  /// No description provided for @importColPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get importColPhone;

  /// No description provided for @importColWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get importColWhatsApp;

  /// No description provided for @importColAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get importColAddress;

  /// No description provided for @importColNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get importColNotes;

  /// No description provided for @businessShopSectionHint.
  ///
  /// In en, this message translates to:
  /// **'Printed on invoices and messages'**
  String get businessShopSectionHint;

  /// No description provided for @businessContactSectionHint.
  ///
  /// In en, this message translates to:
  /// **'Customers see these on every invoice'**
  String get businessContactSectionHint;

  /// No description provided for @businessRegionSectionHint.
  ///
  /// In en, this message translates to:
  /// **'Money and measurement format'**
  String get businessRegionSectionHint;

  /// No description provided for @businessOrdersSectionHint.
  ///
  /// In en, this message translates to:
  /// **'Numbers, delivery time and charges'**
  String get businessOrdersSectionHint;

  /// No description provided for @businessInvoiceSectionHint.
  ///
  /// In en, this message translates to:
  /// **'Shown at the bottom of every invoice'**
  String get businessInvoiceSectionHint;

  /// No description provided for @businessCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get businessCountry;

  /// No description provided for @businessUnit.
  ///
  /// In en, this message translates to:
  /// **'Measure in'**
  String get businessUnit;

  /// No description provided for @garmentDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'How it appears when booking an order'**
  String get garmentDetailsHint;

  /// No description provided for @garmentPricingHint.
  ///
  /// In en, this message translates to:
  /// **'Your standard rate for this garment'**
  String get garmentPricingHint;

  /// No description provided for @garmentFieldsHint.
  ///
  /// In en, this message translates to:
  /// **'What you measure for this garment'**
  String get garmentFieldsHint;

  /// No description provided for @garmentStylesHint.
  ///
  /// In en, this message translates to:
  /// **'Design choices offered on each piece'**
  String get garmentStylesHint;

  /// No description provided for @garmentNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Sherwani'**
  String get garmentNameHint;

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

  /// No description provided for @customersTitle.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customersTitle;

  /// No description provided for @customersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No customers yet} =1{1 customer} other{{count} customers}}'**
  String customersCount(int count);

  /// No description provided for @customersSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search name, phone or C-code'**
  String get customersSearchHint;

  /// No description provided for @customersFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get customersFilterAll;

  /// No description provided for @customersFilterVip.
  ///
  /// In en, this message translates to:
  /// **'VIP'**
  String get customersFilterVip;

  /// No description provided for @customersFilterBalance.
  ///
  /// In en, this message translates to:
  /// **'Has balance'**
  String get customersFilterBalance;

  /// No description provided for @customersNoResults.
  ///
  /// In en, this message translates to:
  /// **'No customer matches'**
  String get customersNoResults;

  /// No description provided for @customersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your customer diary is empty'**
  String get customersEmptyTitle;

  /// No description provided for @customersEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add your first customer to save their measurements and orders. Everything stays on this phone.'**
  String get customersEmptyMessage;

  /// No description provided for @customerOpenOrders.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 open order} other{{count} open orders}}'**
  String customerOpenOrders(int count);

  /// No description provided for @customerNew.
  ///
  /// In en, this message translates to:
  /// **'New customer'**
  String get customerNew;

  /// No description provided for @customerEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit customer'**
  String get customerEdit;

  /// No description provided for @customerNewFamily.
  ///
  /// In en, this message translates to:
  /// **'New family member'**
  String get customerNewFamily;

  /// No description provided for @customerEditFamily.
  ///
  /// In en, this message translates to:
  /// **'Edit family member'**
  String get customerEditFamily;

  /// No description provided for @customerSaved.
  ///
  /// In en, this message translates to:
  /// **'Customer saved'**
  String get customerSaved;

  /// No description provided for @customerDeleted.
  ///
  /// In en, this message translates to:
  /// **'Customer deleted'**
  String get customerDeleted;

  /// No description provided for @customerDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this customer?'**
  String get customerDeleteTitle;

  /// No description provided for @customerDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Their orders and payments stay in your records.'**
  String get customerDeleteMessage;

  /// No description provided for @customerNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter the customer\'s name'**
  String get customerNameRequired;

  /// No description provided for @customerPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get customerPhoneInvalid;

  /// No description provided for @customerEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get customerEmailInvalid;

  /// No description provided for @customerFamilyOf.
  ///
  /// In en, this message translates to:
  /// **'Family of {name}'**
  String customerFamilyOf(String name);

  /// No description provided for @customerSectionContact.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get customerSectionContact;

  /// No description provided for @customerSectionPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get customerSectionPersonal;

  /// No description provided for @customerName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get customerName;

  /// No description provided for @customerRelation.
  ///
  /// In en, this message translates to:
  /// **'Relation'**
  String get customerRelation;

  /// No description provided for @customerRelationHint.
  ///
  /// In en, this message translates to:
  /// **'Son, wife, brother…'**
  String get customerRelationHint;

  /// No description provided for @customerPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get customerPhone;

  /// No description provided for @customerWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp number'**
  String get customerWhatsApp;

  /// No description provided for @customerWhatsAppSame.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp on the same number'**
  String get customerWhatsAppSame;

  /// No description provided for @customerEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get customerEmail;

  /// No description provided for @customerAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get customerAddress;

  /// No description provided for @customerBirthday.
  ///
  /// In en, this message translates to:
  /// **'Birthday'**
  String get customerBirthday;

  /// No description provided for @customerBirthdayNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set — add it to send birthday wishes'**
  String get customerBirthdayNotSet;

  /// No description provided for @customerVip.
  ///
  /// In en, this message translates to:
  /// **'VIP customer'**
  String get customerVip;

  /// No description provided for @customerVipHint.
  ///
  /// In en, this message translates to:
  /// **'Shown with a star and first in your mind'**
  String get customerVipHint;

  /// No description provided for @customerNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Preferences, body posture, favourite styles…'**
  String get customerNotesHint;

  /// No description provided for @customerDuplicateTitle.
  ///
  /// In en, this message translates to:
  /// **'Number already saved'**
  String get customerDuplicateTitle;

  /// No description provided for @customerDuplicateMessage.
  ///
  /// In en, this message translates to:
  /// **'{name} ({code}) has this number.'**
  String customerDuplicateMessage(String name, String code);

  /// No description provided for @customerDuplicateOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get customerDuplicateOpen;

  /// No description provided for @customerNewOrder.
  ///
  /// In en, this message translates to:
  /// **'New order'**
  String get customerNewOrder;

  /// No description provided for @customerWhatsAppGreeting.
  ///
  /// In en, this message translates to:
  /// **'Assalam-o-Alaikum {name}, this is {shop}.'**
  String customerWhatsAppGreeting(String name, String shop);

  /// No description provided for @customerMeasure.
  ///
  /// In en, this message translates to:
  /// **'Measure'**
  String get customerMeasure;

  /// No description provided for @customerTotalOrdered.
  ///
  /// In en, this message translates to:
  /// **'Total orders'**
  String get customerTotalOrdered;

  /// No description provided for @customerMeasurements.
  ///
  /// In en, this message translates to:
  /// **'Measurements'**
  String get customerMeasurements;

  /// No description provided for @customerNoMeasurements.
  ///
  /// In en, this message translates to:
  /// **'No measurements yet.'**
  String get customerNoMeasurements;

  /// No description provided for @customerTakeMeasurements.
  ///
  /// In en, this message translates to:
  /// **'Take now'**
  String get customerTakeMeasurements;

  /// No description provided for @customerVersions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 version} other{{count} versions}}'**
  String customerVersions(int count);

  /// No description provided for @customerUpdateMeasurements.
  ///
  /// In en, this message translates to:
  /// **'Update measurements'**
  String get customerUpdateMeasurements;

  /// No description provided for @customerOrders.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get customerOrders;

  /// No description provided for @customerNoOrders.
  ///
  /// In en, this message translates to:
  /// **'No orders yet.'**
  String get customerNoOrders;

  /// No description provided for @customerFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get customerFamily;

  /// No description provided for @customerAddFamily.
  ///
  /// In en, this message translates to:
  /// **'Add member'**
  String get customerAddFamily;

  /// No description provided for @customerNoFamily.
  ///
  /// In en, this message translates to:
  /// **'Add family members to keep everyone\'s sizes in one place.'**
  String get customerNoFamily;

  /// No description provided for @customerAbout.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get customerAbout;

  /// No description provided for @customerBalanceDue.
  ///
  /// In en, this message translates to:
  /// **'Balance due'**
  String get customerBalanceDue;

  /// No description provided for @customerSendReminder.
  ///
  /// In en, this message translates to:
  /// **'Send balance reminder on WhatsApp'**
  String get customerSendReminder;

  /// No description provided for @customerPaymentReminderMessage.
  ///
  /// In en, this message translates to:
  /// **'Assalam-o-Alaikum {name}, a gentle reminder from {shop}: your remaining balance is {amount}. Thank you!'**
  String customerPaymentReminderMessage(
    String name,
    String amount,
    String shop,
  );

  /// No description provided for @customerLedger.
  ///
  /// In en, this message translates to:
  /// **'Account (khata)'**
  String get customerLedger;

  /// No description provided for @customerLedgerLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get customerLedgerLess;

  /// No description provided for @customerLedgerOrder.
  ///
  /// In en, this message translates to:
  /// **'Order {number}'**
  String customerLedgerOrder(String number);

  /// No description provided for @customerLedgerBalance.
  ///
  /// In en, this message translates to:
  /// **'Bal {amount}'**
  String customerLedgerBalance(String amount);

  /// No description provided for @customerSectionContactHint.
  ///
  /// In en, this message translates to:
  /// **'For calls, WhatsApp updates and reminders'**
  String get customerSectionContactHint;

  /// No description provided for @customerSectionPersonalHint.
  ///
  /// In en, this message translates to:
  /// **'Helps you greet them and remember what they like'**
  String get customerSectionPersonalHint;

  /// No description provided for @customerNotesSectionHint.
  ///
  /// In en, this message translates to:
  /// **'Only you can see these'**
  String get customerNotesSectionHint;

  /// No description provided for @customerPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'0300 1234567'**
  String get customerPhoneHint;

  /// No description provided for @customerNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Muhammad Usman'**
  String get customerNameHint;

  /// No description provided for @dashboardNewOrder.
  ///
  /// In en, this message translates to:
  /// **'New order'**
  String get dashboardNewOrder;

  /// No description provided for @dashboardAtAGlance.
  ///
  /// In en, this message translates to:
  /// **'At a glance'**
  String get dashboardAtAGlance;

  /// No description provided for @dashboardDueSoon.
  ///
  /// In en, this message translates to:
  /// **'Due soon'**
  String get dashboardDueSoon;

  /// No description provided for @dashboardNothingDue.
  ///
  /// In en, this message translates to:
  /// **'Nothing due in the next few days.'**
  String get dashboardNothingDue;

  /// No description provided for @dashboardOverdueTitle.
  ///
  /// In en, this message translates to:
  /// **'Late orders'**
  String get dashboardOverdueTitle;

  /// No description provided for @dashboardPipelineTitle.
  ///
  /// In en, this message translates to:
  /// **'Workshop pipeline'**
  String get dashboardPipelineTitle;

  /// No description provided for @dashboardWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'Bookings this week'**
  String get dashboardWeekTitle;

  /// No description provided for @dashboardWeekSemantics.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 order booked this week} other{{count} orders booked this week}}'**
  String dashboardWeekSemantics(int count);

  /// No description provided for @dashboardGoodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get dashboardGoodMorning;

  /// No description provided for @dashboardGoodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get dashboardGoodAfternoon;

  /// No description provided for @dashboardGoodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get dashboardGoodEvening;

  /// No description provided for @dashboardOfflineBadge.
  ///
  /// In en, this message translates to:
  /// **'Works offline'**
  String get dashboardOfflineBadge;

  /// No description provided for @dashboardNewCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get dashboardNewCustomer;

  /// No description provided for @dashboardMeasure.
  ///
  /// In en, this message translates to:
  /// **'Measure'**
  String get dashboardMeasure;

  /// No description provided for @dashboardActiveOrders.
  ///
  /// In en, this message translates to:
  /// **'Active orders'**
  String get dashboardActiveOrders;

  /// No description provided for @dashboardDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get dashboardDueToday;

  /// No description provided for @dashboardOverdue.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get dashboardOverdue;

  /// No description provided for @dashboardReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to collect'**
  String get dashboardReady;

  /// No description provided for @dashboardMonthRevenue.
  ///
  /// In en, this message translates to:
  /// **'Collected this month'**
  String get dashboardMonthRevenue;

  /// No description provided for @dashboardOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Still to collect'**
  String get dashboardOutstanding;

  /// No description provided for @dashboardStepCustomer.
  ///
  /// In en, this message translates to:
  /// **'Add a customer'**
  String get dashboardStepCustomer;

  /// No description provided for @dashboardStepMeasure.
  ///
  /// In en, this message translates to:
  /// **'Take measurements'**
  String get dashboardStepMeasure;

  /// No description provided for @dashboardStepOrder.
  ///
  /// In en, this message translates to:
  /// **'Book the order'**
  String get dashboardStepOrder;

  /// No description provided for @dashboardFirstRunTitle.
  ///
  /// In en, this message translates to:
  /// **'Your shop is ready'**
  String get dashboardFirstRunTitle;

  /// No description provided for @dashboardFirstRunBody.
  ///
  /// In en, this message translates to:
  /// **'Three steps to your first order. Everything is saved on this phone.'**
  String get dashboardFirstRunBody;

  /// No description provided for @dashboardFirstRunAction.
  ///
  /// In en, this message translates to:
  /// **'Add first customer'**
  String get dashboardFirstRunAction;

  /// No description provided for @dashboardCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get dashboardCalendar;

  /// No description provided for @dashboardBackupTitle.
  ///
  /// In en, this message translates to:
  /// **'Keep your diary safe'**
  String get dashboardBackupTitle;

  /// No description provided for @dashboardBackupNever.
  ///
  /// In en, this message translates to:
  /// **'Everything lives only on this phone. Save a backup file in case the phone is lost or changed.'**
  String get dashboardBackupNever;

  /// No description provided for @dashboardBackupDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Last backup was 1 day ago. Save a fresh copy.} other{Last backup was {days} days ago. Save a fresh copy.}}'**
  String dashboardBackupDays(int days);

  /// No description provided for @dashboardBackupAction.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get dashboardBackupAction;

  /// No description provided for @dashboardOldestWaiting.
  ///
  /// In en, this message translates to:
  /// **'oldest {days}d'**
  String dashboardOldestWaiting(int days);

  /// No description provided for @guideTitle.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get guideTitle;

  /// No description provided for @guideSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get guideSectionTitle;

  /// No description provided for @guideMoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Learn & trends'**
  String get guideMoreTitle;

  /// No description provided for @guideMoreHint.
  ///
  /// In en, this message translates to:
  /// **'Stitching lessons and what\'s in this season'**
  String get guideMoreHint;

  /// No description provided for @guideUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated {date}'**
  String guideUpdated(String date);

  /// No description provided for @guideOffline.
  ///
  /// In en, this message translates to:
  /// **'Works offline · new trends arrive with app updates'**
  String get guideOffline;

  /// No description provided for @guideSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search lessons and trends'**
  String get guideSearchHint;

  /// No description provided for @guideTabLessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons'**
  String get guideTabLessons;

  /// No description provided for @guideTabTrends.
  ///
  /// In en, this message translates to:
  /// **'Trends'**
  String get guideTabTrends;

  /// No description provided for @guideTabSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get guideTabSaved;

  /// No description provided for @guideProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} lessons done'**
  String guideProgress(int done, int total);

  /// No description provided for @guideProgressHint.
  ///
  /// In en, this message translates to:
  /// **'Learn a technique, practise it, then mark it done'**
  String get guideProgressHint;

  /// No description provided for @guideAllCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get guideAllCategories;

  /// No description provided for @guideLevelBeginner.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get guideLevelBeginner;

  /// No description provided for @guideLevelIntermediate.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get guideLevelIntermediate;

  /// No description provided for @guideLevelAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get guideLevelAdvanced;

  /// No description provided for @guideMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String guideMinutes(int count);

  /// No description provided for @guideStepCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 step} other{{count} steps}}'**
  String guideStepCount(int count);

  /// No description provided for @guideTools.
  ///
  /// In en, this message translates to:
  /// **'What you need'**
  String get guideTools;

  /// No description provided for @guideStepsTitle.
  ///
  /// In en, this message translates to:
  /// **'Step by step'**
  String get guideStepsTitle;

  /// No description provided for @guideStepLabel.
  ///
  /// In en, this message translates to:
  /// **'Step {number}'**
  String guideStepLabel(int number);

  /// No description provided for @guideMistakes.
  ///
  /// In en, this message translates to:
  /// **'Common mistakes'**
  String get guideMistakes;

  /// No description provided for @guideProTips.
  ///
  /// In en, this message translates to:
  /// **'Pro tips'**
  String get guideProTips;

  /// No description provided for @guideMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get guideMarkDone;

  /// No description provided for @guideDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get guideDone;

  /// No description provided for @guideDoneUndo.
  ///
  /// In en, this message translates to:
  /// **'Done — tap to undo'**
  String get guideDoneUndo;

  /// No description provided for @guideNextLesson.
  ///
  /// In en, this message translates to:
  /// **'Next lesson'**
  String get guideNextLesson;

  /// No description provided for @guideSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get guideSave;

  /// No description provided for @guideUnsave.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get guideUnsave;

  /// No description provided for @guideAudienceAll.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get guideAudienceAll;

  /// No description provided for @guideAudienceMen.
  ///
  /// In en, this message translates to:
  /// **'Men'**
  String get guideAudienceMen;

  /// No description provided for @guideAudienceWomen.
  ///
  /// In en, this message translates to:
  /// **'Women'**
  String get guideAudienceWomen;

  /// No description provided for @guideAudienceKids.
  ///
  /// In en, this message translates to:
  /// **'Kids'**
  String get guideAudienceKids;

  /// No description provided for @guideHeat1.
  ///
  /// In en, this message translates to:
  /// **'Rising'**
  String get guideHeat1;

  /// No description provided for @guideHeat2.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get guideHeat2;

  /// No description provided for @guideHeat3.
  ///
  /// In en, this message translates to:
  /// **'Very hot'**
  String get guideHeat3;

  /// No description provided for @guideTrendLook.
  ///
  /// In en, this message translates to:
  /// **'The look'**
  String get guideTrendLook;

  /// No description provided for @guideTrendMeasurements.
  ///
  /// In en, this message translates to:
  /// **'Measurements to take'**
  String get guideTrendMeasurements;

  /// No description provided for @guideTrendStitching.
  ///
  /// In en, this message translates to:
  /// **'How to stitch it'**
  String get guideTrendStitching;

  /// No description provided for @guideTrendFabrics.
  ///
  /// In en, this message translates to:
  /// **'Fabrics'**
  String get guideTrendFabrics;

  /// No description provided for @guideTrendColors.
  ///
  /// In en, this message translates to:
  /// **'Colours'**
  String get guideTrendColors;

  /// No description provided for @guideTrendBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business tip'**
  String get guideTrendBusiness;

  /// No description provided for @guideRelatedLessons.
  ///
  /// In en, this message translates to:
  /// **'Related lessons'**
  String get guideRelatedLessons;

  /// No description provided for @guideRelatedHint.
  ///
  /// In en, this message translates to:
  /// **'The base technique behind this look'**
  String get guideRelatedHint;

  /// No description provided for @guideShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get guideShare;

  /// No description provided for @guideShareFooter.
  ///
  /// In en, this message translates to:
  /// **'From {shop}'**
  String guideShareFooter(String shop);

  /// No description provided for @guideEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches'**
  String get guideEmpty;

  /// No description provided for @guideEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Try another word or clear the filter'**
  String get guideEmptyHint;

  /// No description provided for @guideSavedEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet'**
  String get guideSavedEmpty;

  /// No description provided for @guideSavedEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the bookmark on a lesson or trend to keep it here'**
  String get guideSavedEmptyHint;

  /// No description provided for @guideNotFound.
  ///
  /// In en, this message translates to:
  /// **'This guide item is not available'**
  String get guideNotFound;

  /// No description provided for @guideUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The guide could not be loaded'**
  String get guideUnavailable;

  /// No description provided for @guideTipOfDay.
  ///
  /// In en, this message translates to:
  /// **'Tip of the day'**
  String get guideTipOfDay;

  /// No description provided for @guideSeasonTrends.
  ///
  /// In en, this message translates to:
  /// **'Season trends'**
  String get guideSeasonTrends;

  /// No description provided for @guideOpen.
  ///
  /// In en, this message translates to:
  /// **'Open guide'**
  String get guideOpen;

  /// No description provided for @guideFor.
  ///
  /// In en, this message translates to:
  /// **'For'**
  String get guideFor;

  /// No description provided for @guideTrendsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 trend} other{{count} trends}}'**
  String guideTrendsCount(int count);

  /// No description provided for @guideLessonsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 lesson} other{{count} lessons}}'**
  String guideLessonsCount(int count);

  /// No description provided for @guideTabDesigns.
  ///
  /// In en, this message translates to:
  /// **'Designs'**
  String get guideTabDesigns;

  /// No description provided for @guideDesignsHint.
  ///
  /// In en, this message translates to:
  /// **'Classic styles and how to stitch them'**
  String get guideDesignsHint;

  /// No description provided for @guideClassic1.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get guideClassic1;

  /// No description provided for @guideClassic2.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get guideClassic2;

  /// No description provided for @guideClassic3.
  ///
  /// In en, this message translates to:
  /// **'All-time favourite'**
  String get guideClassic3;

  /// No description provided for @guideClassicLabel.
  ///
  /// In en, this message translates to:
  /// **'Classic design'**
  String get guideClassicLabel;

  /// No description provided for @guideDesignsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 design} other{{count} designs}}'**
  String guideDesignsCount(int count);

  /// No description provided for @guideArtCounter.
  ///
  /// In en, this message translates to:
  /// **'{index} / {total}'**
  String guideArtCounter(int index, int total);

  /// No description provided for @guideShowCustomer.
  ///
  /// In en, this message translates to:
  /// **'Show to customer'**
  String get guideShowCustomer;

  /// No description provided for @guideDictionaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Visual dictionary'**
  String get guideDictionaryTitle;

  /// No description provided for @guideDictionaryHint.
  ///
  /// In en, this message translates to:
  /// **'Necklines, collars, sleeves… show customers to choose'**
  String get guideDictionaryHint;

  /// No description provided for @guideDictionaryMatches.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 match} other{{count} matches}}'**
  String guideDictionaryMatches(int count);

  /// No description provided for @guideItemsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 style} other{{count} styles}}'**
  String guideItemsCount(int count);

  /// No description provided for @guideChartsTitle.
  ///
  /// In en, this message translates to:
  /// **'Measuring charts'**
  String get guideChartsTitle;

  /// No description provided for @guideChartsHint.
  ///
  /// In en, this message translates to:
  /// **'Where to place the tape, point by point'**
  String get guideChartsHint;

  /// No description provided for @guidePointsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 point} other{{count} points}}'**
  String guidePointsCount(int count);

  /// No description provided for @guideChartPoints.
  ///
  /// In en, this message translates to:
  /// **'Measuring points'**
  String get guideChartPoints;

  /// No description provided for @measureTitle.
  ///
  /// In en, this message translates to:
  /// **'Measurements'**
  String get measureTitle;

  /// No description provided for @measureSaved.
  ///
  /// In en, this message translates to:
  /// **'Measurements saved'**
  String get measureSaved;

  /// No description provided for @measureSave.
  ///
  /// In en, this message translates to:
  /// **'Save measurements'**
  String get measureSave;

  /// No description provided for @measureHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get measureHistory;

  /// No description provided for @measureMore.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get measureMore;

  /// No description provided for @measureChangeGarment.
  ///
  /// In en, this message translates to:
  /// **'Change garment'**
  String get measureChangeGarment;

  /// No description provided for @measureClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all values'**
  String get measureClearAll;

  /// No description provided for @measureChooseGarmentTitle.
  ///
  /// In en, this message translates to:
  /// **'What are we measuring?'**
  String get measureChooseGarmentTitle;

  /// No description provided for @measureChooseGarmentMessage.
  ///
  /// In en, this message translates to:
  /// **'Pick a garment to see exactly the measurements it needs.'**
  String get measureChooseGarmentMessage;

  /// No description provided for @measureChooseGarment.
  ///
  /// In en, this message translates to:
  /// **'Choose garment'**
  String get measureChooseGarment;

  /// No description provided for @measureChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get measureChange;

  /// No description provided for @measureProgress.
  ///
  /// In en, this message translates to:
  /// **'{filled} of {total} filled'**
  String measureProgress(int filled, int total);

  /// No description provided for @measureLastTaken.
  ///
  /// In en, this message translates to:
  /// **'Last taken {date}'**
  String measureLastTaken(String date);

  /// No description provided for @measureChangedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 value changed} other{{count} values changed}}'**
  String measureChangedCount(int count);

  /// No description provided for @measureCopyPrevious.
  ///
  /// In en, this message translates to:
  /// **'Copy last'**
  String get measureCopyPrevious;

  /// No description provided for @measureLast.
  ///
  /// In en, this message translates to:
  /// **'Last {value}'**
  String measureLast(String value);

  /// No description provided for @measureTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Too large (max {max})'**
  String measureTooLarge(String max);

  /// No description provided for @measureNeedOne.
  ///
  /// In en, this message translates to:
  /// **'Enter at least one measurement.'**
  String get measureNeedOne;

  /// No description provided for @measureNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Posture, left/right difference, fitting notes…'**
  String get measureNotesHint;

  /// No description provided for @measureFit.
  ///
  /// In en, this message translates to:
  /// **'Fit'**
  String get measureFit;

  /// No description provided for @measureStepDown.
  ///
  /// In en, this message translates to:
  /// **'Minus one'**
  String get measureStepDown;

  /// No description provided for @measureStepUp.
  ///
  /// In en, this message translates to:
  /// **'Plus one'**
  String get measureStepUp;

  /// No description provided for @measureSetFraction.
  ///
  /// In en, this message translates to:
  /// **'Set fraction {fraction}'**
  String measureSetFraction(String fraction);

  /// No description provided for @measureNewVersion.
  ///
  /// In en, this message translates to:
  /// **'New measurements'**
  String get measureNewVersion;

  /// No description provided for @measureHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No measurements saved for this garment.'**
  String get measureHistoryEmpty;

  /// No description provided for @measureCompareHint.
  ///
  /// In en, this message translates to:
  /// **'Tap two versions to compare them.'**
  String get measureCompareHint;

  /// No description provided for @measureVersions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 version} other{{count} versions}}'**
  String measureVersions(int count);

  /// No description provided for @measureCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get measureCompare;

  /// No description provided for @measureNoChanges.
  ///
  /// In en, this message translates to:
  /// **'No changes'**
  String get measureNoChanges;

  /// No description provided for @measureCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get measureCurrent;

  /// No description provided for @measureFieldCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 measurement} other{{count} measurements}}'**
  String measureFieldCount(int count);

  /// No description provided for @measureSelectToCompare.
  ///
  /// In en, this message translates to:
  /// **'Select to compare'**
  String get measureSelectToCompare;

  /// No description provided for @measureStartFromThis.
  ///
  /// In en, this message translates to:
  /// **'Start new from this'**
  String get measureStartFromThis;

  /// No description provided for @measureDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this version?'**
  String get measureDeleteTitle;

  /// No description provided for @measureDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Orders already booked keep their own copy of these sizes.'**
  String get measureDeleteMessage;

  /// No description provided for @measureShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Share measurements'**
  String get measureShareTitle;

  /// No description provided for @measureShareWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Send on WhatsApp'**
  String get measureShareWhatsApp;

  /// No description provided for @measureShareWhatsAppHint.
  ///
  /// In en, this message translates to:
  /// **'Opens a chat with the customer, ready to send'**
  String get measureShareWhatsAppHint;

  /// No description provided for @measureShareCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy as text'**
  String get measureShareCopy;

  /// No description provided for @measureSharePdf.
  ///
  /// In en, this message translates to:
  /// **'Share as PDF'**
  String get measureSharePdf;

  /// No description provided for @measureCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get measureCopied;

  /// No description provided for @measurePrintOn.
  ///
  /// In en, this message translates to:
  /// **'Print on'**
  String get measurePrintOn;

  /// No description provided for @measurePaperA4.
  ///
  /// In en, this message translates to:
  /// **'A4'**
  String get measurePaperA4;

  /// No description provided for @measurePaperA5.
  ///
  /// In en, this message translates to:
  /// **'A5'**
  String get measurePaperA5;

  /// No description provided for @measurePaperThermal.
  ///
  /// In en, this message translates to:
  /// **'Thermal 80 mm'**
  String get measurePaperThermal;

  /// No description provided for @measureShareHeading.
  ///
  /// In en, this message translates to:
  /// **'{garment} measurements'**
  String measureShareHeading(String garment);

  /// No description provided for @measureSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Measurements'**
  String get measureSheetTitle;

  /// No description provided for @measureSheetCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get measureSheetCustomer;

  /// No description provided for @measureSheetPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get measureSheetPhone;

  /// No description provided for @measureSheetGarment.
  ///
  /// In en, this message translates to:
  /// **'Garment'**
  String get measureSheetGarment;

  /// No description provided for @measureField.
  ///
  /// In en, this message translates to:
  /// **'Measurement'**
  String get measureField;

  /// No description provided for @measureValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get measureValue;

  /// No description provided for @measurePrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get measurePrevious;

  /// No description provided for @measureFitHint.
  ///
  /// In en, this message translates to:
  /// **'How the customer likes it to sit'**
  String get measureFitHint;

  /// No description provided for @measureRegionCount.
  ///
  /// In en, this message translates to:
  /// **'{filled} of {total}'**
  String measureRegionCount(int filled, int total);

  /// No description provided for @onboardingDiaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Your tailor diary, digital'**
  String get onboardingDiaryTitle;

  /// No description provided for @onboardingDiaryBody.
  ///
  /// In en, this message translates to:
  /// **'Customers, measurements, orders and payments in one place — find any customer\'s size in seconds.'**
  String get onboardingDiaryBody;

  /// No description provided for @onboardingGarmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Every garment, every style'**
  String get onboardingGarmentsTitle;

  /// No description provided for @onboardingGarmentsBody.
  ///
  /// In en, this message translates to:
  /// **'Shalwar kameez, kurta, sherwani, suits, shirts, trousers, abaya, lehenga, school and office uniforms — or add your own.'**
  String get onboardingGarmentsBody;

  /// No description provided for @onboardingOfflineTitle.
  ///
  /// In en, this message translates to:
  /// **'Private and offline'**
  String get onboardingOfflineTitle;

  /// No description provided for @onboardingOfflineBody.
  ///
  /// In en, this message translates to:
  /// **'No account, no internet needed. Your data stays on this phone; back it up to a file whenever you like.'**
  String get onboardingOfflineBody;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Shop setup'**
  String get setupTitle;

  /// No description provided for @setupHeadline.
  ///
  /// In en, this message translates to:
  /// **'Tell us about your shop'**
  String get setupHeadline;

  /// No description provided for @setupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'This appears on invoices and messages. You can change it later.'**
  String get setupSubtitle;

  /// No description provided for @setupGuestNote.
  ///
  /// In en, this message translates to:
  /// **'No sign-up needed. Everything stays on your phone.'**
  String get setupGuestNote;

  /// No description provided for @setupShopSection.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get setupShopSection;

  /// No description provided for @setupShopName.
  ///
  /// In en, this message translates to:
  /// **'Shop name'**
  String get setupShopName;

  /// No description provided for @setupShopNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Royal Tailors'**
  String get setupShopNameHint;

  /// No description provided for @setupNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter the shop name'**
  String get setupNameRequired;

  /// No description provided for @setupOwnerName.
  ///
  /// In en, this message translates to:
  /// **'Owner name'**
  String get setupOwnerName;

  /// No description provided for @setupContactSection.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get setupContactSection;

  /// No description provided for @setupPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get setupPhone;

  /// No description provided for @setupWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get setupWhatsApp;

  /// No description provided for @setupPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'This number doesn\'t look right'**
  String get setupPhoneInvalid;

  /// No description provided for @setupAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get setupAddress;

  /// No description provided for @setupRegionSection.
  ///
  /// In en, this message translates to:
  /// **'Country and units'**
  String get setupRegionSection;

  /// No description provided for @setupCountrySearch.
  ///
  /// In en, this message translates to:
  /// **'Search country or currency'**
  String get setupCountrySearch;

  /// No description provided for @setupUnit.
  ///
  /// In en, this message translates to:
  /// **'Measure in'**
  String get setupUnit;

  /// No description provided for @setupSubmit.
  ///
  /// In en, this message translates to:
  /// **'Open my shop'**
  String get setupSubmit;

  /// No description provided for @setupShopSectionHint.
  ///
  /// In en, this message translates to:
  /// **'Printed on your invoices'**
  String get setupShopSectionHint;

  /// No description provided for @setupContactSectionHint.
  ///
  /// In en, this message translates to:
  /// **'So customers can reach you'**
  String get setupContactSectionHint;

  /// No description provided for @setupRegionSectionHint.
  ///
  /// In en, this message translates to:
  /// **'Money and measurement format'**
  String get setupRegionSectionHint;

  /// No description provided for @setupCountry.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get setupCountry;

  /// No description provided for @ordersTitle.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get ordersTitle;

  /// No description provided for @ordersSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search name, phone or order no.'**
  String get ordersSearchHint;

  /// No description provided for @ordersFilterActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get ordersFilterActive;

  /// No description provided for @ordersFilterReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get ordersFilterReady;

  /// No description provided for @ordersFilterOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get ordersFilterOverdue;

  /// No description provided for @ordersFilterDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get ordersFilterDelivered;

  /// No description provided for @ordersFilterCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get ordersFilterCancelled;

  /// No description provided for @ordersFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get ordersFilterAll;

  /// No description provided for @ordersNoResults.
  ///
  /// In en, this message translates to:
  /// **'No orders match'**
  String get ordersNoResults;

  /// No description provided for @ordersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get ordersEmptyTitle;

  /// No description provided for @ordersEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Book your first order — customer, pieces, due date, done.'**
  String get ordersEmptyMessage;

  /// No description provided for @orderNew.
  ///
  /// In en, this message translates to:
  /// **'New order'**
  String get orderNew;

  /// No description provided for @orderEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit order'**
  String get orderEdit;

  /// No description provided for @orderBook.
  ///
  /// In en, this message translates to:
  /// **'Book order'**
  String get orderBook;

  /// No description provided for @orderBooked.
  ///
  /// In en, this message translates to:
  /// **'Order booked'**
  String get orderBooked;

  /// No description provided for @orderUpdated.
  ///
  /// In en, this message translates to:
  /// **'Order updated'**
  String get orderUpdated;

  /// No description provided for @orderStepCustomer.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get orderStepCustomer;

  /// No description provided for @orderStepPieces.
  ///
  /// In en, this message translates to:
  /// **'Pieces'**
  String get orderStepPieces;

  /// No description provided for @orderStepDates.
  ///
  /// In en, this message translates to:
  /// **'Dates'**
  String get orderStepDates;

  /// No description provided for @orderStepPayment.
  ///
  /// In en, this message translates to:
  /// **'Price & payment'**
  String get orderStepPayment;

  /// No description provided for @orderPickCustomer.
  ///
  /// In en, this message translates to:
  /// **'Choose customer'**
  String get orderPickCustomer;

  /// No description provided for @orderPickCustomerHint.
  ///
  /// In en, this message translates to:
  /// **'Search your book or add a new one'**
  String get orderPickCustomerHint;

  /// No description provided for @orderCustomerRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a customer first'**
  String get orderCustomerRequired;

  /// No description provided for @orderSearchCustomer.
  ///
  /// In en, this message translates to:
  /// **'Name, phone or code'**
  String get orderSearchCustomer;

  /// No description provided for @orderNoCustomerFound.
  ///
  /// In en, this message translates to:
  /// **'No customer found'**
  String get orderNoCustomerFound;

  /// No description provided for @orderQuickAddCustomer.
  ///
  /// In en, this message translates to:
  /// **'New customer'**
  String get orderQuickAddCustomer;

  /// No description provided for @orderCustomerName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get orderCustomerName;

  /// No description provided for @orderCustomerNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get orderCustomerNameRequired;

  /// No description provided for @orderCustomerPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get orderCustomerPhone;

  /// No description provided for @orderCustomerPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the phone number'**
  String get orderCustomerPhoneInvalid;

  /// No description provided for @orderChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get orderChange;

  /// No description provided for @orderAddFirstPiece.
  ///
  /// In en, this message translates to:
  /// **'Add a piece (suit, shirt, pant…)'**
  String get orderAddFirstPiece;

  /// No description provided for @orderAddPiece.
  ///
  /// In en, this message translates to:
  /// **'Add another piece'**
  String get orderAddPiece;

  /// No description provided for @orderItemsRequired.
  ///
  /// In en, this message translates to:
  /// **'Add at least one piece'**
  String get orderItemsRequired;

  /// No description provided for @orderRemovePiece.
  ///
  /// In en, this message translates to:
  /// **'Remove piece'**
  String get orderRemovePiece;

  /// No description provided for @orderPieceSizesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No sizes yet} =1{1 size} other{{count} sizes}}'**
  String orderPieceSizesCount(int count);

  /// No description provided for @orderPieceStylesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 design choice} other{{count} design choices}}'**
  String orderPieceStylesCount(int count);

  /// No description provided for @orderPiecePrice.
  ///
  /// In en, this message translates to:
  /// **'Price per piece'**
  String get orderPiecePrice;

  /// No description provided for @orderQty.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get orderQty;

  /// No description provided for @orderQtyLess.
  ///
  /// In en, this message translates to:
  /// **'One less'**
  String get orderQtyLess;

  /// No description provided for @orderQtyMore.
  ///
  /// In en, this message translates to:
  /// **'One more'**
  String get orderQtyMore;

  /// No description provided for @orderPieceMeasurements.
  ///
  /// In en, this message translates to:
  /// **'Measurements'**
  String get orderPieceMeasurements;

  /// No description provided for @orderPieceTakeNew.
  ///
  /// In en, this message translates to:
  /// **'Take new'**
  String get orderPieceTakeNew;

  /// No description provided for @orderPieceMeasuredOn.
  ///
  /// In en, this message translates to:
  /// **'From measurements of {date}'**
  String orderPieceMeasuredOn(String date);

  /// No description provided for @orderPieceDesign.
  ///
  /// In en, this message translates to:
  /// **'Design'**
  String get orderPieceDesign;

  /// No description provided for @orderPieceFabric.
  ///
  /// In en, this message translates to:
  /// **'Fabric'**
  String get orderPieceFabric;

  /// No description provided for @orderPieceFabricNotes.
  ///
  /// In en, this message translates to:
  /// **'Fabric details'**
  String get orderPieceFabricNotes;

  /// No description provided for @orderPieceFabricHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 4.5 m white wash-n-wear'**
  String get orderPieceFabricHint;

  /// No description provided for @orderPieceNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes for the cutter'**
  String get orderPieceNotes;

  /// No description provided for @orderPieceNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Anything special about this piece'**
  String get orderPieceNotesHint;

  /// No description provided for @orderPieceSave.
  ///
  /// In en, this message translates to:
  /// **'Save piece'**
  String get orderPieceSave;

  /// No description provided for @orderDueDate.
  ///
  /// In en, this message translates to:
  /// **'Delivery date'**
  String get orderDueDate;

  /// No description provided for @orderDueInDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day} other{{days} days}}'**
  String orderDueInDays(int days);

  /// No description provided for @orderDueBeforeBooking.
  ///
  /// In en, this message translates to:
  /// **'Delivery can\'t be before booking'**
  String get orderDueBeforeBooking;

  /// No description provided for @orderTrialDate.
  ///
  /// In en, this message translates to:
  /// **'Trial / fitting'**
  String get orderTrialDate;

  /// No description provided for @orderTrialNone.
  ///
  /// In en, this message translates to:
  /// **'No trial'**
  String get orderTrialNone;

  /// No description provided for @orderBookedOn.
  ///
  /// In en, this message translates to:
  /// **'Booked on'**
  String get orderBookedOn;

  /// No description provided for @orderExpress.
  ///
  /// In en, this message translates to:
  /// **'Express'**
  String get orderExpress;

  /// No description provided for @orderExpressHint.
  ///
  /// In en, this message translates to:
  /// **'Rush job, ahead of the queue'**
  String get orderExpressHint;

  /// No description provided for @orderSurcharge.
  ///
  /// In en, this message translates to:
  /// **'Express charge'**
  String get orderSurcharge;

  /// No description provided for @orderDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get orderDiscount;

  /// No description provided for @orderTax.
  ///
  /// In en, this message translates to:
  /// **'Tax'**
  String get orderTax;

  /// No description provided for @orderTaxLine.
  ///
  /// In en, this message translates to:
  /// **'Tax ({percent}%)'**
  String orderTaxLine(String percent);

  /// No description provided for @orderSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get orderSubtotal;

  /// No description provided for @orderAdvance.
  ///
  /// In en, this message translates to:
  /// **'Advance received'**
  String get orderAdvance;

  /// No description provided for @orderAdvanceHint.
  ///
  /// In en, this message translates to:
  /// **'Recorded as the first payment'**
  String get orderAdvanceHint;

  /// No description provided for @orderAmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Discount is more than the total'**
  String get orderAmountInvalid;

  /// No description provided for @orderNotes.
  ///
  /// In en, this message translates to:
  /// **'Order notes'**
  String get orderNotes;

  /// No description provided for @orderNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Visible on the invoice'**
  String get orderNotesHint;

  /// No description provided for @orderPaidInFull.
  ///
  /// In en, this message translates to:
  /// **'Paid in full'**
  String get orderPaidInFull;

  /// No description provided for @orderProduction.
  ///
  /// In en, this message translates to:
  /// **'Pieces & progress'**
  String get orderProduction;

  /// No description provided for @orderMoney.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get orderMoney;

  /// No description provided for @orderPayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get orderPayments;

  /// No description provided for @orderDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Repeat order'**
  String get orderDuplicate;

  /// No description provided for @orderCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel order'**
  String get orderCancel;

  /// No description provided for @orderCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this order?'**
  String get orderCancelTitle;

  /// No description provided for @orderCancelMessage.
  ///
  /// In en, this message translates to:
  /// **'It leaves the workshop. Payments stay recorded.'**
  String get orderCancelMessage;

  /// No description provided for @orderCancelledMessage.
  ///
  /// In en, this message translates to:
  /// **'Order cancelled'**
  String get orderCancelledMessage;

  /// No description provided for @orderDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this order?'**
  String get orderDeleteTitle;

  /// No description provided for @orderDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'The order and its payments are removed for good.'**
  String get orderDeleteMessage;

  /// No description provided for @orderDeleted.
  ///
  /// In en, this message translates to:
  /// **'Order deleted'**
  String get orderDeleted;

  /// No description provided for @orderMarkDelivered.
  ///
  /// In en, this message translates to:
  /// **'Mark delivered'**
  String get orderMarkDelivered;

  /// No description provided for @orderMarkedDelivered.
  ///
  /// In en, this message translates to:
  /// **'Delivered — thank you!'**
  String get orderMarkedDelivered;

  /// No description provided for @orderDeliverWithBalanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Balance still due'**
  String get orderDeliverWithBalanceTitle;

  /// No description provided for @orderDeliverWithBalanceMessage.
  ///
  /// In en, this message translates to:
  /// **'{balance} is unpaid. Deliver anyway?'**
  String orderDeliverWithBalanceMessage(String balance);

  /// No description provided for @orderReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Delivery tomorrow · {number}'**
  String orderReminderTitle(String number);

  /// No description provided for @orderReminderBody.
  ///
  /// In en, this message translates to:
  /// **'{name} — {pieces}'**
  String orderReminderBody(String name, String pieces);

  /// No description provided for @orderReminderAskTitle.
  ///
  /// In en, this message translates to:
  /// **'Delivery reminders'**
  String get orderReminderAskTitle;

  /// No description provided for @orderReminderAskMessage.
  ///
  /// In en, this message translates to:
  /// **'Get a reminder the day before each delivery, so no order is late. Allow notifications?'**
  String get orderReminderAskMessage;

  /// No description provided for @orderMsgTitle.
  ///
  /// In en, this message translates to:
  /// **'Send on WhatsApp'**
  String get orderMsgTitle;

  /// No description provided for @orderMsgConfirmLabel.
  ///
  /// In en, this message translates to:
  /// **'Order confirmation'**
  String get orderMsgConfirmLabel;

  /// No description provided for @orderMsgReadyLabel.
  ///
  /// In en, this message translates to:
  /// **'Ready for pickup'**
  String get orderMsgReadyLabel;

  /// No description provided for @orderMsgPaymentLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment reminder'**
  String get orderMsgPaymentLabel;

  /// No description provided for @orderMsgThanksLabel.
  ///
  /// In en, this message translates to:
  /// **'Thank you'**
  String get orderMsgThanksLabel;

  /// No description provided for @orderMsgConfirm.
  ///
  /// In en, this message translates to:
  /// **'Assalam o Alaikum {name},\nYour order {number} at {shop} is booked.\n{pieces} · Total {total}\nPaid {paid} · Balance {balance}\nDelivery: {due}'**
  String orderMsgConfirm(
    String name,
    String number,
    String shop,
    String pieces,
    String total,
    String paid,
    String balance,
    String due,
  );

  /// No description provided for @orderMsgReady.
  ///
  /// In en, this message translates to:
  /// **'Assalam o Alaikum {name},\nGood news! Your order {number} is ready at {shop}.'**
  String orderMsgReady(String name, String number, String shop);

  /// No description provided for @orderMsgBalanceLine.
  ///
  /// In en, this message translates to:
  /// **'Balance due: {balance}'**
  String orderMsgBalanceLine(String balance);

  /// No description provided for @orderMsgPayment.
  ///
  /// In en, this message translates to:
  /// **'Assalam o Alaikum {name},\nA gentle reminder: {balance} is due on order {number}.\n— {shop}'**
  String orderMsgPayment(
    String name,
    String balance,
    String number,
    String shop,
  );

  /// No description provided for @orderMsgThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you {name} for choosing {shop}! We hope you love order {number}.'**
  String orderMsgThanks(String name, String shop, String number);

  /// No description provided for @paymentReceive.
  ///
  /// In en, this message translates to:
  /// **'Receive'**
  String get paymentReceive;

  /// No description provided for @paymentReceiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Receive payment'**
  String get paymentReceiveTitle;

  /// No description provided for @paymentRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get paymentRefund;

  /// No description provided for @paymentRefundTitle.
  ///
  /// In en, this message translates to:
  /// **'Give a refund'**
  String get paymentRefundTitle;

  /// No description provided for @paymentBalanceHint.
  ///
  /// In en, this message translates to:
  /// **'Balance due {balance}'**
  String paymentBalanceHint(String balance);

  /// No description provided for @paymentAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get paymentAmount;

  /// No description provided for @paymentAmountRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount'**
  String get paymentAmountRequired;

  /// No description provided for @paymentFull.
  ///
  /// In en, this message translates to:
  /// **'Full balance'**
  String get paymentFull;

  /// No description provided for @paymentHalf.
  ///
  /// In en, this message translates to:
  /// **'Half'**
  String get paymentHalf;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Paid by'**
  String get paymentMethod;

  /// No description provided for @paymentNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get paymentNote;

  /// No description provided for @paymentSave.
  ///
  /// In en, this message translates to:
  /// **'Save payment'**
  String get paymentSave;

  /// No description provided for @paymentRefundSave.
  ///
  /// In en, this message translates to:
  /// **'Save refund'**
  String get paymentRefundSave;

  /// No description provided for @paymentSaved.
  ///
  /// In en, this message translates to:
  /// **'Payment saved'**
  String get paymentSaved;

  /// No description provided for @paymentDeleted.
  ///
  /// In en, this message translates to:
  /// **'Payment removed'**
  String get paymentDeleted;

  /// No description provided for @paymentDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this payment?'**
  String get paymentDeleteTitle;

  /// No description provided for @paymentDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'{amount} will be taken off this order.'**
  String paymentDeleteMessage(String amount);

  /// No description provided for @invoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get invoiceTitle;

  /// No description provided for @invoiceShare.
  ///
  /// In en, this message translates to:
  /// **'Share PDF'**
  String get invoiceShare;

  /// No description provided for @invoiceShareHint.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp, email or save'**
  String get invoiceShareHint;

  /// No description provided for @invoicePrintA4.
  ///
  /// In en, this message translates to:
  /// **'Print A4'**
  String get invoicePrintA4;

  /// No description provided for @invoicePrintA5.
  ///
  /// In en, this message translates to:
  /// **'Print A5'**
  String get invoicePrintA5;

  /// No description provided for @invoicePrintThermal.
  ///
  /// In en, this message translates to:
  /// **'Print receipt (80 mm)'**
  String get invoicePrintThermal;

  /// No description provided for @invoiceFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the invoice'**
  String get invoiceFailed;

  /// No description provided for @invoiceBillTo.
  ///
  /// In en, this message translates to:
  /// **'Bill to'**
  String get invoiceBillTo;

  /// No description provided for @invoiceBooked.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get invoiceBooked;

  /// No description provided for @invoiceTrial.
  ///
  /// In en, this message translates to:
  /// **'Trial'**
  String get invoiceTrial;

  /// No description provided for @invoiceDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get invoiceDelivery;

  /// No description provided for @invoiceItem.
  ///
  /// In en, this message translates to:
  /// **'Item'**
  String get invoiceItem;

  /// No description provided for @invoiceQty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get invoiceQty;

  /// No description provided for @invoiceRate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get invoiceRate;

  /// No description provided for @invoiceAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get invoiceAmount;

  /// No description provided for @invoicePayments.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get invoicePayments;

  /// No description provided for @invoiceTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get invoiceTerms;

  /// No description provided for @invoiceThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your order!'**
  String get invoiceThanks;

  /// No description provided for @invoiceToken.
  ///
  /// In en, this message translates to:
  /// **'Pickup token'**
  String get invoiceToken;

  /// No description provided for @ordersFilterDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get ordersFilterDueToday;

  /// No description provided for @ordersSummary.
  ///
  /// In en, this message translates to:
  /// **'{open, plural, =0{No open orders} =1{1 open} other{{open} open}}'**
  String ordersSummary(int open);

  /// No description provided for @ordersSummaryCollect.
  ///
  /// In en, this message translates to:
  /// **'{open, plural, =1{1 open} other{{open} open}} · {amount} to collect'**
  String ordersSummaryCollect(int open, String amount);

  /// No description provided for @ordersCalendarTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delivery calendar'**
  String get ordersCalendarTooltip;

  /// No description provided for @orderMsgStatus.
  ///
  /// In en, this message translates to:
  /// **'Assalam o Alaikum {name},\nYour order {number} at {shop} is now: {status}.\nDelivery: {due}'**
  String orderMsgStatus(
    String name,
    String number,
    String shop,
    String status,
    String due,
  );

  /// No description provided for @orderQuickWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Message on WhatsApp'**
  String get orderQuickWhatsApp;

  /// No description provided for @orderSwipeAdvance.
  ///
  /// In en, this message translates to:
  /// **'Next stage'**
  String get orderSwipeAdvance;

  /// No description provided for @orderSwipeDeliver.
  ///
  /// In en, this message translates to:
  /// **'Hand over'**
  String get orderSwipeDeliver;

  /// No description provided for @orderSwipeWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get orderSwipeWhatsApp;

  /// No description provided for @orderAdvancedMessage.
  ///
  /// In en, this message translates to:
  /// **'{number} moved to the next stage'**
  String orderAdvancedMessage(String number);

  /// No description provided for @orderDeliveredMessage.
  ///
  /// In en, this message translates to:
  /// **'{number} handed over'**
  String orderDeliveredMessage(String number);

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Delivery calendar'**
  String get calendarTitle;

  /// No description provided for @calendarPrevMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get calendarPrevMonth;

  /// No description provided for @calendarNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get calendarNextMonth;

  /// No description provided for @calendarNothingDue.
  ///
  /// In en, this message translates to:
  /// **'Nothing due this day'**
  String get calendarNothingDue;

  /// No description provided for @calendarDayOrders.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 order due} other{{count} orders due}}'**
  String calendarDayOrders(int count);

  /// No description provided for @calendarBusyDay.
  ///
  /// In en, this message translates to:
  /// **'Busy day · {pieces} pieces due'**
  String calendarBusyDay(int pieces);

  /// No description provided for @calendarLegendLate.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get calendarLegendLate;

  /// No description provided for @calendarLegendBusy.
  ///
  /// In en, this message translates to:
  /// **'Busy day'**
  String get calendarLegendBusy;

  /// No description provided for @orderEditorDayLoad.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No other orders due that day} =1{1 order already due that day} other{{count} orders already due that day}}'**
  String orderEditorDayLoad(int count);

  /// No description provided for @orderWaitingDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Ready today} =1{Waiting 1 day} other{Waiting {days} days}}'**
  String orderWaitingDays(int days);

  /// No description provided for @orderRackLabel.
  ///
  /// In en, this message translates to:
  /// **'Rack {rack}'**
  String orderRackLabel(String rack);

  /// No description provided for @ordersWaitingBanner.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 order waiting to be collected} other{{count} orders waiting to be collected}}'**
  String ordersWaitingBanner(int count);

  /// No description provided for @ordersWaitingBannerHint.
  ///
  /// In en, this message translates to:
  /// **'Ready for {days}+ days. Uncollected clothes keep your money stuck.'**
  String ordersWaitingBannerHint(int days);

  /// No description provided for @ordersWaitingBannerAction.
  ///
  /// In en, this message translates to:
  /// **'Send reminders'**
  String get ordersWaitingBannerAction;

  /// No description provided for @ordersWaitingSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Waiting to be collected'**
  String get ordersWaitingSheetTitle;

  /// No description provided for @ordersWaitingSheetHint.
  ///
  /// In en, this message translates to:
  /// **'Each button opens WhatsApp with a polite pickup reminder. You tap send.'**
  String get ordersWaitingSheetHint;

  /// No description provided for @orderRemind.
  ///
  /// In en, this message translates to:
  /// **'Remind'**
  String get orderRemind;

  /// No description provided for @orderReminded.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get orderReminded;

  /// No description provided for @orderMsgPickup.
  ///
  /// In en, this message translates to:
  /// **'Assalam o Alaikum {name},\nA gentle reminder: your order {number} has been ready at {shop} for {days} days. Please collect it at your convenience.'**
  String orderMsgPickup(String name, String number, String shop, int days);

  /// No description provided for @orderSetRack.
  ///
  /// In en, this message translates to:
  /// **'Set rack'**
  String get orderSetRack;

  /// No description provided for @orderRackTitle.
  ///
  /// In en, this message translates to:
  /// **'Rack / shelf'**
  String get orderRackTitle;

  /// No description provided for @orderRackHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. B-12'**
  String get orderRackHint;

  /// No description provided for @orderRackHelp.
  ///
  /// In en, this message translates to:
  /// **'Where the finished clothes are kept, so anyone can find them at pickup.'**
  String get orderRackHelp;

  /// No description provided for @orderRackRecent.
  ///
  /// In en, this message translates to:
  /// **'Recently used'**
  String get orderRackRecent;

  /// No description provided for @orderRackClear.
  ///
  /// In en, this message translates to:
  /// **'Clear rack'**
  String get orderRackClear;

  /// No description provided for @orderRackSaved.
  ///
  /// In en, this message translates to:
  /// **'Rack saved'**
  String get orderRackSaved;

  /// No description provided for @orderKarigar.
  ///
  /// In en, this message translates to:
  /// **'Karigar: {name}'**
  String orderKarigar(String name);

  /// No description provided for @orderExpressAuto.
  ///
  /// In en, this message translates to:
  /// **'Express +{percent}%'**
  String orderExpressAuto(int percent);

  /// No description provided for @orderExpressAutoHint.
  ///
  /// In en, this message translates to:
  /// **'Express charge added automatically. Edit it if needed.'**
  String get orderExpressAutoHint;

  /// No description provided for @orderStepCustomerHint.
  ///
  /// In en, this message translates to:
  /// **'Who is this order for?'**
  String get orderStepCustomerHint;

  /// No description provided for @orderStepPiecesHint.
  ///
  /// In en, this message translates to:
  /// **'Each piece keeps its own sizes and style'**
  String get orderStepPiecesHint;

  /// No description provided for @orderStepDatesHint.
  ///
  /// In en, this message translates to:
  /// **'Promised delivery, fitting and rush'**
  String get orderStepDatesHint;

  /// No description provided for @orderStepPaymentHint.
  ///
  /// In en, this message translates to:
  /// **'Discount, advance and a note for the bill'**
  String get orderStepPaymentHint;

  /// No description provided for @orderBillSummary.
  ///
  /// In en, this message translates to:
  /// **'Bill summary'**
  String get orderBillSummary;

  /// No description provided for @orderDueQuick.
  ///
  /// In en, this message translates to:
  /// **'Ready in'**
  String get orderDueQuick;

  /// No description provided for @orderPiecePriceSection.
  ///
  /// In en, this message translates to:
  /// **'Price & quantity'**
  String get orderPiecePriceSection;

  /// No description provided for @workersTitle.
  ///
  /// In en, this message translates to:
  /// **'Karigars'**
  String get workersTitle;

  /// No description provided for @workersSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get workersSectionTitle;

  /// No description provided for @workersMoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Karigars & wages'**
  String get workersMoreTitle;

  /// No description provided for @workersMoreHint.
  ///
  /// In en, this message translates to:
  /// **'Piece rates, advances and pay slips'**
  String get workersMoreHint;

  /// No description provided for @workersAdd.
  ///
  /// In en, this message translates to:
  /// **'Add karigar'**
  String get workersAdd;

  /// No description provided for @workersTotalPayable.
  ///
  /// In en, this message translates to:
  /// **'Total to pay'**
  String get workersTotalPayable;

  /// No description provided for @workersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No karigars} =1{1 karigar} other{{count} karigars}}'**
  String workersCount(int count);

  /// No description provided for @workersAdvanceOut.
  ///
  /// In en, this message translates to:
  /// **'{amount} out as advance'**
  String workersAdvanceOut(String amount);

  /// No description provided for @workersEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay karigars by the piece'**
  String get workersEmptyTitle;

  /// No description provided for @workersEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add your karigars with a rate for each garment. Assign pieces on the workshop board — every stitched piece adds to their wages and advances are subtracted for you.'**
  String get workersEmptyMessage;

  /// No description provided for @workerToPay.
  ///
  /// In en, this message translates to:
  /// **'{amount} to pay'**
  String workerToPay(String amount);

  /// No description provided for @workerAdvanceBalance.
  ///
  /// In en, this message translates to:
  /// **'Advance {amount}'**
  String workerAdvanceBalance(String amount);

  /// No description provided for @workerSettled.
  ///
  /// In en, this message translates to:
  /// **'Settled'**
  String get workerSettled;

  /// No description provided for @workerInHandCount.
  ///
  /// In en, this message translates to:
  /// **'{count} in hand'**
  String workerInHandCount(int count);

  /// No description provided for @workerDoneCount.
  ///
  /// In en, this message translates to:
  /// **'{count} done'**
  String workerDoneCount(int count);

  /// No description provided for @workerInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get workerInactive;

  /// No description provided for @workerNew.
  ///
  /// In en, this message translates to:
  /// **'New karigar'**
  String get workerNew;

  /// No description provided for @workerEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit karigar'**
  String get workerEdit;

  /// No description provided for @workerName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get workerName;

  /// No description provided for @workerNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the karigar\'s name'**
  String get workerNameRequired;

  /// No description provided for @workerPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get workerPhone;

  /// No description provided for @workerSkill.
  ///
  /// In en, this message translates to:
  /// **'Skill'**
  String get workerSkill;

  /// No description provided for @workerSkillHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Shalwar kameez, waistcoat'**
  String get workerSkillHint;

  /// No description provided for @workerActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get workerActive;

  /// No description provided for @workerActiveHint.
  ///
  /// In en, this message translates to:
  /// **'Inactive karigars are not offered when assigning work'**
  String get workerActiveHint;

  /// No description provided for @workerNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get workerNotes;

  /// No description provided for @workerDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get workerDetailsTitle;

  /// No description provided for @workerRatesTitle.
  ///
  /// In en, this message translates to:
  /// **'Rates per piece'**
  String get workerRatesTitle;

  /// No description provided for @workerRatesHint.
  ///
  /// In en, this message translates to:
  /// **'Filled in when you assign a piece. Leave blank for garments they don\'t make.'**
  String get workerRatesHint;

  /// No description provided for @workerRateInvalid.
  ///
  /// In en, this message translates to:
  /// **'Rates can\'t be negative'**
  String get workerRateInvalid;

  /// No description provided for @workerSaved.
  ///
  /// In en, this message translates to:
  /// **'Karigar saved'**
  String get workerSaved;

  /// No description provided for @workerDeleted.
  ///
  /// In en, this message translates to:
  /// **'Karigar removed'**
  String get workerDeleted;

  /// No description provided for @workerDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove this karigar?'**
  String get workerDeleteTitle;

  /// No description provided for @workerDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Pieces they haven\'t stitched yet become unassigned.'**
  String get workerDeleteMessage;

  /// No description provided for @workerBalanceOwed.
  ///
  /// In en, this message translates to:
  /// **'You owe'**
  String get workerBalanceOwed;

  /// No description provided for @workerBalanceAdvance.
  ///
  /// In en, this message translates to:
  /// **'Paid in advance'**
  String get workerBalanceAdvance;

  /// No description provided for @workerBalanceSettled.
  ///
  /// In en, this message translates to:
  /// **'All settled'**
  String get workerBalanceSettled;

  /// No description provided for @workerPeriodThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get workerPeriodThisWeek;

  /// No description provided for @workerPeriodLastWeek.
  ///
  /// In en, this message translates to:
  /// **'Last week'**
  String get workerPeriodLastWeek;

  /// No description provided for @workerPeriodThisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get workerPeriodThisMonth;

  /// No description provided for @workerPeriodAll.
  ///
  /// In en, this message translates to:
  /// **'All time'**
  String get workerPeriodAll;

  /// No description provided for @workerSummaryPieces.
  ///
  /// In en, this message translates to:
  /// **'Pieces stitched'**
  String get workerSummaryPieces;

  /// No description provided for @workerSummaryEarned.
  ///
  /// In en, this message translates to:
  /// **'Earned'**
  String get workerSummaryEarned;

  /// No description provided for @workerSummaryAdvances.
  ///
  /// In en, this message translates to:
  /// **'Advances'**
  String get workerSummaryAdvances;

  /// No description provided for @workerSummaryPayouts.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get workerSummaryPayouts;

  /// No description provided for @workerSummaryBonus.
  ///
  /// In en, this message translates to:
  /// **'Bonus'**
  String get workerSummaryBonus;

  /// No description provided for @workerSummaryDeductions.
  ///
  /// In en, this message translates to:
  /// **'Deductions'**
  String get workerSummaryDeductions;

  /// No description provided for @workerSummaryNet.
  ///
  /// In en, this message translates to:
  /// **'Net for period'**
  String get workerSummaryNet;

  /// No description provided for @workerInHandTitle.
  ///
  /// In en, this message translates to:
  /// **'In hand'**
  String get workerInHandTitle;

  /// No description provided for @workerInHandEmpty.
  ///
  /// In en, this message translates to:
  /// **'No pieces in hand. Assign pieces from the workshop board.'**
  String get workerInHandEmpty;

  /// No description provided for @workerDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Stitched'**
  String get workerDoneTitle;

  /// No description provided for @workerDoneEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing stitched in this period'**
  String get workerDoneEmpty;

  /// No description provided for @workerPaymentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get workerPaymentsTitle;

  /// No description provided for @workerPaymentsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No advances or payments in this period'**
  String get workerPaymentsEmpty;

  /// No description provided for @workerDue.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String workerDue(String date);

  /// No description provided for @workerPay.
  ///
  /// In en, this message translates to:
  /// **'Pay / Advance'**
  String get workerPay;

  /// No description provided for @workerShareSlip.
  ///
  /// In en, this message translates to:
  /// **'Share slip'**
  String get workerShareSlip;

  /// No description provided for @workerSlipWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Send on WhatsApp'**
  String get workerSlipWhatsApp;

  /// No description provided for @workerSlipWhatsAppHint.
  ///
  /// In en, this message translates to:
  /// **'Text summary for the karigar'**
  String get workerSlipWhatsAppHint;

  /// No description provided for @workerSlipPdf.
  ///
  /// In en, this message translates to:
  /// **'Share PDF slip'**
  String get workerSlipPdf;

  /// No description provided for @workerSlipPdfHint.
  ///
  /// In en, this message translates to:
  /// **'Print or share a wage slip'**
  String get workerSlipPdfHint;

  /// No description provided for @workerEntryAdvance.
  ///
  /// In en, this message translates to:
  /// **'Advance'**
  String get workerEntryAdvance;

  /// No description provided for @workerEntryPayout.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get workerEntryPayout;

  /// No description provided for @workerEntryBonus.
  ///
  /// In en, this message translates to:
  /// **'Bonus'**
  String get workerEntryBonus;

  /// No description provided for @workerEntryDeduction.
  ///
  /// In en, this message translates to:
  /// **'Deduction'**
  String get workerEntryDeduction;

  /// No description provided for @workerEntryAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get workerEntryAmount;

  /// No description provided for @workerEntryDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get workerEntryDate;

  /// No description provided for @workerEntryNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get workerEntryNote;

  /// No description provided for @workerEntryAmountRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount'**
  String get workerEntryAmountRequired;

  /// No description provided for @workerEntryBalanceHint.
  ///
  /// In en, this message translates to:
  /// **'Balance now: {amount}'**
  String workerEntryBalanceHint(String amount);

  /// No description provided for @workerEntrySaved.
  ///
  /// In en, this message translates to:
  /// **'{kind} of {amount} saved'**
  String workerEntrySaved(String kind, String amount);

  /// No description provided for @workerEntryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Entry deleted'**
  String get workerEntryDeleted;

  /// No description provided for @workerEntryDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry?'**
  String get workerEntryDeleteTitle;

  /// No description provided for @workerEntryDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'The karigar\'s balance will be recalculated.'**
  String get workerEntryDeleteMessage;

  /// No description provided for @workerSlipTitle.
  ///
  /// In en, this message translates to:
  /// **'Wage slip'**
  String get workerSlipTitle;

  /// No description provided for @workerSlipHeading.
  ///
  /// In en, this message translates to:
  /// **'{name} — work summary'**
  String workerSlipHeading(String name);

  /// No description provided for @workerSlipPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get workerSlipPeriod;

  /// No description provided for @workerSlipGarment.
  ///
  /// In en, this message translates to:
  /// **'Garment'**
  String get workerSlipGarment;

  /// No description provided for @workerSlipQty.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get workerSlipQty;

  /// No description provided for @workerSlipRate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get workerSlipRate;

  /// No description provided for @workerSlipAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get workerSlipAmount;

  /// No description provided for @workerSlipBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance now'**
  String get workerSlipBalance;

  /// No description provided for @workerSlipFooter.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your hard work.'**
  String get workerSlipFooter;

  /// No description provided for @workerSlipFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the slip'**
  String get workerSlipFailed;

  /// No description provided for @workerPieces.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 piece} other{{count} pieces}}'**
  String workerPieces(int count);

  /// No description provided for @workerPerPiece.
  ///
  /// In en, this message translates to:
  /// **'/ pc'**
  String get workerPerPiece;

  /// No description provided for @workerEntryFullBalance.
  ///
  /// In en, this message translates to:
  /// **'Full balance'**
  String get workerEntryFullBalance;

  /// No description provided for @workshopTitle.
  ///
  /// In en, this message translates to:
  /// **'Workshop'**
  String get workshopTitle;

  /// No description provided for @workshopInWorkshop.
  ///
  /// In en, this message translates to:
  /// **'In workshop'**
  String get workshopInWorkshop;

  /// No description provided for @workshopDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get workshopDueToday;

  /// No description provided for @workshopOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get workshopOverdue;

  /// No description provided for @workshopColumnEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here — drop a piece to move it'**
  String get workshopColumnEmpty;

  /// No description provided for @workshopEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Workshop is clear'**
  String get workshopEmptyTitle;

  /// No description provided for @workshopEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Pieces from new orders appear here, stage by stage.'**
  String get workshopEmptyMessage;

  /// No description provided for @workshopNewOrder.
  ///
  /// In en, this message translates to:
  /// **'Book an order'**
  String get workshopNewOrder;

  /// No description provided for @workshopMoved.
  ///
  /// In en, this message translates to:
  /// **'{piece} → {stage}'**
  String workshopMoved(String piece, String stage);

  /// No description provided for @workshopMoveNext.
  ///
  /// In en, this message translates to:
  /// **'Tap to move to {stage}'**
  String workshopMoveNext(String stage);

  /// No description provided for @workshopMoveTo.
  ///
  /// In en, this message translates to:
  /// **'Move to…'**
  String get workshopMoveTo;

  /// No description provided for @workshopOpenOrder.
  ///
  /// In en, this message translates to:
  /// **'Open order'**
  String get workshopOpenOrder;

  /// No description provided for @workshopSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing in progress} =1{1 piece in progress} other{{count} pieces in progress}}'**
  String workshopSubtitle(int count);

  /// No description provided for @workshopKarigars.
  ///
  /// In en, this message translates to:
  /// **'Karigars'**
  String get workshopKarigars;

  /// No description provided for @workshopAssign.
  ///
  /// In en, this message translates to:
  /// **'Assign karigar'**
  String get workshopAssign;

  /// No description provided for @workshopAssignTitle.
  ///
  /// In en, this message translates to:
  /// **'Who will stitch this?'**
  String get workshopAssignTitle;

  /// No description provided for @workshopUnassign.
  ///
  /// In en, this message translates to:
  /// **'Unassign'**
  String get workshopUnassign;

  /// No description provided for @workshopAssignRate.
  ///
  /// In en, this message translates to:
  /// **'Rate per piece'**
  String get workshopAssignRate;

  /// No description provided for @workshopAssignTotal.
  ///
  /// In en, this message translates to:
  /// **'{qty} × {rate} = {total}'**
  String workshopAssignTotal(int qty, String rate, String total);

  /// No description provided for @workshopAssignConfirm.
  ///
  /// In en, this message translates to:
  /// **'Assign'**
  String get workshopAssignConfirm;

  /// No description provided for @workshopAssigned.
  ///
  /// In en, this message translates to:
  /// **'{piece} → {name}'**
  String workshopAssigned(String piece, String name);

  /// No description provided for @workshopUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Karigar removed from {piece}'**
  String workshopUnassigned(String piece);

  /// No description provided for @workshopAssignEmpty.
  ///
  /// In en, this message translates to:
  /// **'No karigars yet. Add one to track piece-rate wages.'**
  String get workshopAssignEmpty;

  /// No description provided for @workshopFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get workshopFilterAll;

  /// No description provided for @workshopFilterUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get workshopFilterUnassigned;

  /// No description provided for @workshopPerPiece.
  ///
  /// In en, this message translates to:
  /// **'/ pc'**
  String get workshopPerPiece;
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

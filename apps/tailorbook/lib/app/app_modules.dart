import 'package:kit_app/kit_app.dart';

import '../features/about/about_module.dart';
import '../features/app_lock/app_lock_module.dart';
import '../features/auth/auth_module.dart';
import '../features/backup/backup_module.dart';
import '../features/business/business_module.dart';
import '../features/customers/customers_module.dart';
import '../features/dashboard/dashboard_module.dart';
import '../features/debug/debug_module.dart';
import '../features/guide/guide_module.dart';
import '../features/measurements/measurements_module.dart';
import '../features/notifications/notifications_module.dart';
import '../features/onboarding/onboarding_module.dart';
import '../features/orders/orders_module.dart';
import '../features/review/review_module.dart';
import '../features/settings/settings_module.dart';
import '../features/workers/workers_module.dart';
import '../features/workshop/workshop_module.dart';
import 'core_module.dart';

/// The whole app, feature by feature.
///
/// * Order = route-guard order (onboarding first) and bottom-navigation
///   order: Home, Customers, Orders, Workshop, More.
/// * Each module decides for itself which data modes it runs in. TailorBook
///   ships offline-only; `AuthModule` switches itself off without a server
///   and stays ready for a future cloud edition.
const List<FeatureModule> appModules = [
  CoreModule(),
  OnboardingModule(),
  AuthModule(),
  DashboardModule(),
  CustomersModule(),
  MeasurementsModule(),
  OrdersModule(),
  WorkshopModule(),
  WorkersModule(),
  GuideModule(),
  BusinessModule(),
  SettingsModule(),
  BackupModule(),
  AppLockModule(),
  NotificationsModule(),
  ReviewModule(),
  AboutModule(),
  // Developer menu: development and staging builds only, so production
  // builds do not even contain its code.
  if (!_isProduction) DebugModule(),
];

const _isProduction = String.fromEnvironment('APP_ENV') == 'production';

import 'package:get_it/get_it.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';

import '../core/data/repositories/local_business_repository.dart';
import '../core/data/repositories/local_customer_repository.dart';
import '../core/data/repositories/local_expense_repository.dart';
import '../core/data/repositories/local_garment_repository.dart';
import '../core/data/repositories/local_measurement_repository.dart';
import '../core/data/repositories/local_order_repository.dart';
import '../core/data/repositories/local_worker_repository.dart';
import '../core/domain/repositories/business_repository.dart';
import '../core/domain/repositories/customer_repository.dart';
import '../core/domain/repositories/expense_repository.dart';
import '../core/domain/repositories/garment_repository.dart';
import '../core/domain/repositories/measurement_repository.dart';
import '../core/domain/repositories/order_repository.dart';
import '../core/domain/repositories/worker_repository.dart';
import '../core/presentation/shop/shop_cubit.dart';

/// The shop's business data — customers, measurements, orders, money —
/// shared by every feature.
///
/// Features never import each other; they all depend on these repository
/// interfaces instead. This module is the only place that picks the
/// implementation: everything is local-first on the device database. A
/// future hybrid build swaps in syncing repositories here and nowhere else.
class CoreModule extends FeatureModule {
  const new();

  @override
  String get name => 'core';

  @override
  void register(GetIt di, AppConfig config) {
    di
      ..registerLazySingleton<BusinessRepository>(
        () => LocalBusinessRepository(di(), di()),
      )
      ..registerLazySingleton<GarmentRepository>(
        () => LocalGarmentRepository(db: di(), ids: di(), clock: di()),
      )
      ..registerLazySingleton<CustomerRepository>(
        () => LocalCustomerRepository(db: di(), ids: di(), clock: di()),
      )
      ..registerLazySingleton<MeasurementRepository>(
        () => LocalMeasurementRepository(db: di(), ids: di(), clock: di()),
      )
      ..registerLazySingleton<OrderRepository>(
        () => LocalOrderRepository(db: di(), ids: di(), clock: di()),
      )
      ..registerLazySingleton<WorkerRepository>(
        () => LocalWorkerRepository(db: di(), ids: di(), clock: di()),
      )
      ..registerLazySingleton<ExpenseRepository>(
        () => LocalExpenseRepository(db: di(), ids: di(), clock: di()),
      )
      // App-wide, provided above MaterialApp (app.dart).
      ..registerLazySingleton(
        () => ShopCubit(di(), di()),
        dispose: (cubit) => cubit.close(),
      );
  }
}

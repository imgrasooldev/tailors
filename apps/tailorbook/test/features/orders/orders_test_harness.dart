import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:kit_core/kit_core.dart';
import 'package:tailorbook/app/database/app_database.dart';
import 'package:tailorbook/core/data/repositories/local_business_repository.dart';
import 'package:tailorbook/core/data/repositories/local_customer_repository.dart';
import 'package:tailorbook/core/data/repositories/local_measurement_repository.dart';
import 'package:tailorbook/core/data/repositories/local_order_repository.dart';
import 'package:tailorbook/core/domain/entities/customer.dart';
import 'package:tailorbook/core/domain/entities/order.dart';

/// Real repositories over an in-memory database, at a fixed time.
class OrdersHarness {
  factory() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final db = AppDatabase(NativeDatabase.memory());
    final ids = SequentialIdGenerator();
    final clock = FixedClock(now);
    return OrdersHarness._(
      db: db,
      clock: clock,
      customers: LocalCustomerRepository(db: db, ids: ids, clock: clock),
      measurements: LocalMeasurementRepository(db: db, ids: ids, clock: clock),
      orders: LocalOrderRepository(db: db, ids: ids, clock: clock),
      business: LocalBusinessRepository(db, clock),
    );
  }

  new _({
    required this.db,
    required this.clock,
    required this.customers,
    required this.measurements,
    required this.orders,
    required this.business,
  });

  static final now = DateTime.utc(2026, 12, 19, 9);

  final AppDatabase db;
  final FixedClock clock;
  final LocalCustomerRepository customers;
  final LocalMeasurementRepository measurements;
  final LocalOrderRepository orders;
  final LocalBusinessRepository business;

  Future<Customer> customer([String name = 'Ali Raza']) async =>
      (await customers.saveCustomer(
        CustomerDraft(name: name, phone: '0300 1234567'),
      )).valueOrNull!;

  Future<Order> order({int price = 250000, int advance = 0}) async {
    final c = await customer();
    final result = await orders.saveOrder(
      OrderDraft(
        customerId: c.id,
        bookedAt: now,
        dueAt: now.add(const Duration(days: 7)),
        advance: advance,
        items: [
          OrderItemDraft(
            garmentKey: 'shalwar_kameez',
            garmentName: 'Shalwar Kameez',
            unitPrice: price,
          ),
        ],
      ),
    );
    return result.valueOrNull!;
  }

  /// An order due [after] from [now] (negative = already late).
  Future<Order> orderDue(
    Duration after, {
    int quantity = 1,
    bool express = false,
    String name = 'Ali Raza',
  }) async {
    final c = await customer(name);
    final result = await orders.saveOrder(
      OrderDraft(
        customerId: c.id,
        bookedAt: now.subtract(const Duration(days: 10)),
        dueAt: now.add(after),
        isExpress: express,
        items: [
          OrderItemDraft(
            garmentKey: 'shalwar_kameez',
            garmentName: 'Shalwar Kameez',
            unitPrice: 250000,
            quantity: quantity,
          ),
        ],
      ),
    );
    return result.valueOrNull!;
  }

  Future<void> close() => db.close();
}

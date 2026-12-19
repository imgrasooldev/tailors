import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_core/kit_core.dart';
import 'package:tailorbook/app/database/app_database.dart';
import 'package:tailorbook/core/data/repositories/local_customer_repository.dart';
import 'package:tailorbook/core/data/repositories/local_order_repository.dart';
import 'package:tailorbook/core/domain/entities/customer.dart';
import 'package:tailorbook/core/domain/entities/order.dart';
import 'package:tailorbook/features/dashboard/presentation/cubit/dashboard_cubit.dart';

void main() {
  final now = DateTime.utc(2026, 12, 15, 9);
  late AppDatabase db;
  late LocalCustomerRepository customers;
  late LocalOrderRepository orders;
  late DashboardCubit cubit;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = AppDatabase(NativeDatabase.memory());
    final ids = SequentialIdGenerator();
    final clock = FixedClock(now);
    customers = LocalCustomerRepository(db: db, ids: ids, clock: clock);
    orders = LocalOrderRepository(db: db, ids: ids, clock: clock);
    cubit = DashboardCubit(orders: orders, customers: customers, clock: clock);
  });

  tearDown(() async {
    await cubit.close();
    await db.close();
  });

  Future<DashboardState> ready() =>
      cubit.stream.firstWhere((s) => s.status == DashboardStatus.ready);

  Future<void> book({
    required String customerId,
    required DateTime dueAt,
    int price = 300000,
    int advance = 0,
  }) async {
    final result = await orders.saveOrder(
      OrderDraft(
        customerId: customerId,
        bookedAt: dueAt.isBefore(now)
            ? dueAt.subtract(const Duration(days: 7))
            : now,
        dueAt: dueAt,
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
    expect(result.isOk, isTrue);
  }

  test('an empty shop is a first run', () async {
    cubit.start();
    final state = await ready();

    expect(state.isFirstRun, isTrue);
    expect(state.summary.activeOrders, 0);
    expect(state.summary.monthRevenue, 0);
  });

  test('counts open, overdue and money from live data', () async {
    final c = (await customers.saveCustomer(
      const CustomerDraft(name: 'Ali Raza', phone: '03001234567'),
    )).valueOrNull!;
    await book(
      customerId: c.id,
      dueAt: now.add(const Duration(days: 1)),
      advance: 100000,
    );
    await book(customerId: c.id, dueAt: now.subtract(const Duration(days: 2)));

    cubit.start();
    final state = await ready();

    expect(state.isFirstRun, isFalse);
    expect(state.customerCount, 1);
    expect(state.summary.activeOrders, 2);
    expect(state.summary.overdue, 1);
    expect(state.summary.overdueOrders, hasLength(1));
    expect(state.summary.monthRevenue, 100000);
    expect(state.summary.outstanding, 500000);
    expect(state.summary.dueSoon, hasLength(1));
  });

  test('updates when an order is added after start', () async {
    cubit.start();
    await ready();
    final c = (await customers.saveCustomer(
      const CustomerDraft(name: 'Sara', phone: '03007654321'),
    )).valueOrNull!;

    final next = cubit.stream.firstWhere((s) => s.summary.activeOrders == 1);
    await book(customerId: c.id, dueAt: now.add(const Duration(days: 5)));

    expect((await next).summary.totalOrders, 1);
  });
}

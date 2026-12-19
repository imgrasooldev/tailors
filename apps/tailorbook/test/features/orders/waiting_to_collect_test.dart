import 'package:flutter_test/flutter_test.dart';
import 'package:kit_core/kit_core.dart';
import 'package:tailorbook/core/data/repositories/local_worker_repository.dart';
import 'package:tailorbook/core/domain/entities/order.dart';
import 'package:tailorbook/core/domain/entities/worker.dart';
import 'package:tailorbook/features/dashboard/presentation/cubit/dashboard_summary.dart';
import 'package:tailorbook/features/orders/data/order_reminders.dart';
import 'package:tailorbook/features/orders/presentation/detail/order_detail_cubit.dart';
import 'package:tailorbook/features/orders/presentation/list/orders_cubit.dart';
import 'package:tailorbook/features/orders/presentation/list/orders_state.dart';

import 'orders_test_harness.dart';

void main() {
  late OrdersHarness h;
  late OrderReminders reminders;

  setUp(() {
    h = OrdersHarness();
    reminders = OrderReminders(
      notifier: FakeNotifier(),
      clock: h.clock,
      prefs: InMemoryPreferencesStore(),
    );
  });
  tearDown(() => h.close());

  /// Moves every piece of [order] to ready, at the clock's time.
  Future<void> ready(Order order) async {
    for (final item in order.items) {
      await h.orders.setItemStage(item.id, ProductionStage.ready);
    }
  }

  /// A ready 9 days, B ready 4 days, C ready today, D still stitching.
  Future<List<Order>> seed() async {
    final a = await h.orderDue(const Duration(days: 1), name: 'A');
    await ready(a);
    h.clock.advance(const Duration(days: 5));
    final b = await h.orderDue(const Duration(days: 1), name: 'B');
    await ready(b);
    h.clock.advance(const Duration(days: 4));
    final c = await h.orderDue(const Duration(days: 1), name: 'C');
    await ready(c);
    final d = await h.orderDue(const Duration(days: 1), name: 'D');
    return [a, b, c, d];
  }

  test('Ready list: longest waiting first; reminders from 3 days', () async {
    await seed();
    final cubit = OrdersCubit(h.orders, h.clock, filter: OrdersFilter.ready)
      ..start();
    final state = await cubit.stream.firstWhere(
      (s) => s.status == OrdersStatus.ready,
    );
    expect(state.orders.map((o) => o.customerName), ['A', 'B', 'C']);
    expect(state.orders.map((o) => o.daysWaiting(state.now!)), [9, 4, 0]);
    expect(state.waiting.map((o) => o.customerName), ['A', 'B']);
    await cubit.close();
  });

  test('dashboard shows the oldest wait', () async {
    await seed();
    final orders = await h.orders.watchOrders().first;
    final summary = DashboardSummary.compute(
      orders: orders,
      monthPayments: const [],
      production: const [],
      now: h.clock.nowUtc(),
    );
    expect(summary.readyForPickup, 3);
    expect(summary.oldestWaitingDays, 9);
  });

  test('rack is saved, trimmed and suggested on other orders', () async {
    final [a, b, ..._] = await seed();
    final cubit = OrderDetailCubit(h.orders, h.clock, reminders)..start(a.id);
    await cubit.stream.firstWhere((s) => s.order != null);
    await cubit.setRack('  B-12 ');
    final saved = await cubit.stream.firstWhere((s) => s.order?.rack == 'B-12');
    expect(saved.effect, OrderDetailEffect.rackSaved);

    final other = OrderDetailCubit(h.orders, h.clock, reminders)..start(b.id);
    await other.stream.firstWhere((s) => s.order != null);
    expect(await other.recentRacks(), ['B-12']);
    // The order's own rack is not offered back to it.
    expect(await cubit.recentRacks(), isEmpty);
    await cubit.close();
    await other.close();
  });

  test('detail shows the karigar of each piece by name', () async {
    final workers = LocalWorkerRepository(
      db: h.db,
      ids: SequentialIdGenerator(prefix: 'w'),
      clock: h.clock,
    );
    final worker = (await workers.saveWorker(
      const WorkerDraft(name: 'Ustad Bashir'),
    )).valueOrNull!;
    final order = await h.orderDue(const Duration(days: 3));
    await workers.assign(order.items.single.id, worker.id, rate: 80000);

    final cubit = OrderDetailCubit(
      h.orders,
      h.clock,
      reminders,
      workers: workers,
    )..start(order.id);
    final state = await cubit.stream.firstWhere(
      (s) => s.order != null && s.workerNames.isNotEmpty,
    );
    expect(state.order!.items.single.workerId, worker.id);
    expect(state.workerNames[worker.id], 'Ustad Bashir');
    await cubit.close();
  });
}

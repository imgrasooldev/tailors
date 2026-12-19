import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';
import 'package:tailorbook/core/data/repositories/local_worker_repository.dart';
import 'package:tailorbook/core/domain/entities/order.dart';
import 'package:tailorbook/core/domain/entities/worker.dart';

import '../orders/orders_test_harness.dart';

/// Orders harness plus a real worker repository on the same database.
class WorkersHarness {
  factory() {
    final h = OrdersHarness();
    return WorkersHarness._(
      h,
      LocalWorkerRepository(
        db: h.db,
        ids: SequentialIdGenerator(prefix: 'w'),
        clock: h.clock,
      ),
    );
  }

  new _(this.orders, this.workers);

  final OrdersHarness orders;
  final LocalWorkerRepository workers;

  FixedClock get clock => orders.clock;

  Future<Worker> worker(
    String name, {
    Map<String, int> rates = const {},
  }) async =>
      (await workers.saveWorker(WorkerDraft(name: name, rates: rates)))
          .valueOrNull!;

  /// A new order of [quantity] shalwar kameez, assigned at [rate].
  Future<OrderItem> piece(
    Worker worker, {
    required int rate,
    int quantity = 1,
  }) async {
    final order = await orders.orderDue(
      const Duration(days: 5),
      quantity: quantity,
    );
    final item = order.items.single;
    await workers.assign(item.id, worker.id, rate: rate);
    return item;
  }

  Future<void> stitch(OrderItem item) =>
      orders.orders.setItemStage(item.id, ProductionStage.finishing);

  Future<void> close() => orders.close();
}

/// Waits until [cubit]'s state matches [test] (or returns it at once).
Future<S> until<S>(BlocBase<S> cubit, bool Function(S) test) async =>
    test(cubit.state) ? cubit.state : await cubit.stream.firstWhere(test);

import 'package:flutter_test/flutter_test.dart';
import 'package:kit_core/kit_core.dart';
import 'package:tailorbook/core/domain/entities/order.dart';
import 'package:tailorbook/core/domain/entities/payment.dart';
import 'package:tailorbook/features/orders/data/order_reminders.dart';
import 'package:tailorbook/features/orders/presentation/detail/order_detail_cubit.dart';

import 'orders_test_harness.dart';

void main() {
  late OrdersHarness h;
  late FakeNotifier notifier;
  late OrderReminders reminders;

  setUp(() {
    h = OrdersHarness();
    notifier = FakeNotifier();
    reminders = OrderReminders(
      notifier: notifier,
      clock: h.clock,
      prefs: InMemoryPreferencesStore(),
    );
  });
  tearDown(() => h.close());

  Future<OrderDetailCubit> open(Order order) async {
    final cubit = OrderDetailCubit(h.orders, h.clock, reminders)
      ..start(order.id);
    await cubit.stream.firstWhere((s) => s.status == OrderDetailStatus.ready);
    return cubit;
  }

  test('receiving the balance marks the order paid', () async {
    final order = await h.order(advance: 50000);
    final cubit = await open(order);
    await cubit.receive(
      amount: 200000,
      method: PaymentMethod.cash,
      kind: PaymentKind.payment,
    );
    final state = await cubit.stream.firstWhere((s) => s.order?.paid == 250000);
    expect(state.order!.isPaid, isTrue);
    expect(state.payments, hasLength(2));
    expect(state.effect, OrderDetailEffect.paymentAdded);
    await cubit.close();
  });

  test('moving a piece to ready makes the order ready', () async {
    final order = await h.order();
    final cubit = await open(order);
    await cubit.moveStage(order.items.single, ProductionStage.ready);
    final state = await cubit.stream.firstWhere(
      (s) => s.order?.status == OrderStatus.ready,
    );
    expect(state.order!.items.single.stage, ProductionStage.ready);
    await cubit.close();
  });

  test('delivering cancels the reminder', () async {
    final order = await h.order();
    await reminders.sync(order, reminderHour: 10, title: 't', body: 'b');
    expect(notifier.scheduled, hasLength(1));
    final cubit = await open(order);
    await cubit.markDelivered();
    await cubit.stream.firstWhere(
      (s) => s.order?.status == OrderStatus.delivered,
    );
    expect(notifier.scheduled, isEmpty);
    await cubit.close();
  });
}

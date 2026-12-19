import 'package:flutter_test/flutter_test.dart';
import 'package:tailorbook/core/domain/entities/order.dart';
import 'package:tailorbook/features/orders/presentation/calendar/delivery_calendar_cubit.dart';
import 'package:tailorbook/features/orders/presentation/editor/order_editor_bloc.dart';
import 'package:tailorbook/features/orders/presentation/list/orders_cubit.dart';
import 'package:tailorbook/features/orders/presentation/list/orders_state.dart';

import 'orders_test_harness.dart';

void main() {
  late OrdersHarness h;

  setUp(() => h = OrdersHarness());
  tearDown(() => h.close());

  // Harness "now" is 09:00 UTC; +3 h stays on the same local day in every
  // time zone from UTC−9 to UTC+11, which covers where this app is used.
  const today = Duration(hours: 3);
  const late = Duration(days: -1);
  const later = Duration(days: 6);

  group('OrdersCubit', () {
    test('counts every chip from one stream', () async {
      await h.orderDue(today);
      await h.orderDue(late);
      await h.orderDue(later);
      final cubit = OrdersCubit(h.orders, h.clock)..start();
      final state = await cubit.stream.firstWhere(
        (s) => s.status == OrdersStatus.ready,
      );
      expect(state.counts[OrdersFilter.active], 3);
      expect(state.counts[OrdersFilter.dueToday], 1);
      expect(state.counts[OrdersFilter.overdue], 1);
      expect(state.counts[OrdersFilter.ready], 0);
      expect(state.openCount, 3);
      expect(state.toCollect, 3 * 250000);
      await cubit.close();
    });

    test('due today shows only open orders due on today', () async {
      final due = await h.orderDue(today);
      await h.orderDue(later);
      final cubit = OrdersCubit(h.orders, h.clock)..start();
      await cubit.stream.firstWhere((s) => s.status == OrdersStatus.ready);
      cubit.filter(OrdersFilter.dueToday);
      expect(cubit.state.orders.map((o) => o.id), [due.id]);
      await cubit.close();
    });

    test('a filter from the route is used from the start', () async {
      await h.orderDue(late);
      await h.orderDue(later);
      final cubit = OrdersCubit(
        h.orders,
        h.clock,
        filter: OrdersFilter.parse('overdue'),
      )..start();
      final state = await cubit.stream.firstWhere(
        (s) => s.status == OrdersStatus.ready,
      );
      expect(state.filter, OrdersFilter.overdue);
      expect(state.orders, hasLength(1));
      expect(OrdersFilter.parse('nonsense'), OrdersFilter.active);
      expect(OrdersFilter.parse(null), OrdersFilter.active);
      await cubit.close();
    });

    test('advance moves pieces on and undo puts them back', () async {
      final order = await h.orderDue(later);
      final cubit = OrdersCubit(h.orders, h.clock);
      final before = (await cubit.advance(order)).valueOrNull!;
      expect(before.values.single, ProductionStage.received);
      var stored = (await h.orders.getOrder(order.id)).valueOrNull!;
      expect(stored.items.single.stage, ProductionStage.cutting);

      await cubit.undo(before);
      stored = (await h.orders.getOrder(order.id)).valueOrNull!;
      expect(stored.items.single.stage, ProductionStage.received);
      await cubit.close();
    });

    test('advancing a ready order hands it over', () async {
      final order = await h.orderDue(later);
      await h.orders.setItemStage(order.items.single.id, ProductionStage.ready);
      final ready = (await h.orders.getOrder(order.id)).valueOrNull!;
      final cubit = OrdersCubit(h.orders, h.clock);
      final before = (await cubit.advance(ready)).valueOrNull!;
      expect(before, isEmpty);
      final stored = (await h.orders.getOrder(order.id)).valueOrNull!;
      expect(stored.status, OrderStatus.delivered);
      await cubit.close();
    });
  });

  group('DeliveryCalendarCubit', () {
    test(
      'counts orders and pieces per day, flags late and busy days',
      () async {
        await h.orderDue(today, quantity: 3);
        await h.orderDue(today, quantity: 2, express: true);
        await h.orderDue(late);
        final cubit = DeliveryCalendarCubit(h.orders, h.clock)..start();
        final state = await cubit.stream.firstWhere((s) => s.isLoaded);

        final todayLoad = state.loadOn(state.today);
        expect(todayLoad.orders, 2);
        expect(todayLoad.pieces, 5);
        expect(todayLoad.isBusy, isTrue);
        expect(todayLoad.express, isTrue);
        expect(todayLoad.late, isFalse);
        expect(state.selectedOrders, hasLength(2));

        final yesterday = state.today.subtract(const Duration(days: 1));
        expect(state.loadOn(yesterday).late, isTrue);

        cubit.select(yesterday);
        expect(cubit.state.selectedOrders, hasLength(1));
        await cubit.close();
      },
    );

    test('moves between months', () async {
      final cubit = DeliveryCalendarCubit(h.orders, h.clock);
      final start = cubit.state.month;
      cubit.shiftMonth(1);
      expect(cubit.state.month, DateTime(start.year, start.month + 1));
      cubit.shiftMonth(-2);
      expect(cubit.state.month, DateTime(start.year, start.month - 1));
      await cubit.close();
    });
  });

  group('OrderEditorBloc day load', () {
    OrderEditorBloc build() => OrderEditorBloc(
      orders: h.orders,
      customers: h.customers,
      measurements: h.measurements,
      business: h.business,
      clock: h.clock,
    );

    test('shows how many orders are already due on the chosen day', () async {
      await h.orderDue(later);
      await h.orderDue(later);
      final bloc = build()..add(const OrderEditorStarted());
      await bloc.stream.firstWhere(
        (s) => s.status == OrderEditorStatus.editing,
      );

      bloc.add(OrderEditorDatesChanged(dueAt: OrdersHarness.now.add(later)));
      final busy = await bloc.stream.firstWhere((s) => s.dueDayOrders == 2);
      expect(busy.dueDayOrders, 2);

      bloc.add(
        OrderEditorDatesChanged(
          dueAt: OrdersHarness.now.add(const Duration(days: 20)),
        ),
      );
      final free = await bloc.stream.firstWhere((s) => s.dueDayOrders == 0);
      expect(free.dueDayOrders, 0);
      await bloc.close();
    });

    test('editing an order does not count the order itself', () async {
      final order = await h.orderDue(later);
      final bloc = build()..add(OrderEditorStarted(orderId: order.id));
      final state = await bloc.stream.firstWhere(
        (s) => s.status == OrderEditorStatus.editing,
      );
      expect(state.dueDayOrders, 0);
      await bloc.close();
    });
  });
}

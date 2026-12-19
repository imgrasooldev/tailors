import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tailorbook/core/domain/entities/order.dart';
import 'package:tailorbook/features/orders/presentation/editor/order_editor_bloc.dart';

import 'orders_test_harness.dart';

void main() {
  late OrdersHarness h;
  var saves = 0;

  setUp(() {
    h = OrdersHarness();
    saves = 0;
  });
  tearDown(() => h.close());

  OrderEditorBloc build() => OrderEditorBloc(
    orders: h.orders,
    customers: h.customers,
    measurements: h.measurements,
    business: h.business,
    clock: h.clock,
    onSaved: () async => saves++,
  );

  const piece = OrderItemDraft(
    garmentKey: 'shalwar_kameez',
    garmentName: 'Shalwar Kameez',
    unitPrice: 300000,
    quantity: 2,
  );

  test('new order preselects the customer and a future due date', () async {
    final c = await h.customer();
    final bloc = build()..add(OrderEditorStarted(customerId: c.id));
    final state = await bloc.stream.firstWhere(
      (s) => s.status == OrderEditorStatus.editing,
    );
    expect(state.isNew, isTrue);
    expect(state.customer?.id, c.id);
    expect(state.draft.dueAt.isAfter(OrdersHarness.now), isTrue);
    await bloc.close();
  });

  test('saving without customer or pieces shows field errors', () async {
    final bloc = build()..add(const OrderEditorStarted());
    await bloc.stream.firstWhere((s) => s.status == OrderEditorStatus.editing);
    bloc.add(const OrderEditorSaved());
    final state = await bloc.stream.firstWhere((s) => s.fieldErrors.isNotEmpty);
    expect(state.fieldErrors.keys, containsAll(['customer', 'items']));
    expect(state.status, OrderEditorStatus.editing);
    expect(saves, 0);
    await bloc.close();
  });

  test('a double tap on save books the order once, with its advance', () async {
    final c = await h.customer();
    final bloc = build()..add(OrderEditorStarted(customerId: c.id));
    await bloc.stream.firstWhere((s) => s.status == OrderEditorStatus.editing);
    bloc
      ..add(const OrderEditorItemAdded(piece))
      ..add(const OrderEditorTermsChanged(advance: 100000))
      ..add(const OrderEditorSaved())
      ..add(const OrderEditorSaved());
    final saved = await bloc.stream.firstWhere(
      (s) => s.status == OrderEditorStatus.saved,
    );
    await Future<void>.delayed(const Duration(milliseconds: 50));

    final all = await h.orders.watchOrders().first;
    expect(all, hasLength(1));
    expect(saved.saved?.totals.total, 600000);
    expect(all.single.paid, 100000);
    expect(saves, 1);
    await bloc.close();
  });

  blocTest<OrderEditorBloc, OrderEditorState>(
    'removing a piece updates the totals',
    build: build,
    act: (bloc) async {
      bloc.add(const OrderEditorStarted());
      await bloc.stream.firstWhere(
        (s) => s.status == OrderEditorStatus.editing,
      );
      bloc
        ..add(const OrderEditorItemAdded(piece))
        ..add(const OrderEditorItemRemoved(0));
    },
    wait: const Duration(milliseconds: 50),
    verify: (bloc) {
      expect(bloc.state.draft.items, isEmpty);
      expect(bloc.state.totals.total, 0);
    },
  );

  test('editing loads the order and keeps its id', () async {
    final order = await h.order();
    final bloc = build()..add(OrderEditorStarted(orderId: order.id));
    final state = await bloc.stream.firstWhere(
      (s) => s.status == OrderEditorStatus.editing,
    );
    expect(state.isNew, isFalse);
    expect(state.draft.items.single.garmentKey, 'shalwar_kameez');
    await bloc.close();
  });
}

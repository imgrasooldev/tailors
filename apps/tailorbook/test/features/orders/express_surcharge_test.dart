import 'package:flutter_test/flutter_test.dart';
import 'package:tailorbook/core/domain/entities/business_profile.dart';
import 'package:tailorbook/core/domain/entities/order.dart';
import 'package:tailorbook/features/orders/presentation/editor/order_editor_bloc.dart';

import 'orders_test_harness.dart';

void main() {
  late OrdersHarness h;

  setUp(() => h = OrdersHarness());
  tearDown(() => h.close());

  const piece = OrderItemDraft(
    garmentKey: 'shalwar_kameez',
    garmentName: 'Shalwar Kameez',
    unitPrice: 2000,
  );

  Future<void> setExpressPercent(int percent) async {
    final profile =
        (await h.business.getProfile()).valueOrNull ??
        const BusinessProfile(name: 'Shop');
    await h.business.saveProfile(profile.copyWith(expressPercent: percent));
  }

  Future<OrderEditorBloc> start({String? orderId}) async {
    final bloc = OrderEditorBloc(
      orders: h.orders,
      customers: h.customers,
      measurements: h.measurements,
      business: h.business,
      clock: h.clock,
    )..add(OrderEditorStarted(orderId: orderId));
    await bloc.stream.firstWhere((s) => s.status == OrderEditorStatus.editing);
    return bloc;
  }

  /// Sends [event] and waits for the state it produces.
  Future<OrderEditorState> send(
    OrderEditorBloc bloc,
    OrderEditorEvent event,
  ) async {
    final next = bloc.stream.first;
    bloc.add(event);
    return await next;
  }

  test('express adds the shop % and follows the pieces', () async {
    await setExpressPercent(25);
    final bloc = await start();
    expect(bloc.state.expressPercent, 25);
    await send(bloc, const OrderEditorItemAdded(piece));

    var s = await send(bloc, const OrderEditorTermsChanged(isExpress: true));
    expect(s.draft.surcharge, 500);
    expect(s.surchargeIsAuto, isTrue);

    s = await send(bloc, const OrderEditorItemAdded(piece));
    expect(s.draft.surcharge, 1000, reason: '25% of 4000');

    s = await send(
      bloc,
      OrderEditorItemChanged(0, piece.copyWith(quantity: 3)),
    );
    expect(s.draft.surcharge, 2000, reason: '25% of 8000');

    s = await send(bloc, const OrderEditorItemRemoved(1));
    expect(s.draft.surcharge, 1500);

    s = await send(bloc, const OrderEditorTermsChanged(isExpress: false));
    expect(s.draft.surcharge, 0);
    expect(s.surchargeIsAuto, isFalse);
    await bloc.close();
  });

  test(
    'a typed surcharge stays as pieces change and express goes off',
    () async {
      await setExpressPercent(20);
      final bloc = await start();
      await send(bloc, const OrderEditorItemAdded(piece));
      await send(bloc, const OrderEditorTermsChanged(isExpress: true));

      var s = await send(bloc, const OrderEditorTermsChanged(surcharge: 700));
      expect(s.surchargeIsAuto, isFalse);

      s = await send(bloc, const OrderEditorItemAdded(piece));
      expect(s.draft.surcharge, 700);

      s = await send(bloc, const OrderEditorTermsChanged(isExpress: false));
      expect(s.draft.surcharge, 700);
      await bloc.close();
    },
  );

  test('no shop % → express adds nothing', () async {
    final bloc = await start();
    await send(bloc, const OrderEditorItemAdded(piece));
    final s = await send(bloc, const OrderEditorTermsChanged(isExpress: true));
    expect(s.draft.surcharge, 0);
    expect(s.surchargeIsAuto, isFalse);
    await bloc.close();
  });

  test(
    'editing a saved express order keeps the auto surcharge in step',
    () async {
      await setExpressPercent(50);
      final c = await h.customer();
      final saved = (await h.orders.saveOrder(
        OrderDraft(
          customerId: c.id,
          bookedAt: OrdersHarness.now,
          dueAt: OrdersHarness.now.add(const Duration(days: 2)),
          isExpress: true,
          surcharge: 1000,
          items: const [piece],
        ),
      )).valueOrNull!;
      final bloc = await start(orderId: saved.id);
      expect(bloc.state.surchargeIsAuto, isTrue);
      final s = await send(bloc, const OrderEditorItemAdded(piece));
      expect(s.draft.surcharge, 2000);
      await bloc.close();
    },
  );
}

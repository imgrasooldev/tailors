import 'package:flutter_test/flutter_test.dart';
import 'package:tailorbook/core/domain/entities/order.dart';
import 'package:tailorbook/features/workshop/presentation/board/workshop_cubit.dart';

import '../orders/orders_test_harness.dart';

void main() {
  late OrdersHarness h;

  setUp(() => h = OrdersHarness());
  tearDown(() => h.close());

  Future<WorkshopCubit> open() async {
    final cubit = WorkshopCubit(h.orders, h.clock)..start();
    await cubit.stream.firstWhere(
      (s) => s.status == WorkshopStatus.ready && s.cards.isNotEmpty,
    );
    return cubit;
  }

  test('new pieces start in received', () async {
    await h.order();
    final cubit = await open();
    expect(cubit.state.inStage(ProductionStage.received), hasLength(1));
    expect(cubit.state.pieces, 1);
    await cubit.close();
  });

  test('advance moves a piece one stage, undo moves it back', () async {
    await h.order();
    final cubit = await open();
    await cubit.advance(cubit.state.cards.single);
    var state = await cubit.stream.firstWhere(
      (s) => s.inStage(ProductionStage.cutting).isNotEmpty,
    );
    expect(state.lastMove?.to, ProductionStage.cutting);

    await cubit.undo(state.lastMove!);
    state = await cubit.stream.firstWhere(
      (s) => s.inStage(ProductionStage.received).isNotEmpty,
    );
    expect(state.inStage(ProductionStage.cutting), isEmpty);
    await cubit.close();
  });

  test('a piece is due today counted once', () async {
    await h.order();
    final cubit = await open();
    expect(cubit.state.dueToday, 0);
    expect(cubit.state.overdue, 0);
    await cubit.close();
  });
}

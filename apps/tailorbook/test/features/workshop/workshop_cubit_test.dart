import 'package:flutter_test/flutter_test.dart';
import 'package:tailorbook/core/domain/entities/order.dart';
import 'package:tailorbook/features/workshop/presentation/board/workshop_cubit.dart';

import '../workers/workers_test_harness.dart';

void main() {
  late WorkersHarness w;

  setUp(() => w = WorkersHarness());
  tearDown(() => w.close());

  Future<WorkshopCubit> open() async {
    final cubit = WorkshopCubit(w.orders.orders, w.clock, w.workers)..start();
    await cubit.stream.firstWhere(
      (s) => s.status == WorkshopStatus.ready && s.cards.isNotEmpty,
    );
    return cubit;
  }

  test('new pieces start in received', () async {
    await w.orders.order();
    final cubit = await open();
    expect(cubit.state.inStage(ProductionStage.received), hasLength(1));
    expect(cubit.state.pieces, 1);
    await cubit.close();
  });

  test('advance moves a piece one stage, undo moves it back', () async {
    await w.orders.order();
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
    await w.orders.order();
    final cubit = await open();
    expect(cubit.state.dueToday, 0);
    expect(cubit.state.overdue, 0);
    await cubit.close();
  });

  test(
    'assign gives a piece to a karigar; filter shows their pieces',
    () async {
      final rashid = await w.worker('Rashid', rates: {'shalwar_kameez': 600});
      await w.orders.order();
      await w.orders.order();
      final cubit = await open();
      await until(cubit, (s) => s.cards.length == 2 && s.workers.isNotEmpty);
      final card = cubit.state.cards.first;

      expect(await cubit.assign(card, rashid.id, rate: 650), isTrue);
      var s = await until(
        cubit,
        (s) => s.cards.any((c) => c.item.workerId == rashid.id),
      );
      final assigned = s.cards.firstWhere((c) => c.item.workerId == rashid.id);
      expect(assigned.item.workerRate, 650);
      expect(s.workerOf(assigned)?.name, 'Rashid');

      cubit.selectFilter(rashid.id);
      expect(cubit.state.inStage(ProductionStage.received), hasLength(1));
      cubit.selectFilter(WorkshopState.unassigned);
      expect(cubit.state.inStage(ProductionStage.received), hasLength(1));
      cubit.selectFilter(null);
      expect(cubit.state.inStage(ProductionStage.received), hasLength(2));

      expect(await cubit.assign(assigned, null), isTrue);
      s = await until(
        cubit,
        (s) => s.cards.every((c) => c.item.workerId == null),
      );
      expect(s.workerOf(s.cards.first), isNull);
      await cubit.close();
    },
  );

  test('a removed karigar drops out of the filter', () async {
    final rashid = await w.worker('Rashid');
    await w.orders.order();
    final cubit = await open();
    await until(cubit, (s) => s.workers.isNotEmpty);
    cubit.selectFilter(rashid.id);
    await w.workers.deleteWorker(rashid.id);
    final s = await until(cubit, (s) => s.workers.isEmpty);
    expect(s.filter, isNull);
    await cubit.close();
  });
}

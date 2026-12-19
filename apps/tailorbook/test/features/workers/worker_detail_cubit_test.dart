import 'package:flutter_test/flutter_test.dart';
import 'package:tailorbook/core/domain/entities/worker.dart';
import 'package:tailorbook/features/workers/presentation/detail/worker_detail_cubit.dart';
import 'package:tailorbook/features/workers/presentation/detail/worker_period.dart';

import 'workers_test_harness.dart';

void main() {
  late WorkersHarness h;

  setUp(() => h = WorkersHarness());
  tearDown(() => h.close());

  // The harness starts on Saturday 19 Dec 2026. A piece is stitched then,
  // the clock moves to Monday 21 Dec, and a second piece is stitched — so
  // the first is "last week" and the second "this week".
  Future<(Worker, WorkerDetailCubit)> setUpWeeks() async {
    final rashid = await h.worker('Rashid');
    await h.stitch(await h.piece(rashid, quantity: 2, rate: 600)); // Sat
    h.clock.advance(const Duration(days: 2)); // Mon 21 Dec
    await h.stitch(await h.piece(rashid, rate: 800)); // Mon
    await h.piece(rashid, quantity: 3, rate: 500); // still in hand
    await h.workers.addEntry(
      WorkerEntryDraft(
        workerId: rashid.id,
        kind: WorkerEntryKind.advance,
        amount: 300,
        at: h.clock.nowUtc(),
      ),
    );
    await h.workers.addEntry(
      WorkerEntryDraft(
        workerId: rashid.id,
        kind: WorkerEntryKind.bonus,
        amount: 100,
        at: h.clock.nowUtc(),
      ),
    );
    final cubit = WorkerDetailCubit(h.workers, h.clock)..start(rashid.id);
    await until(cubit, (s) => s.status == WorkerDetailStatus.ready);
    return (rashid, cubit);
  }

  test('this week: Monday piece and entries; in-hand always shown', () async {
    final (_, cubit) = await setUpWeeks();
    final s = await until(
      cubit,
      (s) => s.done.length == 1 && s.entries.length == 2 && s.inHand.isNotEmpty,
    );
    expect(s.period, WorkerPeriod.thisWeek);
    expect(s.summary.pieces, 1);
    expect(s.summary.earned, 800);
    expect(s.summary.advances, 300);
    expect(s.summary.bonus, 100);
    expect(s.summary.net, 800 + 100 - 300);
    expect(s.inHand.single.quantity, 3);
    // Balance is all-time: 1200 + 800 + 100 − 300.
    expect(s.balance, 1800);
    await cubit.close();
  });

  test('last week: only the Saturday piece, no entries', () async {
    final (_, cubit) = await setUpWeeks();
    cubit.selectPeriod(WorkerPeriod.lastWeek);
    final s = await until(
      cubit,
      (s) =>
          s.period == WorkerPeriod.lastWeek &&
          s.done.length == 1 &&
          s.done.single.rate == 600 &&
          s.entries.isEmpty,
    );
    expect(s.summary.pieces, 2);
    expect(s.summary.earned, 1200);
    expect(s.summary.net, 1200);
    await cubit.close();
  });

  test('this month and all time include both weeks', () async {
    final (_, cubit) = await setUpWeeks();
    for (final period in [WorkerPeriod.thisMonth, WorkerPeriod.all]) {
      cubit.selectPeriod(period);
      final s = await until(
        cubit,
        (s) => s.period == period && s.done.length == 2,
      );
      expect(s.summary.pieces, 3);
      expect(s.summary.earned, 2000);
      expect(s.slipLines, hasLength(2));
      expect(s.slipLines.first.amount, 1200); // largest first
    }
    await cubit.close();
  });

  test('add and delete an entry update the sheet', () async {
    final (rashid, cubit) = await setUpWeeks();
    final failure = await cubit.addEntry(
      WorkerEntryDraft(
        workerId: rashid.id,
        kind: WorkerEntryKind.payout,
        amount: 1800,
        at: h.clock.nowUtc(),
      ),
    );
    expect(failure, isNull);
    var s = await until(cubit, (s) => s.entries.length == 3 && s.balance == 0);
    expect(s.summary.payouts, 1800);

    final payout = s.entries.firstWhere(
      (e) => e.kind == WorkerEntryKind.payout,
    );
    await cubit.deleteEntry(payout.id);
    s = await until(cubit, (s) => s.entries.length == 2 && s.balance == 1800);
    expect(s.summary.payouts, 0);
    await cubit.close();
  });

  test('a zero amount is refused', () async {
    final (rashid, cubit) = await setUpWeeks();
    final failure = await cubit.addEntry(
      WorkerEntryDraft(
        workerId: rashid.id,
        kind: WorkerEntryKind.advance,
        amount: 0,
        at: h.clock.nowUtc(),
      ),
    );
    expect(failure, isNotNull);
    await cubit.close();
  });

  test('an unknown karigar is not found', () async {
    final cubit = WorkerDetailCubit(h.workers, h.clock)..start('nope');
    final s = await until(
      cubit,
      (s) => s.status == WorkerDetailStatus.notFound,
    );
    expect(s.worker, isNull);
    await cubit.close();
  });

  test('summary from jobs and entries', () {
    final summary = PeriodSummary.from(
      [
        WorkerJob(
          itemId: 'i',
          orderId: 'o',
          orderNumber: 'TB-1',
          customerName: 'Ali',
          garmentKey: 'pant',
          garmentName: 'Pant',
          quantity: 2,
          rate: 300,
          dueAt: DateTime.utc(2026),
          isStitched: true,
        ),
      ],
      [
        WorkerEntry(
          id: 'e',
          workerId: 'w',
          kind: WorkerEntryKind.deduction,
          amount: 50,
          at: DateTime.utc(2026),
        ),
      ],
    );
    expect(summary.earned, 600);
    expect(summary.deductions, 50);
    expect(summary.net, 550);
  });
}

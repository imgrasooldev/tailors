import 'package:flutter_test/flutter_test.dart';
import 'package:tailorbook/core/domain/entities/worker.dart';
import 'package:tailorbook/features/workers/presentation/list/workers_cubit.dart';

import 'workers_test_harness.dart';

void main() {
  late WorkersHarness h;

  setUp(() => h = WorkersHarness());
  tearDown(() => h.close());

  test('total to pay adds what is owed, not advances', () async {
    final rashid = await h.worker('Rashid');
    final bilal = await h.worker('Bilal');
    await h.stitch(await h.piece(rashid, quantity: 3, rate: 600)); // +1800
    await h.workers.addEntry(
      WorkerEntryDraft(
        workerId: bilal.id,
        kind: WorkerEntryKind.advance,
        amount: 500,
        at: h.clock.nowUtc(),
      ),
    );

    final cubit = WorkersCubit(h.workers)..start();
    final state = await until(
      cubit,
      (s) => s.status == WorkersStatus.ready && s.accounts.length == 2,
    );
    expect(state.totalPayable, 1800);
    expect(state.totalAdvance, 500);
    final byName = {for (final a in state.accounts) a.worker.name: a};
    expect(byName['Rashid']!.piecesDone, 3);
    expect(byName['Bilal']!.balance, -500);
    await cubit.close();
  });

  test('no karigars is ready and empty', () async {
    final cubit = WorkersCubit(h.workers)..start();
    final state = await until(cubit, (s) => s.status == WorkersStatus.ready);
    expect(state.accounts, isEmpty);
    expect(state.totalPayable, 0);
    await cubit.close();
  });
}

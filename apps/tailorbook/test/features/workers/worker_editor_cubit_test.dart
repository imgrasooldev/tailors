import 'package:flutter_test/flutter_test.dart';
import 'package:tailorbook/core/domain/entities/worker.dart';
import 'package:tailorbook/features/workers/presentation/editor/worker_editor_cubit.dart';

import 'workers_test_harness.dart';

void main() {
  late WorkersHarness h;

  setUp(() => h = WorkersHarness());
  tearDown(() => h.close());

  test('a name is required, and typing clears the error', () async {
    final cubit = WorkerEditorCubit(h.workers);
    await cubit.start();
    await cubit.save();
    expect(cubit.state.fieldErrors, {'name': WorkerDraft.nameRequired});
    expect(cubit.state.status, WorkerEditorStatus.editing);

    cubit.nameChanged('Rashid');
    expect(cubit.state.fieldErrors, isEmpty);
    await cubit.close();
  });

  test('negative rates are rejected', () async {
    final cubit = WorkerEditorCubit(h.workers);
    await cubit.start();
    cubit
      ..nameChanged('Rashid')
      ..rateChanged('pant', -100);
    await cubit.save();
    expect(cubit.state.fieldErrors, {'rates': WorkerDraft.rateInvalid});
    await cubit.close();
  });

  test('saves trimmed fields and only non-zero rates', () async {
    final cubit = WorkerEditorCubit(h.workers);
    await cubit.start();
    cubit
      ..nameChanged('  Rashid Ahmed ')
      ..phoneChanged('0300 1112223')
      ..skillChanged('Shalwar kameez')
      ..rateChanged('shalwar_kameez', 600)
      ..rateChanged('pant', 400)
      ..rateChanged('pant', 0)
      ..rateChanged('waistcoat', null);
    await cubit.save();
    expect(cubit.state.status, WorkerEditorStatus.saved);

    final saved = (await h.workers.getWorker(cubit.state.savedId!))
        .valueOrNull!;
    expect(saved.name, 'Rashid Ahmed');
    expect(saved.rates, {'shalwar_kameez': 600});
    await cubit.close();
  });

  test('edits an existing karigar and can remove them', () async {
    final rashid = await h.worker('Rashid', rates: {'pant': 300});
    final cubit = WorkerEditorCubit(h.workers);
    await cubit.start(rashid.id);
    expect(cubit.state.draft.rates, {'pant': 300});
    expect(cubit.state.isNew, isFalse);

    cubit.activeChanged(active: false);
    await cubit.save();
    expect((await h.workers.getWorker(rashid.id)).valueOrNull!.isActive, false);

    final again = WorkerEditorCubit(h.workers);
    await again.start(rashid.id);
    await again.delete();
    expect(again.state.status, WorkerEditorStatus.deleted);
    expect((await h.workers.getWorker(rashid.id)).isOk, isFalse);
    await cubit.close();
    await again.close();
  });
}

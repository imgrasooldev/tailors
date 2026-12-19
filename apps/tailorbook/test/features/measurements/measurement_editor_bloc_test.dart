import 'package:bloc_test/bloc_test.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_core/kit_core.dart';
import 'package:tailorbook/app/database/app_database.dart';
import 'package:tailorbook/core/data/repositories/local_customer_repository.dart';
import 'package:tailorbook/core/data/repositories/local_garment_repository.dart';
import 'package:tailorbook/core/data/repositories/local_measurement_repository.dart';
import 'package:tailorbook/core/domain/entities/customer.dart';
import 'package:tailorbook/core/domain/entities/measurement.dart';
import 'package:tailorbook/features/measurements/presentation/editor/measurement_editor_bloc.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late LocalCustomerRepository customers;
  late LocalMeasurementRepository measurements;
  late LocalGarmentRepository garments;
  late Customer customer;
  var savedCalls = 0;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    final ids = SequentialIdGenerator();
    final clock = FixedClock(DateTime.utc(2026, 12, 19, 9));
    customers = LocalCustomerRepository(db: db, ids: ids, clock: clock);
    measurements = LocalMeasurementRepository(db: db, ids: ids, clock: clock);
    garments = LocalGarmentRepository(db: db, ids: ids, clock: clock);
    customer = (await customers.saveCustomer(
      const CustomerDraft(name: 'Ali Raza', phone: '0300 1234567'),
    )).valueOrNull!;
    savedCalls = 0;
  });

  tearDown(() => db.close());

  MeasurementEditorBloc build() => MeasurementEditorBloc(
    customers: customers,
    measurements: measurements,
    garments: garments,
    onSaved: () async => savedCalls++,
  );

  Future<MeasurementRecord> seed(Map<String, double> values) async =>
      (await measurements.save(
        MeasurementDraft(
          customerId: customer.id,
          garmentKey: 'shalwar_kameez',
          values: values,
          fit: FitPreference.loose,
        ),
      )).valueOrNull!;

  /// Waits until the bloc has handled everything queued so far.
  Future<void> settle(MeasurementEditorBloc bloc) =>
      Future<void>.delayed(const Duration(milliseconds: 50));

  test('without a garment it asks which garment to measure', () async {
    final bloc = build()..add(MeasurementEditorStarted(customer.id));
    await settle(bloc);
    expect(bloc.state.status, MeasurementEditorStatus.choosingGarment);
    expect(bloc.state.customer?.id, customer.id);
    await bloc.close();
  });

  test('a preselected garment opens its fields, empty', () async {
    final bloc = build()
      ..add(
        MeasurementEditorStarted(customer.id, garmentKey: 'shalwar_kameez'),
      );
    await settle(bloc);
    expect(bloc.state.status, MeasurementEditorStatus.editing);
    expect(bloc.state.garment?.key, 'shalwar_kameez');
    expect(bloc.state.fields, isNotEmpty);
    expect(bloc.state.values, isEmpty);
    expect(bloc.state.filledCount, 0);
    await bloc.close();
  });

  test('values count towards progress and 0 clears a field', () async {
    final bloc = build()
      ..add(
        MeasurementEditorStarted(customer.id, garmentKey: 'shalwar_kameez'),
      );
    await settle(bloc);
    final key = bloc.state.fields.first.key;

    bloc.add(MeasurementEditorValueChanged(key, 40.5));
    await settle(bloc);
    expect(bloc.state.values[key], 40.5);
    expect(bloc.state.filledCount, 1);

    bloc.add(MeasurementEditorValueChanged(key, 0));
    await settle(bloc);
    expect(bloc.state.values, isEmpty);
    await bloc.close();
  });

  test('shows the previous version and copies it into empty fields', () async {
    final bloc = build()
      ..add(
        MeasurementEditorStarted(customer.id, garmentKey: 'shalwar_kameez'),
      );
    await settle(bloc);
    final [first, second, ...] = bloc.state.fields;
    await bloc.close();

    await seed({first.key: 40, second.key: 18});
    final editor = build()
      ..add(
        MeasurementEditorStarted(customer.id, garmentKey: 'shalwar_kameez'),
      );
    await settle(editor);
    expect(editor.state.previous, isNotNull);
    expect(editor.state.fit, FitPreference.loose);
    expect(editor.state.measuredGarments, contains('shalwar_kameez'));

    final revision = editor.state.revision;
    editor
      ..add(MeasurementEditorValueChanged(first.key, 41))
      ..add(const MeasurementEditorPreviousCopied());
    await settle(editor);
    // Typed value wins; the empty field is filled from last time.
    expect(editor.state.values, {first.key: 41.0, second.key: 18.0});
    expect(editor.state.changedKeys, {first.key});
    expect(editor.state.revision, greaterThan(revision));
    await editor.close();
  });

  test('?from=<id> pre-fills that version and its garment', () async {
    final bloc = build()
      ..add(
        MeasurementEditorStarted(customer.id, garmentKey: 'shalwar_kameez'),
      );
    await settle(bloc);
    final key = bloc.state.fields.first.key;
    await bloc.close();

    final old = await seed({key: 39});
    final editor = build()
      ..add(MeasurementEditorStarted(customer.id, fromId: old.id));
    await settle(editor);
    expect(editor.state.garment?.key, 'shalwar_kameez');
    expect(editor.state.values, {key: 39.0});
    await editor.close();
  });

  blocTest<MeasurementEditorBloc, MeasurementEditorState>(
    'saving with nothing filled reports a validation error',
    build: build,
    act: (bloc) async {
      bloc.add(
        MeasurementEditorStarted(customer.id, garmentKey: 'shalwar_kameez'),
      );
      await Future<void>.delayed(const Duration(milliseconds: 50));
      bloc.add(const MeasurementEditorSaved());
    },
    wait: const Duration(milliseconds: 100),
    verify: (bloc) {
      expect(bloc.state.status, MeasurementEditorStatus.editing);
      expect(bloc.state.fieldErrors, isNotEmpty);
      expect(savedCalls, 0);
    },
  );

  test('save stores a new version every time', () async {
    final bloc = build()
      ..add(
        MeasurementEditorStarted(customer.id, garmentKey: 'shalwar_kameez'),
      );
    await settle(bloc);
    final key = bloc.state.fields.first.key;

    bloc
      ..add(MeasurementEditorValueChanged(key, 42.25))
      ..add(const MeasurementEditorNotesChanged('Slight left shoulder drop'))
      ..add(const MeasurementEditorSaved());
    await settle(bloc);

    expect(bloc.state.status, MeasurementEditorStatus.saved);
    expect(bloc.state.savedRecord?.values, {key: 42.25});
    expect(savedCalls, 1);

    await seed({key: 40});
    final all = await measurements.watchForCustomer(customer.id).first;
    expect(all, hasLength(2));
    expect(all.map((r) => r.notes), contains('Slight left shoulder drop'));
    await bloc.close();
  });
}

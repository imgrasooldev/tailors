import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_core/kit_core.dart';
import 'package:tailorbook/app/database/app_database.dart';
import 'package:tailorbook/core/data/repositories/local_customer_repository.dart';
import 'package:tailorbook/core/data/repositories/local_measurement_repository.dart';
import 'package:tailorbook/core/domain/entities/customer.dart';
import 'package:tailorbook/core/domain/entities/measurement.dart';
import 'package:tailorbook/features/measurements/presentation/history/measurement_history_cubit.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late LocalCustomerRepository customers;
  late LocalMeasurementRepository measurements;
  late FixedClock clock;
  late Customer customer;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    final ids = SequentialIdGenerator();
    clock = FixedClock(DateTime.utc(2026, 12, 2));
    customers = LocalCustomerRepository(db: db, ids: ids, clock: clock);
    measurements = LocalMeasurementRepository(db: db, ids: ids, clock: clock);
    customer = (await customers.saveCustomer(
      const CustomerDraft(name: 'Sara Khan', phone: '0321 7654321'),
    )).valueOrNull!;
  });

  tearDown(() => db.close());

  Future<MeasurementRecord> seed(String garment, double chest) async {
    clock.advance(const Duration(days: 1));
    return (await measurements.save(
      MeasurementDraft(
        customerId: customer.id,
        garmentKey: garment,
        values: {'chest': chest},
      ),
    )).valueOrNull!;
  }

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 50));

  test('lists one garment, newest first, comparing the two newest', () async {
    final v1 = await seed('kameez', 38);
    final v2 = await seed('kameez', 39);
    final v3 = await seed('kameez', 40);
    await seed('shalwar', 10);

    final cubit = MeasurementHistoryCubit(
      customers,
      measurements,
      garmentKey: 'kameez',
    );
    await cubit.start(customer.id);
    await settle();

    expect(cubit.state.status, MeasurementHistoryStatus.ready);
    expect(cubit.state.records.map((r) => r.id), [v3.id, v2.id, v1.id]);
    final (older, newer) = cubit.state.comparison!;
    expect((older.id, newer.id), (v2.id, v3.id));

    // Picking a third version drops the oldest pick.
    cubit.toggle(v1.id);
    expect(cubit.state.selected, [v2.id, v1.id]);
    final (a, b) = cubit.state.comparison!;
    expect((a.id, b.id), (v1.id, v2.id));

    await cubit.delete(v1.id);
    await settle();
    expect(cubit.state.records, hasLength(2));
    expect(cubit.state.selected, isNot(contains(v1.id)));
    await cubit.close();
  });
}

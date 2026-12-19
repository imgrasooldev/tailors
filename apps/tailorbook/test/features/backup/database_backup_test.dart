import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_data/kit_data.dart';
import 'package:tailorbook/app/database/app_database.dart';
import 'package:tailorbook/core/data/repositories/local_customer_repository.dart';
import 'package:tailorbook/core/data/repositories/local_measurement_repository.dart';
import 'package:tailorbook/core/domain/entities/customer.dart';
import 'package:tailorbook/core/domain/entities/measurement.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late LocalCustomerRepository customers;
  late LocalMeasurementRepository measurements;
  final now = DateTime.utc(2026, 12, 4);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    final ids = SequentialIdGenerator();
    customers = LocalCustomerRepository(
      db: db,
      ids: ids,
      clock: FixedClock(now),
    );
    measurements = LocalMeasurementRepository(
      db: db,
      ids: ids,
      clock: FixedClock(now),
    );
  });

  tearDown(() => db.close());

  test('a backup restores the exact data on a fresh device', () async {
    final customer = (await customers.saveCustomer(
      const CustomerDraft(name: 'Keep me', phone: '0300 1112223'),
    )).valueOrNull!;
    await measurements.save(
      MeasurementDraft(
        customerId: customer.id,
        garmentKey: 'kameez',
        values: const {'chest': 40.5},
      ),
    );
    final file = await DatabaseBackup(db).exportJson(now: now);

    final newPhone = AppDatabase(NativeDatabase.memory());
    addTearDown(newPhone.close);
    final result = await DatabaseBackup(newPhone).restoreJson(file);

    // Customer, measurement and the shop profile row (customer counter).
    expect(result.valueOrNull?.rows, 3);
    final restored = await newPhone.select(newPhone.customers).get();
    expect(restored.single.name, 'Keep me');
    final sizes = await newPhone.select(newPhone.measurements).get();
    expect(sizes.single.valuesJson, contains('40.5'));
  });

  test('restore replaces what was there', () async {
    final file = await DatabaseBackup(db).exportJson(now: now); // empty
    await customers.saveCustomer(const CustomerDraft(name: 'Newer'));

    await DatabaseBackup(db).restoreJson(file);

    expect(await db.select(db.customers).get(), isEmpty);
  });

  test('rejects files that are not backups', () async {
    final result = await DatabaseBackup(db).restoreJson('{"hello": 1}');
    expect(result.failureOrNull, isA<ValidationFailure>());
  });
}

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_data/kit_data.dart';
import 'package:tailorbook/app/database/app_database.dart';
import 'package:tailorbook/core/data/repositories/local_customer_repository.dart';
import 'package:tailorbook/core/domain/entities/customer.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('wipeDatabase empties every business table', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final customers = LocalCustomerRepository(
      db: db,
      ids: SequentialIdGenerator(prefix: 'c'),
      clock: FixedClock(DateTime.utc(2026, 12, 4)),
    );
    await customers.saveCustomer(const CustomerDraft(name: 'Private'));
    expect(await db.select(db.customers).get(), hasLength(1));

    await wipeDatabase(db);

    expect(await db.select(db.customers).get(), isEmpty);
    expect(await db.select(db.businessProfiles).get(), isEmpty);
  });
}

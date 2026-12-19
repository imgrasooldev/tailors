import 'package:drift/drift.dart';
import 'package:kit_data/kit_data.dart';

import '../../core/data/local/tailor_tables.dart';

part 'app_database.g.dart';

/// The app's single SQLite database: the shop's whole diary lives here.
///
/// To change the schema: bump [schemaVersion], add a step in `onUpgrade`, run
/// `dart run build_runner build`, and add a migration test
/// (see `docs/database.md`).
@DriftDatabase(
  tables: [
    BusinessProfiles,
    Customers,
    Measurements,
    Orders,
    OrderItems,
    Payments,
    Expenses,
    CustomGarments,
    CustomFields,
    GarmentPreferences,
  ],
)
class AppDatabase extends _$AppDatabase {
  new(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      // Example for the next version:
      // if (from < 2) await migrator.addColumn(customers, customers.photo);
    },
    beforeOpen: (details) async {
      await createSyncTables(this);
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

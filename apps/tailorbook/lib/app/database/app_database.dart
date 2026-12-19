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
    Workers,
    WorkerEntries,
  ],
)
class AppDatabase extends _$AppDatabase {
  new(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        // Karigar wages, rack / waiting-to-collect, express surcharge.
        await migrator.addColumn(orderItems, orderItems.workerId);
        await migrator.addColumn(orderItems, orderItems.workerRate);
        await migrator.addColumn(orderItems, orderItems.stitchedAt);
        await migrator.addColumn(orders, orders.rack);
        await migrator.addColumn(orders, orders.readyAt);
        await migrator.addColumn(
          businessProfiles,
          businessProfiles.expressPercent,
        );
        await migrator.createTable(workers);
        await migrator.createTable(workerEntries);
        await migrator.createIndex(orderItemsWorker);
        await migrator.createIndex(workerEntriesWorker);
        // Pieces already past stitching count as stitched at their last edit.
        await customStatement(
          'UPDATE order_items SET stitched_at = updated_at WHERE stage IN '
          "('finishing', 'trial', 'ready', 'delivered')",
        );
        await customStatement(
          "UPDATE orders SET ready_at = updated_at WHERE status = 'ready'",
        );
      }
    },
    beforeOpen: (details) async {
      await createSyncTables(this);
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}

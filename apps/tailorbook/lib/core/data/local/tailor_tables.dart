import 'package:drift/drift.dart';
import 'package:kit_data/kit_data.dart';

// Every table carries `SyncColumns` (UUID v7 id, UTC timestamps, soft
// delete, version) so the app can move to hybrid sync later with no schema
// migration. Money is integer minor units; measurements are inches; maps and
// lists are JSON text.

@DataClassName('BusinessProfileRow')
class BusinessProfiles extends Table with SyncColumns {
  TextColumn get name => text()();
  TextColumn get ownerName => text().withDefault(const Constant(''))();
  TextColumn get phone => text().withDefault(const Constant(''))();
  TextColumn get whatsapp => text().withDefault(const Constant(''))();
  TextColumn get address => text().withDefault(const Constant(''))();
  TextColumn get countryCode => text().withDefault(const Constant('PK'))();
  TextColumn get currencyCode => text().withDefault(const Constant('PKR'))();
  TextColumn get currencySymbol => text().withDefault(const Constant('Rs'))();
  IntColumn get currencyDecimals => integer().withDefault(const Constant(0))();
  TextColumn get unit => text().withDefault(const Constant('inch'))();
  RealColumn get taxPercent => real().withDefault(const Constant(0))();
  TextColumn get orderPrefix => text().withDefault(const Constant('ORD-'))();
  IntColumn get nextOrderNumber =>
      integer().withDefault(const Constant(1001))();
  IntColumn get nextCustomerNumber =>
      integer().withDefault(const Constant(1))();
  IntColumn get defaultDeliveryDays =>
      integer().withDefault(const Constant(7))();
  TextColumn get invoiceTerms => text().withDefault(const Constant(''))();
  IntColumn get reminderHour => integer().withDefault(const Constant(10))();

  /// v2: express orders add this % to the subtotal.
  IntColumn get expressPercent => integer().withDefault(const Constant(0))();
}

@DataClassName('CustomerRow')
@TableIndex(name: 'customers_updated_at', columns: {#updatedAt})
@TableIndex(name: 'customers_family', columns: {#familyHeadId})
class Customers extends Table with SyncColumns {
  IntColumn get number => integer()();
  TextColumn get name => text().withLength(max: 120)();
  TextColumn get phone => text().withDefault(const Constant(''))();
  TextColumn get whatsapp => text().withDefault(const Constant(''))();
  TextColumn get email => text().withDefault(const Constant(''))();
  TextColumn get gender => text().withDefault(const Constant('unspecified'))();
  TextColumn get address => text().withDefault(const Constant(''))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  BoolColumn get isVip => boolean().withDefault(const Constant(false))();
  DateTimeColumn get birthday => dateTime().nullable()();
  TextColumn get familyHeadId => text().nullable()();
  TextColumn get relation => text().withDefault(const Constant(''))();
}

@DataClassName('MeasurementRow')
@TableIndex(name: 'measurements_customer', columns: {#customerId, #takenAt})
class Measurements extends Table with SyncColumns {
  TextColumn get customerId => text()();
  TextColumn get garmentKey => text()();

  /// JSON object: field key → inches.
  TextColumn get valuesJson => text()();
  TextColumn get fit => text().withDefault(const Constant('regular'))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  DateTimeColumn get takenAt => dateTime()();
}

@DataClassName('OrderRow')
@TableIndex(name: 'orders_customer', columns: {#customerId})
@TableIndex(name: 'orders_due', columns: {#dueAt})
class Orders extends Table with SyncColumns {
  TextColumn get number => text()();
  TextColumn get customerId => text()();
  TextColumn get status => text()();
  DateTimeColumn get bookedAt => dateTime()();
  DateTimeColumn get trialAt => dateTime().nullable()();
  DateTimeColumn get dueAt => dateTime()();
  DateTimeColumn get deliveredAt => dateTime().nullable()();
  BoolColumn get isExpress => boolean().withDefault(const Constant(false))();
  IntColumn get discount => integer().withDefault(const Constant(0))();
  IntColumn get surcharge => integer().withDefault(const Constant(0))();
  RealColumn get taxPercent => real().withDefault(const Constant(0))();
  TextColumn get notes => text().withDefault(const Constant(''))();

  /// v2: where the finished order hangs (rack / shelf number).
  TextColumn get rack => text().withDefault(const Constant(''))();

  /// v2: when every piece first became ready (for "waiting to collect").
  DateTimeColumn get readyAt => dateTime().nullable()();
}

@DataClassName('OrderItemRow')
@TableIndex(name: 'order_items_order', columns: {#orderId})
@TableIndex(name: 'order_items_stage', columns: {#stage})
@TableIndex(name: 'order_items_worker', columns: {#workerId})
class OrderItems extends Table with SyncColumns {
  TextColumn get orderId => text()();
  IntColumn get position => integer().withDefault(const Constant(0))();
  TextColumn get garmentKey => text()();
  TextColumn get garmentName => text()();
  IntColumn get quantity => integer().withDefault(const Constant(1))();
  IntColumn get unitPrice => integer().withDefault(const Constant(0))();
  TextColumn get measurementsJson => text().withDefault(const Constant('{}'))();
  TextColumn get fit => text().withDefault(const Constant('regular'))();
  TextColumn get stylesJson => text().withDefault(const Constant('{}'))();
  TextColumn get fabricSource =>
      text().withDefault(const Constant('customer'))();
  TextColumn get fabricNotes => text().withDefault(const Constant(''))();
  TextColumn get notes => text().withDefault(const Constant(''))();
  TextColumn get stage => text().withDefault(const Constant('received'))();

  /// v2: the karigar stitching this piece, and their rate per piece
  /// (minor units) fixed when assigned.
  TextColumn get workerId => text().nullable()();
  IntColumn get workerRate => integer().withDefault(const Constant(0))();

  /// v2: when the piece first left stitching — the karigar earns it then.
  DateTimeColumn get stitchedAt => dateTime().nullable()();
}

@DataClassName('PaymentRow')
@TableIndex(name: 'payments_order', columns: {#orderId})
@TableIndex(name: 'payments_paid_at', columns: {#paidAt})
class Payments extends Table with SyncColumns {
  TextColumn get customerId => text()();
  TextColumn get orderId => text().nullable()();
  IntColumn get amount => integer()();
  TextColumn get method => text().withDefault(const Constant('cash'))();
  TextColumn get kind => text().withDefault(const Constant('payment'))();
  DateTimeColumn get paidAt => dateTime()();
  TextColumn get note => text().withDefault(const Constant(''))();
}

@DataClassName('ExpenseRow')
@TableIndex(name: 'expenses_spent_at', columns: {#spentAt})
class Expenses extends Table with SyncColumns {
  TextColumn get category => text()();
  IntColumn get amount => integer()();
  DateTimeColumn get spentAt => dateTime()();
  TextColumn get note => text().withDefault(const Constant(''))();
}

/// Garments the shop created. `id` is the garment key (`custom.<uuid>`).
@DataClassName('CustomGarmentRow')
class CustomGarments extends Table with SyncColumns {
  TextColumn get name => text()();
  TextColumn get category => text().withDefault(const Constant('custom'))();
  TextColumn get audience => text().withDefault(const Constant('unisex'))();
  TextColumn get fieldKeysJson => text().withDefault(const Constant('[]'))();
  TextColumn get styleKeysJson => text().withDefault(const Constant('[]'))();
}

/// Measurement fields the shop created. `id` is the field key.
@DataClassName('CustomFieldRow')
class CustomFields extends Table with SyncColumns {
  TextColumn get name => text()();
  TextColumn get region => text().withDefault(const Constant('other'))();
}

/// Price / visibility / extra fields per garment. `id` is the garment key.
@DataClassName('GarmentPreferenceRow')
class GarmentPreferences extends Table with SyncColumns {
  IntColumn get price => integer().withDefault(const Constant(0))();
  BoolColumn get hidden => boolean().withDefault(const Constant(false))();
  TextColumn get extraFieldKeysJson =>
      text().withDefault(const Constant('[]'))();
}

/// v2: karigars (workers) paid per piece.
@DataClassName('WorkerRow')
class Workers extends Table with SyncColumns {
  TextColumn get name => text().withLength(max: 120)();
  TextColumn get phone => text().withDefault(const Constant(''))();
  TextColumn get skill => text().withDefault(const Constant(''))();

  /// Garment key → default rate per piece (minor units).
  TextColumn get ratesJson => text().withDefault(const Constant('{}'))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get notes => text().withDefault(const Constant(''))();
}

/// v2: money moving between the shop and a karigar (advance, payout,
/// bonus, deduction). Earnings come from stitched pieces, not from here.
@DataClassName('WorkerEntryRow')
@TableIndex(name: 'worker_entries_worker', columns: {#workerId, #at})
class WorkerEntries extends Table with SyncColumns {
  TextColumn get workerId => text()();
  TextColumn get kind => text()();
  IntColumn get amount => integer()();
  DateTimeColumn get at => dateTime()();
  TextColumn get note => text().withDefault(const Constant(''))();
}

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_core/kit_core.dart';
import 'package:tailorbook/app/database/app_database.dart';
import 'package:tailorbook/core/data/repositories/local_business_repository.dart';
import 'package:tailorbook/core/data/repositories/local_customer_repository.dart';
import 'package:tailorbook/core/data/repositories/local_garment_repository.dart';
import 'package:tailorbook/core/data/repositories/local_measurement_repository.dart';
import 'package:tailorbook/core/data/repositories/local_order_repository.dart';
import 'package:tailorbook/core/domain/catalog/measurement_fields.dart';
import 'package:tailorbook/core/domain/entities/business_profile.dart';
import 'package:tailorbook/core/domain/entities/customer.dart';
import 'package:tailorbook/core/domain/entities/garment_settings.dart';
import 'package:tailorbook/core/domain/entities/measurement.dart';
import 'package:tailorbook/core/domain/entities/order.dart';
import 'package:tailorbook/core/domain/entities/payment.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late LocalCustomerRepository customers;
  late LocalMeasurementRepository measurements;
  late LocalOrderRepository orders;
  late LocalBusinessRepository business;
  late LocalGarmentRepository garments;
  final now = DateTime.utc(2026, 12, 19, 9);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    final ids = SequentialIdGenerator();
    final clock = FixedClock(now);
    customers = LocalCustomerRepository(db: db, ids: ids, clock: clock);
    measurements = LocalMeasurementRepository(db: db, ids: ids, clock: clock);
    orders = LocalOrderRepository(db: db, ids: ids, clock: clock);
    business = LocalBusinessRepository(db, clock);
    garments = LocalGarmentRepository(db: db, ids: ids, clock: clock);
  });

  tearDown(() => db.close());

  Future<Customer> addCustomer([String name = 'Ali Raza']) async =>
      (await customers.saveCustomer(
        CustomerDraft(name: name, phone: '0300 1234567'),
      )).valueOrNull!;

  group('customers', () {
    test('get sequential numbers and C-codes', () async {
      final a = await addCustomer();
      final b = await addCustomer('Sara');
      expect(a.code, 'C-0001');
      expect(b.code, 'C-0002');
    });

    test('editing keeps the number', () async {
      final a = await addCustomer();
      final edited = await customers.saveCustomer(
        CustomerDraft.fromCustomer(a).copyWith(name: 'Ali R.'),
      );
      expect(edited.valueOrNull?.number, a.number);
      expect(edited.valueOrNull?.name, 'Ali R.');
    });

    test('search by name, phone digits and code', () async {
      await addCustomer();
      await addCustomer('Sara Khan');
      expect((await customers.watchCustomers(query: 'sara').first).length, 1);
      expect(
        (await customers.watchCustomers(query: '1234567').first).length,
        2,
      );
      expect(
        (await customers.watchCustomers(query: 'C-0002').first).single.name,
        'Sara Khan',
      );
    });

    test('duplicate phone found across formats', () async {
      final a = await addCustomer();
      final dupes = await customers.findByPhone('+92 300 1234567');
      expect(dupes.valueOrNull?.single.id, a.id);
      final none = await customers.findByPhone(
        '+92 300 1234567',
        exceptId: a.id,
      );
      expect(none.valueOrNull, isEmpty);
    });

    test('empty name is rejected', () async {
      final result = await customers.saveCustomer(
        const CustomerDraft(name: ' '),
      );
      expect(result.failureOrNull, isA<ValidationFailure>());
    });

    test('deleted customers disappear from lists', () async {
      final a = await addCustomer();
      await customers.deleteCustomer(a.id);
      expect(await customers.watchCustomers().first, isEmpty);
      expect(
        (await customers.getCustomer(a.id)).failureOrNull,
        isA<NotFoundFailure>(),
      );
    });
  });

  group('measurements', () {
    test('every save is a new version; latest wins', () async {
      final c = await addCustomer();
      await measurements.save(
        MeasurementDraft(
          customerId: c.id,
          garmentKey: 'kameez',
          values: const {'chest': 40},
        ),
      );
      await measurements.save(
        MeasurementDraft(
          customerId: c.id,
          garmentKey: 'kameez',
          values: const {'chest': 41.5, 'neck': 0},
        ),
      );
      final all = await measurements.watchForCustomer(c.id).first;
      expect(all, hasLength(2));
      final latest = (await measurements.latest(c.id, 'kameez')).valueOrNull!;
      expect(latest.values, {'chest': 41.5}); // zero values are dropped
    });

    test('empty measurements are rejected', () async {
      final result = await measurements.save(
        const MeasurementDraft(
          customerId: 'x',
          garmentKey: 'kameez',
          values: {},
        ),
      );
      expect(result.failureOrNull, isA<ValidationFailure>());
    });
  });

  group('orders', () {
    OrderDraft draft(String customerId, {int advance = 0}) => OrderDraft(
      customerId: customerId,
      bookedAt: now,
      dueAt: now.add(const Duration(days: 7)),
      advance: advance,
      discount: 100,
      taxPercent: 10,
      items: const [
        OrderItemDraft(
          garmentKey: 'shalwar_kameez',
          garmentName: 'Shalwar Kameez',
          quantity: 2,
          unitPrice: 1500,
          measurements: {'chest': 40},
          styles: {'collar': 'ban'},
        ),
      ],
    );

    test('numbers, totals and advance payment', () async {
      final c = await addCustomer();
      final order = (await orders.saveOrder(draft(c.id, advance: 1000)))
          .valueOrNull!;
      expect(order.number, 'ORD-1001');
      expect(order.totals.subtotal, 3000);
      expect(order.totals.total, 3190); // (3000 - 100) + 10%
      expect(order.paid, 1000);
      expect(order.balance, 2190);
      expect(order.customerName, 'Ali Raza');
      expect(order.items.single.styles, {'collar': 'ban'});

      final second = (await orders.saveOrder(draft(c.id))).valueOrNull!;
      expect(second.number, 'ORD-1002');
    });

    test('status follows the slowest piece', () async {
      final c = await addCustomer();
      final order = (await orders.saveOrder(draft(c.id))).valueOrNull!;
      final piece = order.items.single;

      await orders.setItemStage(piece.id, ProductionStage.stitching);
      expect(
        (await orders.getOrder(order.id)).valueOrNull?.status,
        OrderStatus.inProgress,
      );

      await orders.setItemStage(piece.id, ProductionStage.ready);
      expect(
        (await orders.getOrder(order.id)).valueOrNull?.status,
        OrderStatus.ready,
      );
      expect(await orders.watchProduction().first, hasLength(1));

      await orders.markDelivered(order.id);
      final delivered = (await orders.getOrder(order.id)).valueOrNull!;
      expect(delivered.status, OrderStatus.delivered);
      expect(delivered.deliveredAt, now);
      expect(await orders.watchProduction().first, isEmpty);
    });

    test(
      'editing keeps stages of kept pieces and drops removed ones',
      () async {
        final c = await addCustomer();
        final order = (await orders.saveOrder(draft(c.id))).valueOrNull!;
        await orders.setItemStage(
          order.items.single.id,
          ProductionStage.cutting,
        );

        final kept = OrderItemDraft.fromItem(order.items.single)
            .copyWith(quantity: 3);
        final edited = (await orders.saveOrder(
          OrderDraft(
            id: order.id,
            customerId: c.id,
            bookedAt: order.bookedAt,
            dueAt: order.dueAt,
            items: [
              kept,
              const OrderItemDraft(
                garmentKey: 'waistcoat',
                garmentName: 'Waistcoat',
                unitPrice: 2000,
              ),
            ],
          ),
        )).valueOrNull!;
        expect(edited.number, order.number);
        expect(edited.items, hasLength(2));
        expect(edited.items.first.stage, ProductionStage.cutting);
        expect(edited.items.first.quantity, 3);
        expect(edited.items.last.stage, ProductionStage.received);
      },
    );

    test('payments and refunds change the balance', () async {
      final c = await addCustomer();
      final order = (await orders.saveOrder(draft(c.id))).valueOrNull!;
      await orders.addPayment(
        PaymentDraft(
          customerId: c.id,
          orderId: order.id,
          amount: 3190,
          paidAt: now,
        ),
      );
      await orders.addPayment(
        PaymentDraft(
          customerId: c.id,
          orderId: order.id,
          amount: 190,
          kind: PaymentKind.refund,
          paidAt: now,
        ),
      );
      final paid = (await orders.getOrder(order.id)).valueOrNull!;
      expect(paid.paid, 3000);
      expect(paid.balance, 190);
      expect(await orders.watchPayments(customerId: c.id).first, hasLength(2));
    });

    test('a due date before booking is rejected', () async {
      final result = await orders.saveOrder(
        OrderDraft(
          customerId: 'c',
          bookedAt: now,
          dueAt: now.subtract(const Duration(days: 2)),
          items: const [OrderItemDraft(garmentKey: 'k', garmentName: 'K')],
        ),
      );
      expect(
        (result.failureOrNull! as ValidationFailure).fieldErrors['dueAt'],
        OrderDraft.dueBeforeBooking,
      );
    });

    test('deleting an order hides it and its payments', () async {
      final c = await addCustomer();
      final order = (await orders.saveOrder(draft(c.id, advance: 500)))
          .valueOrNull!;
      await orders.deleteOrder(order.id);
      expect(await orders.watchOrders().first, isEmpty);
      expect(await orders.watchPayments().first, isEmpty);
    });
  });

  group('business profile', () {
    test('saving does not reset counters', () async {
      await addCustomer(); // creates the row, counter → 2
      await business.saveProfile(
        const BusinessProfile(name: 'Royal Tailors', unit: MeasurementUnit.cm),
      );
      final profile = (await business.getProfile()).valueOrNull!;
      expect(profile.name, 'Royal Tailors');
      expect(profile.unit, MeasurementUnit.cm);
      expect(profile.nextCustomerNumber, 2);
    });
  });

  group('garment catalog', () {
    test('prices, hidden garments, custom garments and fields', () async {
      final field = (await garments.addCustomField(
        'Kalai',
        BodyRegion.arm,
      )).valueOrNull!;
      await garments.savePreference(
        GarmentPreference(
          garmentKey: 'kameez',
          price: 1200,
          extraFieldKeys: [field.key],
        ),
      );
      await garments.savePreference(
        const GarmentPreference(garmentKey: 'jeans', hidden: true),
      );

      final catalog = await garments.watchCatalog().first;
      expect(catalog.priceOf('kameez'), 1200);
      expect(catalog.garment('kameez')!.fieldKeys.last, field.key);
      expect(catalog.field(field.key)?.name.en, 'Kalai');
      expect(catalog.visible.any((g) => g.key == 'jeans'), isFalse);
      expect(catalog.all.any((g) => g.key == 'jeans'), isTrue);
    });
  });
}

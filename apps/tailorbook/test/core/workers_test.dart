import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_core/kit_core.dart';
import 'package:tailorbook/app/database/app_database.dart';
import 'package:tailorbook/core/data/repositories/local_customer_repository.dart';
import 'package:tailorbook/core/data/repositories/local_order_repository.dart';
import 'package:tailorbook/core/data/repositories/local_worker_repository.dart';
import 'package:tailorbook/core/domain/entities/customer.dart';
import 'package:tailorbook/core/domain/entities/order.dart';
import 'package:tailorbook/core/domain/entities/worker.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late LocalCustomerRepository customers;
  late LocalOrderRepository orders;
  late LocalWorkerRepository workers;
  final now = DateTime.utc(2026, 12, 19, 9);

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    final ids = SequentialIdGenerator();
    final clock = FixedClock(now);
    customers = LocalCustomerRepository(db: db, ids: ids, clock: clock);
    orders = LocalOrderRepository(db: db, ids: ids, clock: clock);
    workers = LocalWorkerRepository(db: db, ids: ids, clock: clock);
  });

  tearDown(() => db.close());

  Future<Order> addOrder({int qty = 2}) async {
    final c = (await customers.saveCustomer(const CustomerDraft(name: 'Ali')))
        .valueOrNull!;
    return (await orders.saveOrder(
      OrderDraft(
        customerId: c.id,
        bookedAt: now,
        dueAt: now.add(const Duration(days: 7)),
        items: [
          OrderItemDraft(
            garmentKey: 'shalwar_kameez',
            garmentName: 'Shalwar Kameez',
            quantity: qty,
            unitPrice: 3500,
          ),
        ],
      ),
    )).valueOrNull!;
  }

  Future<Worker> addWorker() async => (await workers.saveWorker(
    const WorkerDraft(name: 'Rashid Karigar', rates: {'shalwar_kameez': 600}),
  )).valueOrNull!;

  test('empty name is rejected', () async {
    final r = await workers.saveWorker(const WorkerDraft(name: ' '));
    expect(r.failureOrNull, isA<ValidationFailure>());
  });

  test('a piece is earned only once it leaves stitching', () async {
    final w = await addWorker();
    final order = await addOrder();
    final item = order.items.single;
    await workers.assign(item.id, w.id, rate: w.rateFor(item.garmentKey));

    var account = (await workers.watchAccount(w.id).first)!;
    expect(account.piecesInHand, 2);
    expect(account.earned, 0);

    await orders.setItemStage(item.id, ProductionStage.stitching);
    expect((await workers.watchAccount(w.id).first)!.earned, 0);

    await orders.setItemStage(item.id, ProductionStage.finishing);
    account = (await workers.watchAccount(w.id).first)!;
    expect(account.earned, 1200);
    expect(account.piecesDone, 2);
    expect(account.piecesInHand, 0);

    // Moved back to stitching: the credit goes away again.
    await orders.setItemStage(item.id, ProductionStage.stitching);
    expect((await workers.watchAccount(w.id).first)!.earned, 0);
  });

  test('advances and payouts reduce the balance, bonus adds', () async {
    final w = await addWorker();
    final order = await addOrder();
    await workers.assign(order.items.single.id, w.id, rate: 600);
    await orders.markDelivered(order.id);
    for (final (kind, amount) in [
      (WorkerEntryKind.advance, 500),
      (WorkerEntryKind.bonus, 100),
      (WorkerEntryKind.payout, 300),
    ]) {
      await workers.addEntry(
        WorkerEntryDraft(workerId: w.id, kind: kind, amount: amount, at: now),
      );
    }
    final account = (await workers.watchAccount(w.id).first)!;
    expect(account.earned, 1200);
    expect(account.balance, 1200 - 500 + 100 - 300);
  });

  test('jobs list shows pieces in hand, then stitched', () async {
    final w = await addWorker();
    final a = await addOrder();
    final b = await addOrder(qty: 1);
    await workers.assign(a.items.single.id, w.id, rate: 600);
    await workers.assign(b.items.single.id, w.id, rate: 600);
    await orders.setItemStage(a.items.single.id, ProductionStage.ready);
    final jobs = await workers.watchJobs(w.id).first;
    expect(jobs.map((j) => j.isStitched), [false, true]);
    expect(jobs.last.amount, 1200);
  });

  test('cancelled orders do not pay the karigar', () async {
    final w = await addWorker();
    final order = await addOrder();
    await workers.assign(order.items.single.id, w.id, rate: 600);
    await orders.setItemStage(order.items.single.id, ProductionStage.ready);
    await orders.cancelOrder(order.id);
    expect((await workers.watchAccount(w.id).first)!.earned, 0);
  });

  test('deleting a karigar unassigns unstitched pieces', () async {
    final w = await addWorker();
    final order = await addOrder();
    await workers.assign(order.items.single.id, w.id, rate: 600);
    await workers.deleteWorker(w.id);
    final reloaded = (await orders.getOrder(order.id)).valueOrNull!;
    expect(reloaded.items.single.workerId, isNull);
    expect(await workers.watchAccounts().first, isEmpty);
  });

  test('ready orders remember when they became ready, and a rack', () async {
    final order = await addOrder();
    await orders.setItemStage(order.items.single.id, ProductionStage.ready);
    await orders.setRack(order.id, ' B-12 ');
    final ready = (await orders.getOrder(order.id)).valueOrNull!;
    expect(ready.status, OrderStatus.ready);
    expect(ready.readyAt, now);
    expect(ready.rack, 'B-12');
    expect(ready.daysWaiting(now.add(const Duration(days: 3))), 3);
  });

  test('a v1 database upgrades to v2 and keeps its data', () async {
    final dir = await Directory.systemTemp.createTemp('tb_migration');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/v1.sqlite');

    // Build the current schema, then strip it back to v1.
    const insertOrder =
        'INSERT INTO orders (id, created_at, updated_at, number, customer_id, '
        "status, booked_at, due_at) VALUES ('o1', "
        "'2026-12-01T00:00:00.000Z', '2026-12-02T00:00:00.000Z', "
        "'ORD-1001', 'c1', 'ready', '2026-12-01T00:00:00.000Z', "
        "'2026-12-08T00:00:00.000Z')";
    const insertItem =
        'INSERT INTO order_items (id, created_at, updated_at, order_id, '
        "garment_key, garment_name, stage) VALUES ('i1', "
        "'2026-12-01T00:00:00.000Z', '2026-12-02T00:00:00.000Z', 'o1', "
        "'kurta', 'Kurta', 'ready')";
    final fresh = AppDatabase(NativeDatabase(file));
    for (final sql in [
      'DROP INDEX order_items_worker',
      'DROP INDEX worker_entries_worker',
      'DROP TABLE workers',
      'DROP TABLE worker_entries',
      'ALTER TABLE order_items DROP COLUMN worker_id',
      'ALTER TABLE order_items DROP COLUMN worker_rate',
      'ALTER TABLE order_items DROP COLUMN stitched_at',
      'ALTER TABLE orders DROP COLUMN rack',
      'ALTER TABLE orders DROP COLUMN ready_at',
      'ALTER TABLE business_profiles DROP COLUMN express_percent',
      insertOrder,
      insertItem,
      'PRAGMA user_version = 1',
    ]) {
      await fresh.customStatement(sql);
    }
    await fresh.close();

    final upgraded = AppDatabase(NativeDatabase(file));
    addTearDown(upgraded.close);
    final repo = LocalOrderRepository(
      db: upgraded,
      ids: SequentialIdGenerator(),
      clock: FixedClock(now),
    );
    final order = (await repo.getOrder('o1')).valueOrNull!;
    expect(order.rack, '');
    expect(order.readyAt, isNotNull);
    expect(order.items.single.stitchedAt, isNotNull);
    expect(order.items.single.workerId, isNull);
    final w = await LocalWorkerRepository(
      db: upgraded,
      ids: SequentialIdGenerator(),
      clock: FixedClock(now),
    ).saveWorker(const WorkerDraft(name: 'New'));
    expect(w.isOk, isTrue);
  });
}

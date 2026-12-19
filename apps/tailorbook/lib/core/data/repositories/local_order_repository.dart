import 'package:drift/drift.dart';
import 'package:kit_core/kit_core.dart';

import '../../../app/database/app_database.dart';
import '../../domain/entities/measurement.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/payment.dart';
import '../../domain/repositories/order_repository.dart';
import '../local/codecs.dart';
import 'local_business_repository.dart';

/// Orders, their pieces and payments. Every list is a live query: moving a
/// piece on the workshop board updates the dashboard and the order screen.
class LocalOrderRepository implements OrderRepository {
  new({required this._db, required this._ids, required this._clock});

  final AppDatabase _db;
  final IdGenerator _ids;
  final Clock _clock;

  /// Re-runs [load] whenever any order-related table changes.
  Stream<T> _live<T>(Future<T> Function() load) => _db
      .customSelect(
        'SELECT 1',
        readsFrom: {_db.orders, _db.orderItems, _db.payments, _db.customers},
      )
      .watch()
      .asyncMap((_) => load());

  @override
  Stream<List<Order>> watchOrders({
    Set<OrderStatus>? statuses,
    String? customerId,
    String query = '',
  }) => _live(() async {
    final select = _db.select(_db.orders)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm.desc(t.bookedAt),
        (t) => OrderingTerm.desc(t.createdAt),
      ]);
    if (statuses != null && statuses.isNotEmpty) {
      select.where((t) => t.status.isIn(statuses.map((s) => s.name)));
    }
    if (customerId != null) {
      select.where((t) => t.customerId.equals(customerId));
    }
    var orders = await _assemble(await select.get());
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty) {
      orders = orders
          .where(
            (o) =>
                o.number.toLowerCase().contains(q) ||
                o.customerName.toLowerCase().contains(q) ||
                o.customerPhone.contains(q),
          )
          .toList();
    }
    return orders;
  });

  @override
  Stream<Order?> watchOrder(String id) => _live(() async {
    final rows = await (_db.select(
      _db.orders,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).get();
    final orders = await _assemble(rows);
    return orders.firstOrNull;
  });

  @override
  Future<Result<Order>> getOrder(String id) async {
    final found = await storage(() async {
      final rows = await (_db.select(
        _db.orders,
      )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).get();
      return (await _assemble(rows)).firstOrNull;
    });
    return switch (found) {
      Ok(value: final order?) => Result.ok(order),
      Ok() => const Result.err(NotFoundFailure()),
      Err(:final failure) => Result.err(failure),
    };
  }

  @override
  Future<Result<Order>> saveOrder(OrderDraft d) async {
    if (d.validate() case final failure?) return Result.err(failure);
    final saved = await storage(
      () => _db.transaction(() async {
        final now = _clock.nowUtc();
        final id = d.id ?? _ids.newId();
        final existing = d.isNew
            ? null
            : await (_db.select(
                _db.orders,
              )..where((t) => t.id.equals(id))).getSingleOrNull();
        final oldItems = existing == null
            ? const <OrderItemRow>[]
            : await (_db.select(_db.orderItems)
                    ..where((t) => t.orderId.equals(id) & t.deletedAt.isNull()))
                  .get();
        final oldStages = {for (final i in oldItems) i.id: i.stage};

        // Pieces removed from the order become tombstones.
        final keptIds = d.items.map((i) => i.id).whereType<String>().toSet();
        for (final old in oldItems.where((i) => !keptIds.contains(i.id))) {
          await (_db.update(
            _db.orderItems,
          )..where((t) => t.id.equals(old.id))).write(
            OrderItemsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
          );
        }

        final stages = <ProductionStage>[];
        for (final (index, item) in d.items.indexed) {
          final itemId = item.id ?? _ids.newId();
          final stage = Codecs.enumByName(
            ProductionStage.values,
            oldStages[itemId] ?? ProductionStage.received.name,
            ProductionStage.received,
          );
          stages.add(stage);
          await _db
              .into(_db.orderItems)
              .insertOnConflictUpdate(
                OrderItemsCompanion.insert(
                  id: itemId,
                  createdAt: now,
                  updatedAt: now,
                  orderId: id,
                  position: Value(index),
                  garmentKey: item.garmentKey,
                  garmentName: item.garmentName,
                  quantity: Value(item.quantity),
                  unitPrice: Value(item.unitPrice),
                  measurementsJson: Value(
                    Codecs.encodeDoubles(item.measurements),
                  ),
                  fit: Value(item.fit.name),
                  stylesJson: Value(Codecs.encodeStrings(item.styles)),
                  fabricSource: Value(item.fabricSource.name),
                  fabricNotes: Value(item.fabricNotes.trim()),
                  notes: Value(item.notes.trim()),
                  stage: Value(stage.name),
                ),
              );
        }

        final status = existing?.status == OrderStatus.cancelled.name
            ? OrderStatus.cancelled
            : OrderStatus.fromStages(stages);
        await _db
            .into(_db.orders)
            .insertOnConflictUpdate(
              OrdersCompanion.insert(
                id: id,
                createdAt: existing?.createdAt ?? now,
                updatedAt: now,
                number:
                    existing?.number ??
                    await Counters(_db, _clock).nextOrderNumber(),
                customerId: d.customerId,
                status: status.name,
                bookedAt: d.bookedAt.toUtc(),
                trialAt: Value(d.trialAt?.toUtc()),
                dueAt: d.dueAt.toUtc(),
                deliveredAt: Value(existing?.deliveredAt),
                isExpress: Value(d.isExpress),
                discount: Value(d.discount),
                surcharge: Value(d.surcharge),
                taxPercent: Value(d.taxPercent),
                notes: Value(d.notes.trim()),
              ),
            );

        if (d.isNew && d.advance > 0) {
          await _insertPayment(
            PaymentDraft(
              customerId: d.customerId,
              orderId: id,
              amount: d.advance,
              method: d.advanceMethod,
              kind: PaymentKind.advance,
              paidAt: now,
            ),
            now,
          );
        }
        return id;
      }),
    );
    return switch (saved) {
      Ok(value: final id) => await getOrder(id),
      Err(:final failure) => Result.err(failure),
    };
  }

  @override
  Future<Result<void>> setItemStage(String itemId, ProductionStage stage) =>
      storage(
        () => _db.transaction(() async {
          final now = _clock.nowUtc();
          final item = await (_db.select(
            _db.orderItems,
          )..where((t) => t.id.equals(itemId))).getSingle();
          // The karigar earns a piece once it leaves stitching; moving it
          // back before that takes the credit away again.
          final stitched = stage.index > ProductionStage.stitching.index;
          await (_db.update(
            _db.orderItems,
          )..where((t) => t.id.equals(itemId))).write(
            OrderItemsCompanion(
              stage: Value(stage.name),
              stitchedAt: Value(stitched ? (item.stitchedAt ?? now) : null),
              updatedAt: Value(now),
            ),
          );
          await _refreshStatus(item.orderId, now);
        }),
      );

  @override
  Future<Result<void>> markDelivered(String orderId) => storage(
    () => _db.transaction(() async {
      final now = _clock.nowUtc();
      await (_db.update(_db.orderItems)..where(
            (t) =>
                t.orderId.equals(orderId) &
                t.deletedAt.isNull() &
                t.stitchedAt.isNull(),
          ))
          .write(OrderItemsCompanion(stitchedAt: Value(now)));
      await (_db.update(
        _db.orderItems,
      )..where((t) => t.orderId.equals(orderId) & t.deletedAt.isNull())).write(
        OrderItemsCompanion(
          stage: Value(ProductionStage.delivered.name),
          updatedAt: Value(now),
        ),
      );
      await (_db.update(_db.orders)..where((t) => t.id.equals(orderId))).write(
        OrdersCompanion(
          status: Value(OrderStatus.delivered.name),
          deliveredAt: Value(now),
          updatedAt: Value(now),
        ),
      );
    }),
  );

  @override
  Future<Result<void>> setRack(String orderId, String rack) => storage(
    () async {
      await (_db.update(_db.orders)..where((t) => t.id.equals(orderId))).write(
        OrdersCompanion(
          rack: Value(rack.trim()),
          updatedAt: Value(_clock.nowUtc()),
        ),
      );
    },
  );

  @override
  Future<Result<void>> cancelOrder(String orderId) => storage(() async {
    final now = _clock.nowUtc();
    await (_db.update(_db.orders)..where((t) => t.id.equals(orderId))).write(
      OrdersCompanion(
        status: Value(OrderStatus.cancelled.name),
        updatedAt: Value(now),
      ),
    );
  });

  @override
  Future<Result<void>> deleteOrder(String orderId) => storage(
    () => _db.transaction(() async {
      final now = _clock.nowUtc();
      final tombstone = (Value<DateTime?>(now), Value(now));
      await (_db.update(_db.orders)..where((t) => t.id.equals(orderId))).write(
        OrdersCompanion(deletedAt: tombstone.$1, updatedAt: tombstone.$2),
      );
      await (_db.update(
        _db.orderItems,
      )..where((t) => t.orderId.equals(orderId))).write(
        OrderItemsCompanion(deletedAt: tombstone.$1, updatedAt: tombstone.$2),
      );
      await (_db.update(
        _db.payments,
      )..where((t) => t.orderId.equals(orderId))).write(
        PaymentsCompanion(deletedAt: tombstone.$1, updatedAt: tombstone.$2),
      );
    }),
  );

  @override
  Stream<List<ProductionCard>> watchProduction() => _live(() async {
    final orders =
        await (_db.select(_db.orders)..where(
              (t) =>
                  t.deletedAt.isNull() &
                  t.status.isNotIn([
                    OrderStatus.delivered.name,
                    OrderStatus.cancelled.name,
                  ]),
            ))
            .get();
    final assembled = await _assemble(orders);
    final cards = [
      for (final order in assembled)
        for (final item in order.items)
          if (item.stage != ProductionStage.delivered)
            ProductionCard(
              item: item,
              orderId: order.id,
              orderNumber: order.number,
              customerName: order.customerName,
              dueAt: order.dueAt,
              isExpress: order.isExpress,
            ),
    ]..sort((a, b) => a.dueAt.compareTo(b.dueAt));
    return cards;
  });

  @override
  Stream<List<Payment>> watchPayments({
    String? orderId,
    String? customerId,
    DateTime? from,
    DateTime? to,
  }) {
    final select = _db.select(_db.payments)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.desc(t.paidAt)]);
    if (orderId != null) select.where((t) => t.orderId.equals(orderId));
    if (customerId != null) {
      select.where((t) => t.customerId.equals(customerId));
    }
    if (from != null) {
      select.where((t) => t.paidAt.isBiggerOrEqualValue(from.toUtc()));
    }
    if (to != null) {
      select.where((t) => t.paidAt.isSmallerThanValue(to.toUtc()));
    }
    return select.watch().map((rows) => rows.map(_payment).toList());
  }

  @override
  Future<Result<Payment>> addPayment(PaymentDraft d) async {
    if (d.validate() case final failure?) return Result.err(failure);
    return await storage(() => _insertPayment(d, _clock.nowUtc()));
  }

  @override
  Future<Result<void>> deletePayment(String id) => storage(() async {
    final now = _clock.nowUtc();
    await (_db.update(_db.payments)..where((t) => t.id.equals(id))).write(
      PaymentsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  });

  Future<Payment> _insertPayment(PaymentDraft d, DateTime now) async {
    final payment = Payment(
      id: _ids.newId(),
      customerId: d.customerId,
      orderId: d.orderId,
      amount: d.amount,
      method: d.method,
      kind: d.kind,
      paidAt: d.paidAt.toUtc(),
      note: d.note.trim(),
    );
    await _db
        .into(_db.payments)
        .insert(
          PaymentsCompanion.insert(
            id: payment.id,
            createdAt: now,
            updatedAt: now,
            customerId: payment.customerId,
            orderId: Value(payment.orderId),
            amount: payment.amount,
            method: Value(payment.method.name),
            kind: Value(payment.kind.name),
            paidAt: payment.paidAt,
            note: Value(payment.note),
          ),
        );
    return payment;
  }

  /// Order status follows its slowest piece (unless cancelled).
  Future<void> _refreshStatus(String orderId, DateTime now) async {
    final order = await (_db.select(
      _db.orders,
    )..where((t) => t.id.equals(orderId))).getSingle();
    if (order.status == OrderStatus.cancelled.name) return;
    final items = await (_db.select(
      _db.orderItems,
    )..where((t) => t.orderId.equals(orderId) & t.deletedAt.isNull())).get();
    final status = OrderStatus.fromStages(
      items.map(
        (i) => Codecs.enumByName(
          ProductionStage.values,
          i.stage,
          ProductionStage.received,
        ),
      ),
    );
    await (_db.update(_db.orders)..where((t) => t.id.equals(orderId))).write(
      OrdersCompanion(
        status: Value(status.name),
        deliveredAt: Value(status == OrderStatus.delivered ? now : null),
        // Keeps the first "ready" time so waiting days don't reset.
        readyAt: Value(switch (status) {
          OrderStatus.ready || OrderStatus.delivered => order.readyAt ?? now,
          _ => null,
        }),
        updatedAt: Value(now),
      ),
    );
  }

  /// Loads pieces, payments and customer names for [rows] in three queries.
  Future<List<Order>> _assemble(List<OrderRow> rows) async {
    if (rows.isEmpty) return const [];
    final ids = rows.map((r) => r.id).toList();
    final items =
        await (_db.select(_db.orderItems)
              ..where((t) => t.orderId.isIn(ids) & t.deletedAt.isNull())
              ..orderBy([(t) => OrderingTerm.asc(t.position)]))
            .get();
    final payments = await (_db.select(
      _db.payments,
    )..where((t) => t.orderId.isIn(ids) & t.deletedAt.isNull())).get();
    final customers = await (_db.select(
      _db.customers,
    )..where((t) => t.id.isIn(rows.map((r) => r.customerId).toSet()))).get();

    final itemsBy = <String, List<OrderItem>>{};
    for (final i in items) {
      (itemsBy[i.orderId] ??= []).add(_item(i));
    }
    final paidBy = <String, int>{};
    for (final p in payments) {
      final kind = Codecs.enumByName(
        PaymentKind.values,
        p.kind,
        PaymentKind.payment,
      );
      paidBy.update(
        p.orderId!,
        (v) => v + kind.signed(p.amount),
        ifAbsent: () => kind.signed(p.amount),
      );
    }
    final customerBy = {for (final c in customers) c.id: c};

    return [
      for (final r in rows)
        Order(
          id: r.id,
          number: r.number,
          customerId: r.customerId,
          customerName: customerBy[r.customerId]?.name ?? '—',
          customerPhone: switch (customerBy[r.customerId]) {
            final c? when c.whatsapp.isNotEmpty => c.whatsapp,
            final c? => c.phone,
            null => '',
          },
          status: Codecs.enumByName(
            OrderStatus.values,
            r.status,
            OrderStatus.booked,
          ),
          bookedAt: r.bookedAt,
          trialAt: r.trialAt,
          dueAt: r.dueAt,
          deliveredAt: r.deliveredAt,
          isExpress: r.isExpress,
          discount: r.discount,
          surcharge: r.surcharge,
          taxPercent: r.taxPercent,
          paid: paidBy[r.id] ?? 0,
          notes: r.notes,
          rack: r.rack,
          readyAt: r.readyAt,
          items: itemsBy[r.id] ?? const [],
          createdAt: r.createdAt,
          updatedAt: r.updatedAt,
        ),
    ];
  }

  static OrderItem _item(OrderItemRow r) => OrderItem(
    id: r.id,
    garmentKey: r.garmentKey,
    garmentName: r.garmentName,
    quantity: r.quantity,
    unitPrice: r.unitPrice,
    measurements: Codecs.decodeDoubles(r.measurementsJson),
    fit: Codecs.enumByName(FitPreference.values, r.fit, FitPreference.regular),
    styles: Codecs.decodeStrings(r.stylesJson),
    fabricSource: Codecs.enumByName(
      FabricSource.values,
      r.fabricSource,
      FabricSource.customer,
    ),
    fabricNotes: r.fabricNotes,
    notes: r.notes,
    stage: Codecs.enumByName(
      ProductionStage.values,
      r.stage,
      ProductionStage.received,
    ),
    workerId: r.workerId,
    workerRate: r.workerRate,
    stitchedAt: r.stitchedAt,
  );

  static Payment _payment(PaymentRow r) => Payment(
    id: r.id,
    customerId: r.customerId,
    orderId: r.orderId,
    amount: r.amount,
    method: Codecs.enumByName(
      PaymentMethod.values,
      r.method,
      PaymentMethod.cash,
    ),
    kind: Codecs.enumByName(PaymentKind.values, r.kind, PaymentKind.payment),
    paidAt: r.paidAt,
    note: r.note,
  );
}

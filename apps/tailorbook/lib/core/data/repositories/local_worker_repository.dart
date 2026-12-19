import 'package:drift/drift.dart';
import 'package:kit_core/kit_core.dart';

import '../../../app/database/app_database.dart';
import '../../domain/entities/worker.dart';
import '../../domain/repositories/worker_repository.dart';
import '../local/codecs.dart';

/// Karigars and their accounts. Earnings are computed from stitched order
/// pieces, so moving a piece on the workshop board updates the karigar's
/// balance live.
class LocalWorkerRepository implements WorkerRepository {
  new({required this._db, required this._ids, required this._clock});

  final AppDatabase _db;
  final IdGenerator _ids;
  final Clock _clock;

  Stream<T> _live<T>(Future<T> Function() load) => _db
      .customSelect(
        'SELECT 1',
        readsFrom: {
          _db.workers,
          _db.workerEntries,
          _db.orderItems,
          _db.orders,
          _db.customers,
        },
      )
      .watch()
      .asyncMap((_) => load());

  @override
  Stream<List<WorkerAccount>> watchAccounts() => _live(() async {
    final rows =
        await (_db.select(_db.workers)
              ..where((t) => t.deletedAt.isNull())
              ..orderBy([
                (t) => OrderingTerm.desc(t.isActive),
                (t) => OrderingTerm.asc(t.name),
              ]))
            .get();
    return await _accounts(rows);
  });

  @override
  Stream<WorkerAccount?> watchAccount(String workerId) => _live(() async {
    final rows = await (_db.select(
      _db.workers,
    )..where((t) => t.id.equals(workerId) & t.deletedAt.isNull())).get();
    final accounts = await _accounts(rows);
    return accounts.isEmpty ? null : accounts.single;
  });

  Future<List<WorkerAccount>> _accounts(List<WorkerRow> rows) async {
    if (rows.isEmpty) return const [];
    final ids = rows.map((r) => r.id).toList();
    final items = await _liveItems(ids);
    final entries = await (_db.select(
      _db.workerEntries,
    )..where((t) => t.workerId.isIn(ids) & t.deletedAt.isNull())).get();
    final earned = <String, int>{};
    final done = <String, int>{};
    final inHand = <String, int>{};
    for (final i in items) {
      final w = i.workerId!;
      if (i.stitchedAt != null) {
        earned.update(
          w,
          (v) => v + i.workerRate * i.quantity,
          ifAbsent: () => i.workerRate * i.quantity,
        );
        done.update(w, (v) => v + i.quantity, ifAbsent: () => i.quantity);
      } else {
        inHand.update(w, (v) => v + i.quantity, ifAbsent: () => i.quantity);
      }
    }
    final net = <String, int>{};
    for (final e in entries) {
      final kind = Codecs.enumByName(
        WorkerEntryKind.values,
        e.kind,
        WorkerEntryKind.payout,
      );
      net.update(
        e.workerId,
        (v) => v + kind.signed(e.amount),
        ifAbsent: () => kind.signed(e.amount),
      );
    }
    return [
      for (final r in rows)
        WorkerAccount(
          worker: _worker(r),
          earned: earned[r.id] ?? 0,
          entriesTotal: net[r.id] ?? 0,
          piecesDone: done[r.id] ?? 0,
          piecesInHand: inHand[r.id] ?? 0,
        ),
    ];
  }

  /// Assigned pieces of [workerIds] on orders that still exist and were not
  /// cancelled.
  Future<List<OrderItemRow>> _liveItems(List<String> workerIds) async {
    final query =
        _db.select(_db.orderItems).join([
          innerJoin(
            _db.orders,
            _db.orders.id.equalsExp(_db.orderItems.orderId),
          ),
        ])..where(
          _db.orderItems.workerId.isIn(workerIds) &
              _db.orderItems.deletedAt.isNull() &
              _db.orders.deletedAt.isNull() &
              _db.orders.status.equals('cancelled').not(),
        );
    final rows = await query.get();
    return [for (final r in rows) r.readTable(_db.orderItems)];
  }

  @override
  Future<Result<Worker>> getWorker(String id) async {
    final found = await storage(
      () =>
          (_db.select(_db.workers)
                ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
              .getSingleOrNull(),
    );
    return switch (found) {
      Ok(value: final row?) => Result.ok(_worker(row)),
      Ok() => const Result.err(NotFoundFailure()),
      Err(:final failure) => Result.err(failure),
    };
  }

  @override
  Future<Result<Worker>> saveWorker(WorkerDraft d) async {
    if (d.validate() case final failure?) return Result.err(failure);
    return await storage(() async {
      final now = _clock.nowUtc();
      final id = d.id ?? _ids.newId();
      final existing = d.isNew
          ? null
          : await (_db.select(
              _db.workers,
            )..where((t) => t.id.equals(id))).getSingleOrNull();
      await _db
          .into(_db.workers)
          .insertOnConflictUpdate(
            WorkersCompanion.insert(
              id: id,
              createdAt: existing?.createdAt ?? now,
              updatedAt: now,
              name: d.name.trim(),
              phone: Value(d.phone.trim()),
              skill: Value(d.skill.trim()),
              ratesJson: Value(Codecs.encodeInts(d.rates)),
              isActive: Value(d.isActive),
              notes: Value(d.notes.trim()),
            ),
          );
      return _worker(
        await (_db.select(
          _db.workers,
        )..where((t) => t.id.equals(id))).getSingle(),
      );
    });
  }

  @override
  Future<Result<void>> deleteWorker(String id) => storage(
    () => _db.transaction(() async {
      final now = _clock.nowUtc();
      await (_db.update(_db.workers)..where((t) => t.id.equals(id))).write(
        WorkersCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
      await (_db.update(
        _db.orderItems,
      )..where((t) => t.workerId.equals(id) & t.stitchedAt.isNull())).write(
        OrderItemsCompanion(
          workerId: const Value(null),
          workerRate: const Value(0),
          updatedAt: Value(now),
        ),
      );
    }),
  );

  @override
  Future<Result<void>> assign(
    String itemId,
    String? workerId, {
    int rate = 0,
  }) => storage(() async {
    await (_db.update(_db.orderItems)..where((t) => t.id.equals(itemId))).write(
      OrderItemsCompanion(
        workerId: Value(workerId),
        workerRate: Value(workerId == null ? 0 : rate),
        updatedAt: Value(_clock.nowUtc()),
      ),
    );
  });

  @override
  Stream<List<WorkerJob>> watchJobs(
    String workerId, {
    DateTime? from,
    DateTime? to,
    bool includeOpen = true,
  }) => _live(() async {
    final query =
        _db.select(_db.orderItems).join([
          innerJoin(
            _db.orders,
            _db.orders.id.equalsExp(_db.orderItems.orderId),
          ),
          leftOuterJoin(
            _db.customers,
            _db.customers.id.equalsExp(_db.orders.customerId),
          ),
        ])..where(
          _db.orderItems.workerId.equals(workerId) &
              _db.orderItems.deletedAt.isNull() &
              _db.orders.deletedAt.isNull() &
              _db.orders.status.equals('cancelled').not(),
        );
    final rows = await query.get();
    final jobs = <WorkerJob>[];
    for (final r in rows) {
      final item = r.readTable(_db.orderItems);
      final order = r.readTable(_db.orders);
      final customer = r.readTableOrNull(_db.customers);
      final stitchedAt = item.stitchedAt;
      if (stitchedAt == null) {
        if (!includeOpen) continue;
      } else {
        if (from != null && stitchedAt.isBefore(from)) continue;
        if (to != null && !stitchedAt.isBefore(to)) continue;
      }
      jobs.add(
        WorkerJob(
          itemId: item.id,
          orderId: order.id,
          orderNumber: order.number,
          customerName: customer?.name ?? '—',
          garmentKey: item.garmentKey,
          garmentName: item.garmentName,
          quantity: item.quantity,
          rate: item.workerRate,
          dueAt: order.dueAt,
          isStitched: stitchedAt != null,
          stitchedAt: stitchedAt,
        ),
      );
    }
    // In hand first (soonest due), then stitched (newest first).
    jobs.sort((a, b) {
      if (a.isStitched != b.isStitched) return a.isStitched ? 1 : -1;
      if (!a.isStitched) return a.dueAt.compareTo(b.dueAt);
      return b.stitchedAt!.compareTo(a.stitchedAt!);
    });
    return jobs;
  });

  @override
  Stream<List<WorkerEntry>> watchEntries(
    String workerId, {
    DateTime? from,
    DateTime? to,
  }) {
    final select = _db.select(_db.workerEntries)
      ..where((t) => t.workerId.equals(workerId) & t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.desc(t.at)]);
    if (from != null) select.where((t) => t.at.isBiggerOrEqualValue(from));
    if (to != null) select.where((t) => t.at.isSmallerThanValue(to));
    return select.watch().map((rows) => rows.map(_entry).toList());
  }

  @override
  Future<Result<WorkerEntry>> addEntry(WorkerEntryDraft d) async {
    if (d.validate() case final failure?) return Result.err(failure);
    return await storage(() async {
      final now = _clock.nowUtc();
      final id = _ids.newId();
      await _db
          .into(_db.workerEntries)
          .insert(
            WorkerEntriesCompanion.insert(
              id: id,
              createdAt: now,
              updatedAt: now,
              workerId: d.workerId,
              kind: d.kind.name,
              amount: d.amount,
              at: d.at.toUtc(),
              note: Value(d.note.trim()),
            ),
          );
      return _entry(
        await (_db.select(
          _db.workerEntries,
        )..where((t) => t.id.equals(id))).getSingle(),
      );
    });
  }

  @override
  Future<Result<void>> deleteEntry(String id) => storage(() async {
    final now = _clock.nowUtc();
    await (_db.update(_db.workerEntries)..where((t) => t.id.equals(id))).write(
      WorkerEntriesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  });

  static Worker _worker(WorkerRow r) => Worker(
    id: r.id,
    name: r.name,
    phone: r.phone,
    skill: r.skill,
    rates: Codecs.decodeInts(r.ratesJson),
    isActive: r.isActive,
    notes: r.notes,
  );

  static WorkerEntry _entry(WorkerEntryRow r) => WorkerEntry(
    id: r.id,
    workerId: r.workerId,
    kind: Codecs.enumByName(
      WorkerEntryKind.values,
      r.kind,
      WorkerEntryKind.payout,
    ),
    amount: r.amount,
    at: r.at,
    note: r.note,
  );
}

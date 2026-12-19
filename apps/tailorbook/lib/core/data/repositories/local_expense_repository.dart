import 'package:drift/drift.dart';
import 'package:kit_core/kit_core.dart';

import '../../../app/database/app_database.dart';
import '../../domain/entities/payment.dart';
import '../../domain/repositories/expense_repository.dart';
import '../local/codecs.dart';

class LocalExpenseRepository implements ExpenseRepository {
  new({required this._db, required this._ids, required this._clock});

  final AppDatabase _db;
  final IdGenerator _ids;
  final Clock _clock;

  $ExpensesTable get _t => _db.expenses;

  @override
  Stream<List<Expense>> watchExpenses({DateTime? from, DateTime? to}) {
    final select = _db.select(_t)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.desc(t.spentAt)]);
    if (from != null) {
      select.where((t) => t.spentAt.isBiggerOrEqualValue(from.toUtc()));
    }
    if (to != null) {
      select.where((t) => t.spentAt.isSmallerThanValue(to.toUtc()));
    }
    return select.watch().map((rows) => rows.map(toEntity).toList());
  }

  @override
  Future<Result<Expense>> saveExpense(ExpenseDraft d) async {
    if (d.validate() case final failure?) return Result.err(failure);
    return await storage(() async {
      final now = _clock.nowUtc();
      final id = d.id ?? _ids.newId();
      await _db
          .into(_t)
          .insertOnConflictUpdate(
            ExpensesCompanion.insert(
              id: id,
              createdAt: now,
              updatedAt: now,
              category: d.category.name,
              amount: d.amount,
              spentAt: d.spentAt.toUtc(),
              note: Value(d.note.trim()),
            ),
          );
      return Expense(
        id: id,
        category: d.category,
        amount: d.amount,
        spentAt: d.spentAt.toUtc(),
        note: d.note.trim(),
      );
    });
  }

  @override
  Future<Result<void>> deleteExpense(String id) => storage(() async {
    final now = _clock.nowUtc();
    await (_db.update(_t)..where((t) => t.id.equals(id))).write(
      ExpensesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  });

  static Expense toEntity(ExpenseRow r) => Expense(
    id: r.id,
    category: Codecs.enumByName(
      ExpenseCategory.values,
      r.category,
      ExpenseCategory.other,
    ),
    amount: r.amount,
    spentAt: r.spentAt,
    note: r.note,
  );
}

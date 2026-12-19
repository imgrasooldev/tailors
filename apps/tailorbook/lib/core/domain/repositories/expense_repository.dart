import 'package:kit_core/kit_core.dart';

import '../entities/payment.dart';

abstract interface class ExpenseRepository {
  /// Expenses in `[from, to)`, newest first. Both optional.
  Stream<List<Expense>> watchExpenses({DateTime? from, DateTime? to});

  Future<Result<Expense>> saveExpense(ExpenseDraft draft);

  Future<Result<void>> deleteExpense(String id);
}

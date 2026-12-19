import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_core/kit_core.dart';
import 'package:tailorbook/app/database/app_database.dart';
import 'package:tailorbook/core/data/repositories/local_expense_repository.dart';
import 'package:tailorbook/core/domain/entities/payment.dart';
import 'package:tailorbook/features/business/presentation/expenses/expenses_cubit.dart';

void main() {
  final now = DateTime.utc(2026, 12, 15, 9);
  late AppDatabase db;
  late LocalExpenseRepository repository;
  late ExpensesCubit cubit;

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = AppDatabase(NativeDatabase.memory());
    final clock = FixedClock(now);
    repository = LocalExpenseRepository(
      db: db,
      ids: SequentialIdGenerator(),
      clock: clock,
    );
    cubit = ExpensesCubit(repository, clock);
  });

  tearDown(() async {
    await cubit.close();
    await db.close();
  });

  Future<ExpensesState> readyWith(int count) => cubit.stream.firstWhere(
    (s) => s.status == ExpensesStatus.ready && s.expenses.length == count,
  );

  test('starts on the current month, empty', () async {
    cubit.start();
    final state = await readyWith(0);

    expect(state.month, DateTime(2026, 12));
    expect(state.total, 0);
  });

  test('saving adds to the month total and category split', () async {
    cubit.start();
    await readyWith(0);

    await cubit.save(
      ExpenseDraft(
        category: ExpenseCategory.rent,
        amount: 2000000,
        spentAt: now,
      ),
    );
    await cubit.save(
      ExpenseDraft(
        category: ExpenseCategory.materials,
        amount: 500000,
        spentAt: now.subtract(const Duration(days: 1)),
      ),
    );
    final state = await readyWith(2);

    expect(state.total, 2500000);
    expect(state.byCategory.first, (ExpenseCategory.rent, 2000000));
    expect(state.lastSaved, 2);
  });

  test('other months are filtered out', () async {
    await repository.saveExpense(
      ExpenseDraft(
        category: ExpenseCategory.electricity,
        amount: 100000,
        spentAt: DateTime.utc(2026, 11, 10),
      ),
    );
    cubit.start();
    expect((await readyWith(0)).total, 0);

    cubit.previousMonth();
    final november = await readyWith(1);
    expect(november.month, DateTime(2026, 11));
    expect(november.total, 100000);
  });

  test('delete removes the expense', () async {
    cubit.start();
    await readyWith(0);
    await cubit.save(
      ExpenseDraft(
        category: ExpenseCategory.salaries,
        amount: 100000,
        spentAt: now,
      ),
    );
    final saved = await readyWith(1);

    await cubit.delete(saved.expenses.single);
    expect((await readyWith(0)).total, 0);
  });
}

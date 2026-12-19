import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';

import '../../../../core/domain/entities/payment.dart';
import '../../../../core/domain/repositories/expense_repository.dart';

enum ExpensesStatus { loading, ready, failure }

class ExpensesState extends Equatable {
  const new({
    required this.month,
    this.status = ExpensesStatus.loading,
    this.expenses = const [],
    this.failure,
    this.lastSaved,
  });

  final ExpensesStatus status;

  /// Local first day of the month shown.
  final DateTime month;
  final List<Expense> expenses;
  final Failure? failure;

  /// Bumped after each save/delete, for a confirmation message.
  final int? lastSaved;

  int get total => expenses.fold(0, (sum, e) => sum + e.amount);

  /// Category totals, largest first.
  List<(ExpenseCategory, int)> get byCategory {
    final totals = <ExpenseCategory, int>{};
    for (final e in expenses) {
      totals.update(e.category, (v) => v + e.amount, ifAbsent: () => e.amount);
    }
    return [for (final e in totals.entries) (e.key, e.value)]
      ..sort((a, b) => b.$2.compareTo(a.$2));
  }

  ExpensesState copyWith({
    ExpensesStatus? status,
    DateTime? month,
    List<Expense>? expenses,
    Failure? failure,
    int? lastSaved,
  }) => ExpensesState(
    status: status ?? this.status,
    month: month ?? this.month,
    expenses: expenses ?? this.expenses,
    failure: failure,
    lastSaved: lastSaved ?? this.lastSaved,
  );

  @override
  List<Object?> get props => [status, month, expenses, failure, lastSaved];
}

/// The shop's spending, one month at a time.
class ExpensesCubit extends Cubit<ExpensesState> {
  new(this._repository, Clock clock)
    : super(ExpensesState(month: _monthOf(clock.nowUtc())));

  final ExpenseRepository _repository;
  StreamSubscription<List<Expense>>? _subscription;

  static DateTime _monthOf(DateTime utc) {
    final l = utc.toLocal();
    return DateTime(l.year, l.month);
  }

  void start() => _watch(state.month);

  void previousMonth() =>
      _watch(DateTime(state.month.year, state.month.month - 1));

  void nextMonth() => _watch(DateTime(state.month.year, state.month.month + 1));

  Future<bool> save(ExpenseDraft draft) async {
    final result = await _repository.saveExpense(draft);
    switch (result) {
      case Ok():
        emit(state.copyWith(lastSaved: (state.lastSaved ?? 0) + 1));
        return true;
      case Err(:final failure):
        emit(state.copyWith(failure: failure));
        return false;
    }
  }

  Future<void> delete(Expense expense) async {
    final result = await _repository.deleteExpense(expense.id);
    if (result case Err(:final failure)) emit(state.copyWith(failure: failure));
  }

  void _watch(DateTime month) {
    unawaited(_subscription?.cancel());
    emit(state.copyWith(month: month, status: ExpensesStatus.loading));
    _subscription = _repository
        .watchExpenses(from: month, to: DateTime(month.year, month.month + 1))
        .listen(
          (list) => emit(
            state.copyWith(status: ExpensesStatus.ready, expenses: list),
          ),
          onError: (Object e, StackTrace s) => emit(
            state.copyWith(
              status: ExpensesStatus.failure,
              failure: StorageFailure(cause: e, stackTrace: s),
            ),
          ),
        );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}

import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../core/domain/repositories/expense_repository.dart';
import '../../../../core/domain/repositories/order_repository.dart';
import 'report_summary.dart';

enum ReportsStatus { loading, ready, failure }

class ReportsState extends Equatable {
  const new({
    required this.summary,
    this.status = ReportsStatus.loading,
    this.failure,
  });

  final ReportsStatus status;
  final ReportSummary summary;
  final Failure? failure;

  ReportRange get range => summary.range;

  @override
  List<Object?> get props => [status, summary, failure];
}

/// Live business report for the chosen period.
class ReportsCubit extends Cubit<ReportsState> {
  new({required this.orders, required this.expenses, required Clock clock})
    : _clock = clock,
      super(
        ReportsState(
          summary: ReportSummary(
            range: ReportRange.of(ReportPeriod.thisMonth, clock.nowUtc()),
          ),
        ),
      );

  final OrderRepository orders;
  final ExpenseRepository expenses;
  final Clock _clock;
  StreamSubscription<ReportSummary>? _subscription;

  void start() => select(ReportPeriod.thisMonth);

  void select(ReportPeriod period) {
    final range = ReportRange.of(period, _clock.nowUtc());
    unawaited(_subscription?.cancel());
    emit(ReportsState(summary: ReportSummary(range: range)));
    _subscription =
        Rx.combineLatest3(
          orders.watchOrders(),
          orders.watchPayments(from: range.start, to: range.end),
          expenses.watchExpenses(from: range.start, to: range.end),
          (o, p, e) => ReportSummary.compute(
            range: range,
            orders: o,
            payments: p,
            expenses: e,
          ),
        ).listen(
          (summary) =>
              emit(ReportsState(status: ReportsStatus.ready, summary: summary)),
          onError: (Object e, StackTrace s) => emit(
            ReportsState(
              status: ReportsStatus.failure,
              summary: state.summary,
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

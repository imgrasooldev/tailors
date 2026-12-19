import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../core/domain/repositories/customer_repository.dart';
import '../../../../core/domain/repositories/order_repository.dart';
import 'dashboard_summary.dart';

enum DashboardStatus { loading, ready, failure }

class DashboardState extends Equatable {
  const new({
    this.status = DashboardStatus.loading,
    this.summary = const DashboardSummary(),
    this.customerCount = 0,
    this.now,
    this.failure,
  });

  final DashboardStatus status;
  final DashboardSummary summary;
  final int customerCount;

  /// UTC time the summary was computed for (drives "due today").
  final DateTime? now;
  final Failure? failure;

  /// Nothing recorded yet: show the getting-started card.
  bool get isFirstRun =>
      status == DashboardStatus.ready &&
      customerCount == 0 &&
      summary.totalOrders == 0;

  @override
  List<Object?> get props => [status, summary, customerCount, now, failure];
}

/// The Home tab. Combines live orders, this month's payments and the
/// workshop board, so every change anywhere in the app shows up here.
class DashboardCubit extends Cubit<DashboardState> {
  new({required this._orders, required this._customers, required this._clock})
    : super(const DashboardState());

  final OrderRepository _orders;
  final CustomerRepository _customers;
  final Clock _clock;
  StreamSubscription<DashboardState>? _subscription;

  void start() {
    unawaited(_subscription?.cancel());
    final now = _clock.nowUtc();
    final local = now.toLocal();
    final monthStart = DateTime(local.year, local.month);

    _subscription =
        Rx.combineLatest4(
          _orders.watchOrders(),
          _orders.watchPayments(from: monthStart),
          _orders.watchProduction(),
          _customers.watchCustomers().map((c) => c.length),
          (orders, payments, production, customerCount) {
            final at = _clock.nowUtc();
            return DashboardState(
              status: DashboardStatus.ready,
              now: at,
              customerCount: customerCount,
              summary: DashboardSummary.compute(
                orders: orders,
                monthPayments: payments,
                production: production,
                now: at,
              ),
            );
          },
        ).listen(
          emit,
          onError: (Object error, StackTrace stackTrace) => emit(
            DashboardState(
              status: DashboardStatus.failure,
              failure: StorageFailure(cause: error, stackTrace: stackTrace),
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

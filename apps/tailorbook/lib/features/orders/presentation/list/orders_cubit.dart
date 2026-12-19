import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';

import '../../../../core/domain/entities/order.dart';
import '../../../../core/domain/repositories/order_repository.dart';
import 'orders_state.dart';

/// The orders tab: a live list, filtered by status chip and search text.
class OrdersCubit extends Cubit<OrdersState> {
  new(this._orders, this._clock) : super(const OrdersState());

  final OrderRepository _orders;
  final Clock _clock;
  StreamSubscription<List<Order>>? _subscription;

  void start() => _watch();

  void search(String query) {
    if (query.trim() == state.query) return;
    emit(state.copyWith(query: query.trim()));
    _watch();
  }

  void filter(OrdersFilter filter) {
    if (filter == state.filter) return;
    emit(state.copyWith(filter: filter, status: OrdersStatus.loading));
    _watch();
  }

  void _watch() {
    unawaited(_subscription?.cancel());
    final filter = state.filter;
    _subscription = _orders
        .watchOrders(statuses: filter.statuses, query: state.query)
        .listen(
          (orders) {
            final now = _clock.nowUtc();
            final shown = filter == OrdersFilter.overdue
                ? (orders.where((o) => o.isOverdue(now)).toList()
                    ..sort((a, b) => a.dueAt.compareTo(b.dueAt)))
                : orders;
            emit(
              state.copyWith(
                status: OrdersStatus.ready,
                orders: shown,
                now: now,
              ),
            );
          },
          onError: (Object error, StackTrace stackTrace) => emit(
            state.copyWith(
              status: OrdersStatus.failure,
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

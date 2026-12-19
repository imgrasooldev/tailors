import 'package:equatable/equatable.dart';
import 'package:kit_core/kit_core.dart';

import '../../../../core/domain/entities/order.dart';

enum OrdersStatus { loading, ready, failure }

/// The chips above the orders list.
enum OrdersFilter {
  active,
  ready,
  overdue,
  delivered,
  cancelled,
  all;

  /// Statuses asked from the database; overdue is narrowed further by date.
  Set<OrderStatus>? get statuses => switch (this) {
    active || overdue => {
      OrderStatus.booked,
      OrderStatus.inProgress,
      OrderStatus.trial,
      OrderStatus.ready,
    },
    ready => {OrderStatus.ready},
    delivered => {OrderStatus.delivered},
    cancelled => {OrderStatus.cancelled},
    all => null,
  };
}

class OrdersState extends Equatable {
  const new({
    this.status = OrdersStatus.loading,
    this.orders = const [],
    this.filter = OrdersFilter.active,
    this.query = '',
    this.now,
    this.failure,
  });

  final OrdersStatus status;
  final List<Order> orders;
  final OrdersFilter filter;
  final String query;

  /// When the list was last loaded, for due-date labels.
  final DateTime? now;
  final Failure? failure;

  bool get isEmpty => status == OrdersStatus.ready && orders.isEmpty;
  bool get isFiltered => query.isNotEmpty || filter != OrdersFilter.active;

  OrdersState copyWith({
    OrdersStatus? status,
    List<Order>? orders,
    OrdersFilter? filter,
    String? query,
    DateTime? now,
    Failure? failure,
  }) => OrdersState(
    status: status ?? this.status,
    orders: orders ?? this.orders,
    filter: filter ?? this.filter,
    query: query ?? this.query,
    now: now ?? this.now,
    failure: failure,
  );

  @override
  List<Object?> get props => [status, orders, filter, query, now, failure];
}

import 'package:equatable/equatable.dart';
import 'package:kit_core/kit_core.dart';

import '../../../../core/domain/entities/order.dart';

enum OrdersStatus { loading, ready, failure }

/// The chips above the orders list.
enum OrdersFilter {
  active,
  dueToday,
  ready,
  overdue,
  delivered,
  cancelled,
  all;

  /// Reads a filter from a route query value; unknown values mean [active].
  static OrdersFilter parse(String? name) =>
      values.asNameMap()[name] ?? OrdersFilter.active;

  /// Whether [order] belongs under this chip at [now] (UTC).
  bool matches(Order order, DateTime now) => switch (this) {
    active => order.status.isOpen,
    dueToday => order.status.isOpen && isSameLocalDay(order.dueAt, now),
    ready => order.status == OrderStatus.ready,
    overdue => order.isOverdue(now),
    delivered => order.status == OrderStatus.delivered,
    cancelled => order.status == OrderStatus.cancelled,
    all => true,
  };
}

/// Same calendar day on the phone's clock.
bool isSameLocalDay(DateTime a, DateTime b) {
  final x = a.toLocal();
  final y = b.toLocal();
  return x.year == y.year && x.month == y.month && x.day == y.day;
}

/// A ready order uncollected this many days gets a pickup reminder.
const waitingReminderDays = 3;

/// Ready orders, longest waiting first (orders without a ready time last).
int byLongestWaiting(Order a, Order b) => switch ((a.readyAt, b.readyAt)) {
  (final x?, final y?) => x.compareTo(y),
  (null, null) => a.dueAt.compareTo(b.dueAt),
  (null, _) => 1,
  (_, null) => -1,
};

class OrdersState extends Equatable {
  const new({
    this.status = OrdersStatus.loading,
    this.orders = const [],
    this.filter = OrdersFilter.active,
    this.counts = const {},
    this.openCount = 0,
    this.toCollect = 0,
    this.waiting = const [],
    this.query = '',
    this.now,
    this.failure,
  });

  final OrdersStatus status;
  final List<Order> orders;
  final OrdersFilter filter;

  /// Orders under each chip, for the chip labels (search applied).
  final Map<OrdersFilter, int> counts;

  /// Open orders and the money still owed on them, for the header.
  final int openCount;
  final int toCollect;

  /// Ready orders not collected for [waitingReminderDays] or more, oldest
  /// first — candidates for a pickup reminder.
  final List<Order> waiting;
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
    Map<OrdersFilter, int>? counts,
    int? openCount,
    int? toCollect,
    List<Order>? waiting,
    String? query,
    DateTime? now,
    Failure? failure,
  }) => OrdersState(
    status: status ?? this.status,
    orders: orders ?? this.orders,
    filter: filter ?? this.filter,
    counts: counts ?? this.counts,
    openCount: openCount ?? this.openCount,
    toCollect: toCollect ?? this.toCollect,
    waiting: waiting ?? this.waiting,
    query: query ?? this.query,
    now: now ?? this.now,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    status,
    orders,
    filter,
    counts,
    openCount,
    toCollect,
    waiting,
    query,
    now,
    failure,
  ];
}

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';

import '../../../../core/domain/entities/order.dart';
import '../../../../core/domain/repositories/order_repository.dart';
import 'orders_state.dart';

/// The orders tab: a live list, filtered by status chip and search text.
///
/// One stream of every order (search applied) feeds both the list and the
/// counts on the chips, so switching chips is instant.
class OrdersCubit extends Cubit<OrdersState> {
  new(this._orders, this._clock, {OrdersFilter filter = OrdersFilter.active})
    : super(OrdersState(filter: filter));

  final OrderRepository _orders;
  final Clock _clock;
  StreamSubscription<List<Order>>? _subscription;
  List<Order> _all = const [];

  void start() => _watch();

  void search(String query) {
    if (query.trim() == state.query) return;
    emit(state.copyWith(query: query.trim()));
    _watch();
  }

  void filter(OrdersFilter filter) {
    if (filter == state.filter) return;
    emit(state.copyWith(filter: filter));
    if (state.status == OrdersStatus.ready) _publish();
  }

  /// Moves every unfinished piece one stage on; when all pieces are ready,
  /// hands the order over. Returns the stages before the change so the
  /// caller can offer undo (empty when the order was delivered).
  Future<Result<Map<String, ProductionStage>>> advance(Order order) async {
    final pending = [
      for (final item in order.items)
        if (item.stage.index < ProductionStage.ready.index) item,
    ];
    if (pending.isEmpty) {
      final result = await _orders.markDelivered(order.id);
      return result.map((_) => const <String, ProductionStage>{});
    }
    final before = <String, ProductionStage>{};
    for (final item in pending) {
      final result = await _orders.setItemStage(item.id, item.stage.next!);
      if (result case Err(:final failure)) return Err(failure);
      before[item.id] = item.stage;
    }
    return Ok(before);
  }

  /// Puts pieces back on the stages [advance] returned.
  Future<void> undo(Map<String, ProductionStage> before) async {
    for (final MapEntry(:key, :value) in before.entries) {
      await _orders.setItemStage(key, value);
    }
  }

  void _watch() {
    unawaited(_subscription?.cancel());
    _subscription = _orders.watchOrders(query: state.query).listen(
      (orders) {
        _all = orders;
        _publish();
      },
      onError: (Object error, StackTrace stackTrace) => emit(
        state.copyWith(
          status: OrdersStatus.failure,
          failure: StorageFailure(cause: error, stackTrace: stackTrace),
        ),
      ),
    );
  }

  void _publish() {
    final now = _clock.nowUtc();
    final filter = state.filter;
    final shown = [
      for (final o in _all)
        if (filter.matches(o, now)) o,
    ];
    if (filter == OrdersFilter.overdue || filter == OrdersFilter.dueToday) {
      shown.sort((a, b) => a.dueAt.compareTo(b.dueAt));
    }
    if (filter == OrdersFilter.ready) shown.sort(byLongestWaiting);
    final waiting = [
      for (final o in _all)
        if (o.status == OrderStatus.ready &&
            o.daysWaiting(now) >= waitingReminderDays)
          o,
    ]..sort(byLongestWaiting);
    final open = _all.where((o) => o.status.isOpen);
    emit(
      state.copyWith(
        status: OrdersStatus.ready,
        orders: shown,
        now: now,
        counts: {
          for (final f in OrdersFilter.values)
            f: _all.where((o) => f.matches(o, now)).length,
        },
        openCount: open.length,
        waiting: waiting,
        toCollect: open.fold<int>(
          0,
          (sum, o) => sum + (o.balance > 0 ? o.balance : 0),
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

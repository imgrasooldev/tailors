import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../core/domain/entities/order.dart';
import '../../../../core/domain/entities/payment.dart';
import '../../../../core/domain/repositories/order_repository.dart';
import '../../data/order_reminders.dart';

enum OrderDetailStatus { loading, ready, notFound, failure }

/// One-off results the page turns into a message or navigation.
enum OrderDetailEffect {
  none,
  delivered,
  cancelled,
  deleted,
  paymentAdded,
  paymentDeleted,
  stageMoved,
}

class OrderDetailState extends Equatable {
  const new({
    this.status = OrderDetailStatus.loading,
    this.order,
    this.payments = const [],
    this.now,
    this.effect = OrderDetailEffect.none,
    this.effectId = 0,
    this.isWorking = false,
    this.failure,
  });

  final OrderDetailStatus status;
  final Order? order;
  final List<Payment> payments;
  final DateTime? now;
  final OrderDetailEffect effect;

  /// Grows with every effect, so the same effect twice still notifies.
  final int effectId;
  final bool isWorking;
  final Failure? failure;

  OrderDetailState copyWith({
    OrderDetailStatus? status,
    Order? order,
    List<Payment>? payments,
    DateTime? now,
    OrderDetailEffect? effect,
    int? effectId,
    bool? isWorking,
    Failure? failure,
  }) => OrderDetailState(
    status: status ?? this.status,
    order: order ?? this.order,
    payments: payments ?? this.payments,
    now: now ?? this.now,
    effect: effect ?? this.effect,
    effectId: effectId ?? this.effectId,
    isWorking: isWorking ?? this.isWorking,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    status,
    order,
    payments,
    now,
    effect,
    effectId,
    isWorking,
    failure,
  ];
}

/// One order, live: pieces move on the workshop board and payments arrive
/// while this screen is open.
class OrderDetailCubit extends Cubit<OrderDetailState> {
  new(this._orders, this._clock, this._reminders)
    : super(const OrderDetailState());

  final OrderRepository _orders;
  final Clock _clock;
  final OrderReminders _reminders;
  StreamSubscription<void>? _subscription;
  String? _orderId;

  void start(String orderId) {
    _orderId = orderId;
    unawaited(_subscription?.cancel());
    _subscription =
        Rx.combineLatest2(
          _orders.watchOrder(orderId),
          _orders.watchPayments(orderId: orderId),
          (order, payments) => (order, payments),
        ).listen(
          (data) {
            final (order, payments) = data;
            if (order == null) {
              if (state.effect != OrderDetailEffect.deleted) {
                emit(state.copyWith(status: OrderDetailStatus.notFound));
              }
              return;
            }
            emit(
              state.copyWith(
                status: OrderDetailStatus.ready,
                order: order,
                payments: payments,
                now: _clock.nowUtc(),
              ),
            );
          },
          onError: (Object error, StackTrace stackTrace) => emit(
            state.copyWith(
              status: OrderDetailStatus.failure,
              failure: StorageFailure(cause: error, stackTrace: stackTrace),
            ),
          ),
        );
  }

  Future<void> moveStage(OrderItem item, ProductionStage stage) => _run(
    () => _orders.setItemStage(item.id, stage),
    OrderDetailEffect.stageMoved,
  );

  Future<void> markDelivered() async {
    final id = _orderId;
    if (id == null) return;
    await _run(() => _orders.markDelivered(id), OrderDetailEffect.delivered);
    await _reminders.cancel(id);
  }

  Future<void> cancelOrder() async {
    final id = _orderId;
    if (id == null) return;
    await _run(() => _orders.cancelOrder(id), OrderDetailEffect.cancelled);
    await _reminders.cancel(id);
  }

  Future<void> deleteOrder() async {
    final id = _orderId;
    if (id == null) return;
    await _reminders.cancel(id);
    await _run(() => _orders.deleteOrder(id), OrderDetailEffect.deleted);
  }

  /// Money received (or refunded) now, against this order.
  Future<void> receive({
    required int amount,
    required PaymentMethod method,
    required PaymentKind kind,
    String note = '',
  }) async {
    final order = state.order;
    if (order == null) return;
    await _run(
      () => _orders.addPayment(
        PaymentDraft(
          customerId: order.customerId,
          orderId: order.id,
          amount: amount,
          method: method,
          kind: kind,
          note: note,
          paidAt: _clock.nowUtc(),
        ),
      ),
      OrderDetailEffect.paymentAdded,
    );
  }

  Future<void> deletePayment(String paymentId) => _run(
    () => _orders.deletePayment(paymentId),
    OrderDetailEffect.paymentDeleted,
  );

  Future<void> _run<T>(
    Future<Result<T>> Function() action,
    OrderDetailEffect effect,
  ) async {
    if (state.isWorking) return;
    emit(state.copyWith(isWorking: true));
    final result = await action();
    emit(
      result.isOk
          ? state.copyWith(
              isWorking: false,
              effect: effect,
              effectId: state.effectId + 1,
            )
          : state.copyWith(isWorking: false, failure: result.failureOrNull),
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}

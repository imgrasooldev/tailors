import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../core/domain/entities/customer.dart';
import '../../../../core/domain/entities/measurement.dart';
import '../../../../core/domain/entities/order.dart';
import '../../../../core/domain/entities/payment.dart';
import '../../../../core/domain/repositories/customer_repository.dart';
import '../../../../core/domain/repositories/measurement_repository.dart';
import '../../../../core/domain/repositories/order_repository.dart';
import 'customer_ledger.dart';

enum CustomerDetailStatus { loading, ready, notFound, failure }

class CustomerDetailState extends Equatable {
  const new({
    this.status = CustomerDetailStatus.loading,
    this.customer,
    this.familyHead,
    this.family = const [],
    this.latestMeasurements = const [],
    this.measurementCounts = const {},
    this.orders = const [],
    this.payments = const [],
    this.failure,
  });

  final CustomerDetailStatus status;
  final Customer? customer;
  final Customer? familyHead;
  final List<Customer> family;

  /// Newest version per garment, newest first.
  final List<MeasurementRecord> latestMeasurements;

  /// Garment key → number of saved versions.
  final Map<String, int> measurementCounts;
  final List<Order> orders;

  /// Every payment and refund from this customer, any order.
  final List<Payment> payments;
  final Failure? failure;

  List<Order> get _billable =>
      orders.where((o) => o.status != OrderStatus.cancelled).toList();
  int get totalOrdered => _billable.fold(0, (s, o) => s + o.totals.total);
  int get totalPaid => _billable.fold(0, (s, o) => s + o.paid);
  int get outstanding => (totalOrdered - totalPaid).clamp(0, 1 << 52);
  int get openOrders => orders.where((o) => o.status.isOpen).length;

  /// The khata: orders and payments with a running balance, newest first.
  List<LedgerEntry> get ledger => buildLedger(orders, payments);

  @override
  List<Object?> get props => [
    status,
    customer,
    familyHead,
    family,
    latestMeasurements,
    measurementCounts,
    orders,
    payments,
    failure,
  ];
}

/// Everything about one customer, live: profile, family, measurements,
/// orders and money.
class CustomerDetailCubit extends Cubit<CustomerDetailState> {
  new({
    required this._customers,
    required this._measurements,
    required this._orders,
  }) : super(const CustomerDetailState());

  final CustomerRepository _customers;
  final MeasurementRepository _measurements;
  final OrderRepository _orders;
  StreamSubscription<CustomerDetailState>? _subscription;

  void start(String id) {
    unawaited(_subscription?.cancel());
    final customer = _customers.watchCustomer(id).shareReplay(maxSize: 1);
    final head = customer.switchMap(
      (c) => c?.familyHeadId == null
          ? Stream<Customer?>.value(null)
          : _customers.watchCustomer(c!.familyHeadId!),
    );
    _subscription =
        Rx.combineLatest6(
          customer,
          head,
          _customers.watchFamily(id),
          _measurements.watchForCustomer(id),
          _orders.watchOrders(customerId: id),
          _orders.watchPayments(customerId: id),
          (customer, head, family, records, orders, payments) {
            if (customer == null) {
              return const CustomerDetailState(
                status: CustomerDetailStatus.notFound,
              );
            }
            final latest = <String, MeasurementRecord>{};
            final counts = <String, int>{};
            for (final r in records) {
              latest.putIfAbsent(r.garmentKey, () => r);
              counts.update(r.garmentKey, (v) => v + 1, ifAbsent: () => 1);
            }
            return CustomerDetailState(
              status: CustomerDetailStatus.ready,
              customer: customer,
              familyHead: head,
              family: family,
              latestMeasurements: latest.values.toList(),
              measurementCounts: counts,
              orders: orders,
              payments: payments,
            );
          },
        ).listen(
          emit,
          onError: (Object error, StackTrace stackTrace) => emit(
            CustomerDetailState(
              status: CustomerDetailStatus.failure,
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

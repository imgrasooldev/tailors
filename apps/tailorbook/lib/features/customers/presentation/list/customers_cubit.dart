import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../core/domain/entities/customer.dart';
import '../../../../core/domain/entities/order.dart';
import '../../../../core/domain/repositories/customer_repository.dart';
import '../../../../core/domain/repositories/order_repository.dart';

enum CustomersStatus { loading, ready, failure }

enum CustomerFilter { all, vip, withBalance }

/// A customer row with the money they still owe (minor units).
class CustomerListItem extends Equatable {
  const new(this.customer, {this.balance = 0, this.openOrders = 0});

  final Customer customer;
  final int balance;
  final int openOrders;

  @override
  List<Object?> get props => [customer, balance, openOrders];
}

class CustomersState extends Equatable {
  const new({
    this.status = CustomersStatus.loading,
    this.items = const [],
    this.query = '',
    this.filter = CustomerFilter.all,
    this.failure,
  });

  final CustomersStatus status;

  /// Already filtered by [query] and [filter].
  final List<CustomerListItem> items;
  final String query;
  final CustomerFilter filter;
  final Failure? failure;

  bool get isEmpty => status == CustomersStatus.ready && items.isEmpty;
  bool get isFiltering => query.isNotEmpty || filter != CustomerFilter.all;

  CustomersState copyWith({
    CustomersStatus? status,
    List<CustomerListItem>? items,
    String? query,
    CustomerFilter? filter,
    Failure? failure,
  }) => CustomersState(
    status: status ?? this.status,
    items: items ?? this.items,
    query: query ?? this.query,
    filter: filter ?? this.filter,
    failure: failure,
  );

  @override
  List<Object?> get props => [status, items, query, filter, failure];
}

/// Customers tab: live list joined with each customer's outstanding balance.
class CustomersCubit extends Cubit<CustomersState> {
  new(this._customers, this._orders) : super(const CustomersState());

  final CustomerRepository _customers;
  final OrderRepository _orders;
  StreamSubscription<List<CustomerListItem>>? _subscription;

  void start() => _watch();

  void search(String query) {
    if (query.trim() == state.query) return;
    emit(state.copyWith(query: query.trim()));
    _watch();
  }

  void setFilter(CustomerFilter filter) {
    if (filter == state.filter) return;
    emit(state.copyWith(filter: filter));
    _watch();
  }

  void _watch() {
    unawaited(_subscription?.cancel());
    final filter = state.filter;
    _subscription =
        Rx.combineLatest2(
          _customers.watchCustomers(query: state.query),
          _orders.watchOrders(),
          (customers, orders) {
            final balance = <String, int>{};
            final open = <String, int>{};
            for (final o in orders) {
              if (o.status != OrderStatus.cancelled) {
                balance.update(
                  o.customerId,
                  (v) => v + o.balance,
                  ifAbsent: () => o.balance,
                );
              }
              if (o.status.isOpen) {
                open.update(o.customerId, (v) => v + 1, ifAbsent: () => 1);
              }
            }
            return [
              for (final c in customers)
                CustomerListItem(
                  c,
                  balance: (balance[c.id] ?? 0).clamp(0, 1 << 52),
                  openOrders: open[c.id] ?? 0,
                ),
            ].where((item) {
              return switch (filter) {
                CustomerFilter.all => true,
                CustomerFilter.vip => item.customer.isVip,
                CustomerFilter.withBalance => item.balance > 0,
              };
            }).toList();
          },
        ).listen(
          (items) =>
              emit(state.copyWith(status: CustomersStatus.ready, items: items)),
          onError: (Object error, StackTrace stackTrace) => emit(
            state.copyWith(
              status: CustomersStatus.failure,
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

import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';

import '../../../../core/domain/entities/customer.dart';
import '../../../../core/domain/entities/measurement.dart';
import '../../../../core/domain/repositories/customer_repository.dart';
import '../../../../core/domain/repositories/measurement_repository.dart';

enum MeasurementHistoryStatus { loading, ready, failure }

class MeasurementHistoryState extends Equatable {
  const new({
    this.status = MeasurementHistoryStatus.loading,
    this.customer,
    this.garmentKey = '',
    this.records = const [],
    this.selected = const [],
    this.failure,
  });

  final MeasurementHistoryStatus status;
  final Customer? customer;
  final String garmentKey;

  /// Versions for the garment, newest first.
  final List<MeasurementRecord> records;

  /// Up to two record ids picked for comparison, in tap order.
  final List<String> selected;
  final Failure? failure;

  MeasurementRecord? get latest => records.firstOrNull;

  /// (older, newer) when two versions are selected.
  (MeasurementRecord, MeasurementRecord)? get comparison {
    if (selected.length != 2) return null;
    final picked = records.where((r) => selected.contains(r.id)).toList()
      ..sort((a, b) => a.takenAt.compareTo(b.takenAt));
    return picked.length == 2 ? (picked[0], picked[1]) : null;
  }

  MeasurementHistoryState copyWith({
    MeasurementHistoryStatus? status,
    Customer? customer,
    List<MeasurementRecord>? records,
    List<String>? selected,
    Failure? failure,
  }) => MeasurementHistoryState(
    status: status ?? this.status,
    customer: customer ?? this.customer,
    garmentKey: garmentKey,
    records: records ?? this.records,
    selected: selected ?? this.selected,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    status,
    customer,
    garmentKey,
    records,
    selected,
    failure,
  ];
}

/// All versions of one customer's measurements for one garment, with
/// side-by-side comparison.
class MeasurementHistoryCubit extends Cubit<MeasurementHistoryState> {
  new(this._customers, this._measurements, {required String garmentKey})
    : super(MeasurementHistoryState(garmentKey: garmentKey));

  final CustomerRepository _customers;
  final MeasurementRepository _measurements;
  StreamSubscription<List<MeasurementRecord>>? _subscription;

  Future<void> start(String customerId) async {
    final customer = (await _customers.getCustomer(customerId)).valueOrNull;
    if (isClosed) return;
    emit(state.copyWith(customer: customer));
    await _subscription?.cancel();
    _subscription = _measurements
        .watchForCustomer(customerId)
        .map(
          (all) => all.where((r) => r.garmentKey == state.garmentKey).toList(),
        )
        .listen(
          (records) {
            final ids = records.map((r) => r.id).toSet();
            // By default compare the two newest versions.
            final selected = state.status == MeasurementHistoryStatus.loading
                ? records.take(2).map((r) => r.id).toList()
                : state.selected.where(ids.contains).toList();
            emit(
              state.copyWith(
                status: MeasurementHistoryStatus.ready,
                records: records,
                selected: selected,
              ),
            );
          },
          onError: (Object error, StackTrace stackTrace) => emit(
            state.copyWith(
              status: MeasurementHistoryStatus.failure,
              failure: StorageFailure(cause: error, stackTrace: stackTrace),
            ),
          ),
        );
  }

  /// Picks / unpicks a version; a third pick replaces the oldest pick.
  void toggle(String id) {
    final selected = List.of(state.selected);
    if (!selected.remove(id)) {
      selected.add(id);
      if (selected.length > 2) selected.removeAt(0);
    }
    emit(state.copyWith(selected: selected));
  }

  Future<void> delete(String id) async {
    final result = await _measurements.delete(id);
    if (result case Err(:final failure)) emit(state.copyWith(failure: failure));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}

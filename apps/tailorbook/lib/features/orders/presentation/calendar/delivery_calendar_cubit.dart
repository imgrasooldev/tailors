import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';

import '../../../../core/domain/entities/order.dart';
import '../../../../core/domain/repositories/order_repository.dart';

/// What one calendar day holds.
class DayLoad extends Equatable {
  const new({
    this.orders = 0,
    this.pieces = 0,
    this.late = false,
    this.express = false,
  });

  final int orders;
  final int pieces;

  /// Something due that day is still open and the day has passed.
  final bool late;
  final bool express;

  /// Five or more pieces due: warn before booking more.
  static const busyPieces = 5;
  bool get isBusy => pieces >= busyPieces;

  @override
  List<Object?> get props => [orders, pieces, late, express];
}

class DeliveryCalendarState extends Equatable {
  const new({
    required this.month,
    required this.selected,
    required this.today,
    this.isLoaded = false,
    this.days = const {},
    this.selectedOrders = const [],
  });

  /// First day of the month shown (local date, time zeroed).
  final DateTime month;
  final DateTime selected;
  final DateTime today;
  final bool isLoaded;

  /// Load per local day (time zeroed) for open orders.
  final Map<DateTime, DayLoad> days;
  final List<Order> selectedOrders;

  DayLoad loadOn(DateTime day) => days[dayOf(day)] ?? const DayLoad();

  DeliveryCalendarState copyWith({
    DateTime? month,
    DateTime? selected,
    bool? isLoaded,
    Map<DateTime, DayLoad>? days,
    List<Order>? selectedOrders,
  }) => DeliveryCalendarState(
    month: month ?? this.month,
    selected: selected ?? this.selected,
    today: today,
    isLoaded: isLoaded ?? this.isLoaded,
    days: days ?? this.days,
    selectedOrders: selectedOrders ?? this.selectedOrders,
  );

  @override
  List<Object?> get props => [
    month,
    selected,
    today,
    isLoaded,
    days,
    selectedOrders,
  ];
}

/// Local calendar day of [time], with the time of day removed.
DateTime dayOf(DateTime time) {
  final local = time.toLocal();
  return DateTime(local.year, local.month, local.day);
}

/// Month view of delivery dates: how much is due each day, so the tailor
/// does not overbook, and what is due on the picked day.
class DeliveryCalendarCubit extends Cubit<DeliveryCalendarState> {
  new(this._orders, Clock clock) : super(_initial(dayOf(clock.nowUtc())));

  static DeliveryCalendarState _initial(DateTime today) =>
      DeliveryCalendarState(
        month: DateTime(today.year, today.month),
        selected: today,
        today: today,
      );

  final OrderRepository _orders;
  StreamSubscription<List<Order>>? _subscription;
  List<Order> _open = const [];

  void start() {
    unawaited(_subscription?.cancel());
    _subscription = _orders.watchOrders().listen((orders) {
      _open = [
        for (final o in orders)
          if (o.status.isOpen) o,
      ];
      _publish();
    });
  }

  void select(DateTime day) {
    emit(state.copyWith(selected: dayOf(day)));
    _publish();
  }

  /// Moves the grid by [months] (−1 back, +1 forward).
  void shiftMonth(int months) => emit(
    state.copyWith(
      month: DateTime(state.month.year, state.month.month + months),
    ),
  );

  void _publish() {
    final days = <DateTime, DayLoad>{};
    for (final o in _open) {
      final day = dayOf(o.dueAt);
      final load = days[day] ?? const DayLoad();
      days[day] = DayLoad(
        orders: load.orders + 1,
        pieces: load.pieces + o.pieces,
        late: load.late || day.isBefore(state.today),
        express: load.express || o.isExpress,
      );
    }
    final selected = [
      for (final o in _open)
        if (dayOf(o.dueAt) == state.selected) o,
    ]..sort((a, b) => a.dueAt.compareTo(b.dueAt));
    emit(state.copyWith(isLoaded: true, days: days, selectedOrders: selected));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}

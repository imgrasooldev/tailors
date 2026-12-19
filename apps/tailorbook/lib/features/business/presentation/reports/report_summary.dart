import 'package:equatable/equatable.dart';

import '../../../../core/domain/entities/order.dart';
import '../../../../core/domain/entities/payment.dart';

/// Which stretch of time a report covers.
enum ReportPeriod { thisMonth, lastMonth, last3Months, thisYear }

/// A half-open local date range [start, end).
class ReportRange extends Equatable {
  const new(this.period, this.start, this.end);

  factory of(ReportPeriod period, DateTime nowUtc) {
    final now = nowUtc.toLocal();
    final month = DateTime(now.year, now.month);
    return switch (period) {
      ReportPeriod.thisMonth => ReportRange(
        period,
        month,
        DateTime(now.year, now.month + 1),
      ),
      ReportPeriod.lastMonth => ReportRange(
        period,
        DateTime(now.year, now.month - 1),
        month,
      ),
      ReportPeriod.last3Months => ReportRange(
        period,
        DateTime(now.year, now.month - 2),
        DateTime(now.year, now.month + 1),
      ),
      ReportPeriod.thisYear => ReportRange(
        period,
        DateTime(now.year),
        DateTime(now.year + 1),
      ),
    };
  }

  final ReportPeriod period;
  final DateTime start;
  final DateTime end;

  bool contains(DateTime utc) {
    final local = utc.toLocal();
    return !local.isBefore(start) && local.isBefore(end);
  }

  @override
  List<Object?> get props => [period, start, end];
}

typedef GarmentCount = ({String key, String name, int pieces, int revenue});

/// Business numbers for one period, computed from plain lists so it can
/// be tested without a database.
class ReportSummary extends Equatable {
  const new({
    required this.range,
    this.collected = 0,
    this.refunded = 0,
    this.expenses = 0,
    this.ordersBooked = 0,
    this.ordersDelivered = 0,
    this.bookedValue = 0,
    this.outstanding = 0,
    this.piecesBooked = 0,
    this.topGarments = const [],
    this.byMethod = const [],
    this.expensesByCategory = const [],
  });

  factory compute({
    required ReportRange range,
    required List<Order> orders,
    required List<Payment> payments,
    required List<Expense> expenses,
  }) {
    var collected = 0;
    var refunded = 0;
    final methods = <PaymentMethod, int>{};
    for (final p in payments.where((p) => range.contains(p.paidAt))) {
      if (p.kind == PaymentKind.refund) {
        refunded += p.amount;
      } else {
        collected += p.amount;
      }
      methods.update(
        p.method,
        (v) => v + p.signedAmount,
        ifAbsent: () => p.signedAmount,
      );
    }

    final spent = <ExpenseCategory, int>{};
    for (final e in expenses.where((e) => range.contains(e.spentAt))) {
      spent.update(e.category, (v) => v + e.amount, ifAbsent: () => e.amount);
    }

    final booked = orders
        .where((o) => o.status != OrderStatus.cancelled)
        .where((o) => range.contains(o.bookedAt))
        .toList();
    final garments = <String, GarmentCount>{};
    for (final item in booked.expand((o) => o.items)) {
      final old = garments[item.garmentKey];
      garments[item.garmentKey] = (
        key: item.garmentKey,
        name: item.garmentName,
        pieces: (old?.pieces ?? 0) + item.quantity,
        revenue: (old?.revenue ?? 0) + item.total,
      );
    }

    List<(K, int)> sorted<K>(Map<K, int> m) =>
        [for (final e in m.entries) (e.key, e.value)]
          ..sort((a, b) => b.$2.compareTo(a.$2));

    return ReportSummary(
      range: range,
      collected: collected,
      refunded: refunded,
      expenses: spent.values.fold(0, (a, b) => a + b),
      ordersBooked: booked.length,
      ordersDelivered: orders
          .where((o) => o.deliveredAt != null && range.contains(o.deliveredAt!))
          .length,
      bookedValue: booked.fold(0, (sum, o) => sum + o.totals.total),
      outstanding: orders
          .where((o) => o.status != OrderStatus.cancelled && o.balance > 0)
          .fold(0, (sum, o) => sum + o.balance),
      piecesBooked: booked.fold(0, (sum, o) => sum + o.pieces),
      topGarments: garments.values.toList()
        ..sort((a, b) => b.pieces.compareTo(a.pieces)),
      byMethod: sorted(methods),
      expensesByCategory: sorted(spent),
    );
  }

  final ReportRange range;

  /// Money received (advances and payments) in the period.
  final int collected;
  final int refunded;
  final int expenses;
  final int ordersBooked;
  final int ordersDelivered;

  /// Total value of orders booked in the period.
  final int bookedValue;

  /// Balance still owed on all orders, whatever their date.
  final int outstanding;
  final int piecesBooked;
  final List<GarmentCount> topGarments;
  final List<(PaymentMethod, int)> byMethod;
  final List<(ExpenseCategory, int)> expensesByCategory;

  int get revenue => collected - refunded;
  int get profit => revenue - expenses;

  @override
  List<Object?> get props => [
    range,
    collected,
    refunded,
    expenses,
    ordersBooked,
    ordersDelivered,
    bookedValue,
    outstanding,
    piecesBooked,
    topGarments,
    byMethod,
    expensesByCategory,
  ];
}

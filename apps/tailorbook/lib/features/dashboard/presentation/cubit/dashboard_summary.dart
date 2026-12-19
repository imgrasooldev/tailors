import 'package:equatable/equatable.dart';

import '../../../../core/domain/entities/order.dart';
import '../../../../core/domain/entities/payment.dart';

/// Everything the Home tab shows, computed once from the live data.
class DashboardSummary extends Equatable {
  const new({
    this.activeOrders = 0,
    this.dueToday = 0,
    this.overdue = 0,
    this.readyForPickup = 0,
    this.oldestWaitingDays = 0,
    this.monthRevenue = 0,
    this.outstanding = 0,
    this.dueSoon = const [],
    this.overdueOrders = const [],
    this.weeklyBookings = const [0, 0, 0, 0, 0, 0, 0],
    this.weekStart,
    this.pipeline = const {},
    this.totalOrders = 0,
  });

  /// [now] is UTC; days are counted on the local calendar.
  factory compute({
    required List<Order> orders,
    required List<Payment> monthPayments,
    required List<ProductionCard> production,
    required DateTime now,
  }) {
    final open = orders.where((o) => o.status.isOpen).toList();
    final dueSoon = open.where((o) {
      final d = localDaysBetween(now, o.dueAt);
      return d >= 0 && d <= 1;
    }).toList()..sort((a, b) => a.dueAt.compareTo(b.dueAt));
    final overdue =
        open.where((o) => localDaysBetween(now, o.dueAt) < 0).toList()
          ..sort((a, b) => a.dueAt.compareTo(b.dueAt));

    final today = _localDay(now);
    final weekStart = today.subtract(const Duration(days: 6));
    final weekly = List<int>.filled(7, 0);
    for (final o in orders) {
      if (o.status == OrderStatus.cancelled) continue;
      final index = _localDay(o.bookedAt).difference(weekStart).inDays;
      if (index >= 0 && index < 7) weekly[index]++;
    }

    final pipeline = <ProductionStage, int>{
      for (final stage in ProductionStage.board) stage: 0,
    };
    for (final card in production) {
      pipeline.update(
        card.item.stage,
        (v) => v + card.item.quantity,
        ifAbsent: () => card.item.quantity,
      );
    }

    return DashboardSummary(
      activeOrders: open.length,
      dueToday: open.where((o) => localDaysBetween(now, o.dueAt) == 0).length,
      overdue: overdue.length,
      readyForPickup: open.where((o) => o.status == OrderStatus.ready).length,
      oldestWaitingDays: open.where((o) => o.status == OrderStatus.ready).fold(
        0,
        (oldest, o) {
          final days = o.daysWaiting(now);
          return days > oldest ? days : oldest;
        },
      ),
      monthRevenue: monthPayments.fold(0, (sum, p) => sum + p.signedAmount),
      outstanding: orders
          .where((o) => o.status != OrderStatus.cancelled && o.balance > 0)
          .fold(0, (sum, o) => sum + o.balance),
      dueSoon: dueSoon,
      overdueOrders: overdue,
      weeklyBookings: weekly,
      weekStart: weekStart,
      pipeline: pipeline,
      totalOrders: orders.length,
    );
  }

  final int activeOrders;
  final int dueToday;
  final int overdue;
  final int readyForPickup;

  /// Days the longest-waiting ready order has sat uncollected.
  final int oldestWaitingDays;

  /// Minor units received this calendar month (refunds subtracted).
  final int monthRevenue;

  /// Minor units still owed on all non-cancelled orders.
  final int outstanding;

  /// Open orders due today or tomorrow, soonest first.
  final List<Order> dueSoon;
  final List<Order> overdueOrders;

  /// Bookings per local day, oldest first; the last entry is today.
  final List<int> weeklyBookings;
  final DateTime? weekStart;

  /// Pieces at each workshop stage.
  final Map<ProductionStage, int> pipeline;
  final int totalOrders;

  int get piecesInWorkshop => pipeline.values.fold(0, (a, b) => a + b);

  static DateTime _localDay(DateTime utc) {
    final l = utc.toLocal();
    return DateTime(l.year, l.month, l.day);
  }

  /// Whole local calendar days from [fromUtc] to [toUtc].
  static int localDaysBetween(DateTime fromUtc, DateTime toUtc) =>
      _localDay(toUtc).difference(_localDay(fromUtc)).inDays;

  @override
  List<Object?> get props => [
    activeOrders,
    dueToday,
    overdue,
    readyForPickup,
    oldestWaitingDays,
    monthRevenue,
    outstanding,
    dueSoon,
    overdueOrders,
    weeklyBookings,
    weekStart,
    pipeline,
    totalOrders,
  ];
}

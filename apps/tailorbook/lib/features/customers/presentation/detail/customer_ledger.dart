import 'package:equatable/equatable.dart';

import '../../../../core/domain/entities/order.dart';
import '../../../../core/domain/entities/payment.dart';

enum LedgerKind { order, payment, refund }

/// One line of a customer's khata: an order adds to what they owe, a payment
/// takes it down, a refund puts it back up.
class LedgerEntry extends Equatable {
  const new({
    required this.kind,
    required this.at,
    required this.amount,
    required this.balanceAfter,
    this.orderId,
    this.orderNumber = '',
    this.payment,
  });

  final LedgerKind kind;
  final DateTime at;

  /// Always positive, minor units; [kind] says which way it went.
  final int amount;

  /// What the customer owes after this line, minor units.
  final int balanceAfter;
  final String? orderId;
  final String orderNumber;
  final Payment? payment;

  /// Raises the balance (order or refund).
  bool get isDebit => kind != LedgerKind.payment;

  @override
  List<Object?> get props => [
    kind,
    at,
    amount,
    balanceAfter,
    orderId,
    orderNumber,
    payment,
  ];
}

/// The customer's account, newest line first, with the running balance.
/// Cancelled orders are left out, as they are from every total.
List<LedgerEntry> buildLedger(List<Order> orders, List<Payment> payments) {
  final billable = {
    for (final o in orders)
      if (o.status != OrderStatus.cancelled) o.id: o,
  };
  final numbers = {for (final o in orders) o.id: o.number};
  final lines =
      <(DateTime, int, LedgerKind, int, String?, Payment?)>[
        for (final o in billable.values)
          (o.bookedAt, 0, LedgerKind.order, o.totals.total, o.id, null),
        for (final p in payments)
          if (p.orderId == null || billable.containsKey(p.orderId))
            (
              p.paidAt,
              1,
              p.signedAmount < 0 ? LedgerKind.refund : LedgerKind.payment,
              p.amount,
              p.orderId,
              p,
            ),
      ]..sort((a, b) {
        final byTime = a.$1.compareTo(b.$1);
        // Same moment: the order comes before the advance paid on it.
        return byTime != 0 ? byTime : a.$2.compareTo(b.$2);
      });

  var balance = 0;
  final entries = <LedgerEntry>[];
  for (final (at, _, kind, amount, orderId, payment) in lines) {
    balance += kind == LedgerKind.payment ? -amount : amount;
    entries.add(
      LedgerEntry(
        kind: kind,
        at: at,
        amount: amount,
        balanceAfter: balance,
        orderId: orderId,
        orderNumber: orderId == null ? '' : numbers[orderId] ?? '',
        payment: payment,
      ),
    );
  }
  return entries.reversed.toList();
}

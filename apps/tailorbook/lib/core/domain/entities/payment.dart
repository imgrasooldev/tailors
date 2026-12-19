import 'package:equatable/equatable.dart';
import 'package:kit_core/kit_core.dart';

enum PaymentMethod { cash, bankTransfer, card, mobileWallet, other }

enum PaymentKind {
  advance,
  payment,
  refund;

  /// Refunds take money back out.
  int signed(int amount) => this == refund ? -amount : amount;
}

/// Money received from (or returned to) a customer.
class Payment extends Equatable {
  const new({
    required this.id,
    required this.customerId,
    required this.amount,
    required this.paidAt,
    this.orderId,
    this.method = PaymentMethod.cash,
    this.kind = PaymentKind.payment,
    this.note = '',
  });

  final String id;
  final String customerId;
  final String? orderId;

  /// Always positive, minor units. [kind] says which way it went.
  final int amount;
  final PaymentMethod method;
  final PaymentKind kind;
  final DateTime paidAt;
  final String note;

  int get signedAmount => kind.signed(amount);

  @override
  List<Object?> get props => [
    id,
    customerId,
    orderId,
    amount,
    method,
    kind,
    paidAt,
    note,
  ];
}

class PaymentDraft extends Equatable {
  const new({
    required this.customerId,
    required this.amount,
    required this.paidAt,
    this.orderId,
    this.method = PaymentMethod.cash,
    this.kind = PaymentKind.payment,
    this.note = '',
  });

  static const amountRequired = 'amount_required';

  final String customerId;
  final String? orderId;
  final int amount;
  final PaymentMethod method;
  final PaymentKind kind;
  final DateTime paidAt;
  final String note;

  ValidationFailure? validate() => amount <= 0
      ? const ValidationFailure(fieldErrors: {'amount': amountRequired})
      : null;

  @override
  List<Object?> get props => [
    customerId,
    orderId,
    amount,
    method,
    kind,
    paidAt,
    note,
  ];
}

enum ExpenseCategory {
  rent,
  electricity,
  salaries,
  fabric,
  materials,
  transport,
  machinery,
  maintenance,
  packaging,
  marketing,
  other,
}

/// Money the shop spent.
class Expense extends Equatable {
  const new({
    required this.id,
    required this.category,
    required this.amount,
    required this.spentAt,
    this.note = '',
  });

  final String id;
  final ExpenseCategory category;
  final int amount;
  final DateTime spentAt;
  final String note;

  @override
  List<Object?> get props => [id, category, amount, spentAt, note];
}

class ExpenseDraft extends Equatable {
  const new({
    required this.category,
    required this.amount,
    required this.spentAt,
    this.id,
    this.note = '',
  });

  static const amountRequired = 'amount_required';

  final String? id;
  final ExpenseCategory category;
  final int amount;
  final DateTime spentAt;
  final String note;

  ValidationFailure? validate() => amount <= 0
      ? const ValidationFailure(fieldErrors: {'amount': amountRequired})
      : null;

  @override
  List<Object?> get props => [id, category, amount, spentAt, note];
}

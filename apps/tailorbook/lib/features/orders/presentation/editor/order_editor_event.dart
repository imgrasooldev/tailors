part of 'order_editor_bloc.dart';

sealed class OrderEditorEvent {
  const new();
}

/// Screen opened. [orderId] edits; [duplicateOf] copies an order into a new
/// one; [customerId] preselects the customer of a new order.
final class OrderEditorStarted extends OrderEditorEvent {
  const new({this.orderId, this.customerId, this.duplicateOf});
  final String? orderId;
  final String? customerId;
  final String? duplicateOf;
}

final class OrderEditorCustomerSelected extends OrderEditorEvent {
  const new(this.customer);
  final Customer customer;
}

final class OrderEditorItemAdded extends OrderEditorEvent {
  const new(this.item);
  final OrderItemDraft item;
}

final class OrderEditorItemChanged extends OrderEditorEvent {
  const new(this.index, this.item);
  final int index;
  final OrderItemDraft item;
}

final class OrderEditorItemRemoved extends OrderEditorEvent {
  const new(this.index);
  final int index;
}

final class OrderEditorDatesChanged extends OrderEditorEvent {
  const new({this.bookedAt, this.dueAt, this.trialAt, this.clearTrial = false});
  final DateTime? bookedAt;
  final DateTime? dueAt;
  final DateTime? trialAt;
  final bool clearTrial;
}

/// Any money or flag below the pieces.
final class OrderEditorTermsChanged extends OrderEditorEvent {
  const new({
    this.isExpress,
    this.discount,
    this.surcharge,
    this.taxPercent,
    this.advance,
    this.advanceMethod,
    this.notes,
  });
  final bool? isExpress;
  final int? discount;
  final int? surcharge;
  final double? taxPercent;
  final int? advance;
  final PaymentMethod? advanceMethod;
  final String? notes;
}

final class OrderEditorSaved extends OrderEditorEvent {
  const new();
}

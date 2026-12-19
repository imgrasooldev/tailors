import 'package:equatable/equatable.dart';
import 'package:kit_core/kit_core.dart';

import 'measurement.dart';
import 'payment.dart';

/// Where a garment is on the workshop floor. Order matters: later stages
/// come after earlier ones.
enum ProductionStage {
  received,
  cutting,
  stitching,
  finishing,
  trial,
  ready,
  delivered;

  ProductionStage? get next =>
      index + 1 < values.length ? values[index + 1] : null;
  ProductionStage? get previous => index > 0 ? values[index - 1] : null;

  /// Stages shown on the workshop board (delivered pieces leave it).
  static const List<ProductionStage> board = [
    received,
    cutting,
    stitching,
    finishing,
    trial,
    ready,
  ];
}

/// The order as a whole. Derived from its pieces unless cancelled.
enum OrderStatus {
  booked,
  inProgress,
  trial,
  ready,
  delivered,
  cancelled;

  bool get isOpen => this != delivered && this != cancelled;

  /// The slowest piece decides: an order is ready only when every piece is.
  static OrderStatus fromStages(Iterable<ProductionStage> stages) {
    if (stages.isEmpty) return booked;
    final slowest = stages.reduce((a, b) => a.index <= b.index ? a : b);
    return switch (slowest) {
      ProductionStage.received => booked,
      ProductionStage.cutting ||
      ProductionStage.stitching ||
      ProductionStage.finishing => inProgress,
      ProductionStage.trial => trial,
      ProductionStage.ready => ready,
      ProductionStage.delivered => delivered,
    };
  }
}

/// Who supplied the cloth.
enum FabricSource { customer, shop }

/// One garment line in an order, with the measurements and design it is
/// cut with. The measurements are a snapshot: later changes to the
/// customer's sizes never alter an order already booked.
class OrderItem extends Equatable {
  const new({
    required this.id,
    required this.garmentKey,
    required this.garmentName,
    required this.quantity,
    required this.unitPrice,
    this.measurements = const {},
    this.fit = FitPreference.regular,
    this.styles = const {},
    this.fabricSource = FabricSource.customer,
    this.fabricNotes = '',
    this.notes = '',
    this.stage = ProductionStage.received,
    this.workerId,
    this.workerRate = 0,
    this.stitchedAt,
  });

  final String id;
  final String garmentKey;

  /// Name at booking time, so renamed custom garments keep old invoices.
  final String garmentName;
  final int quantity;

  /// Minor units (paisa / cents) per piece.
  final int unitPrice;

  /// Field key → inches.
  final Map<String, double> measurements;
  final FitPreference fit;

  /// Style group key → option key, or free text for "custom".
  final Map<String, String> styles;
  final FabricSource fabricSource;
  final String fabricNotes;
  final String notes;
  final ProductionStage stage;

  /// The karigar stitching this piece, if assigned.
  final String? workerId;

  /// What the karigar earns per piece (minor units).
  final int workerRate;

  /// When the piece left stitching; the karigar has earned it from then.
  final DateTime? stitchedAt;

  int get total => unitPrice * quantity;

  bool get isStitched => stage.index > ProductionStage.stitching.index;

  OrderItem copyWith({ProductionStage? stage}) => OrderItem(
    id: id,
    garmentKey: garmentKey,
    garmentName: garmentName,
    quantity: quantity,
    unitPrice: unitPrice,
    measurements: measurements,
    fit: fit,
    styles: styles,
    fabricSource: fabricSource,
    fabricNotes: fabricNotes,
    notes: notes,
    stage: stage ?? this.stage,
    workerId: workerId,
    workerRate: workerRate,
    stitchedAt: stitchedAt,
  );

  @override
  List<Object?> get props => [
    id,
    garmentKey,
    garmentName,
    quantity,
    unitPrice,
    measurements,
    fit,
    styles,
    fabricSource,
    fabricNotes,
    notes,
    stage,
    workerId,
    workerRate,
    stitchedAt,
  ];
}

/// Money of an order, all in minor units.
class OrderTotals extends Equatable {
  const new({
    required this.subtotal,
    required this.discount,
    required this.surcharge,
    required this.taxPercent,
  });

  factory of(
    Iterable<OrderItem> items, {
    required int discount,
    required int surcharge,
    required double taxPercent,
  }) => OrderTotals(
    subtotal: items.fold(0, (sum, item) => sum + item.total),
    discount: discount,
    surcharge: surcharge,
    taxPercent: taxPercent,
  );

  final int subtotal;
  final int discount;

  /// Express / extra charges.
  final int surcharge;
  final double taxPercent;

  int get taxable => (subtotal - discount + surcharge).clamp(0, 1 << 52);
  int get tax => (taxable * taxPercent / 100).round();
  int get total => taxable + tax;

  @override
  List<Object?> get props => [subtotal, discount, surcharge, taxPercent];
}

class Order extends Equatable {
  const new({
    required this.id,
    required this.number,
    required this.customerId,
    required this.customerName,
    required this.status,
    required this.bookedAt,
    required this.dueAt,
    required this.items,
    required this.createdAt,
    required this.updatedAt,
    this.customerPhone = '',
    this.trialAt,
    this.deliveredAt,
    this.isExpress = false,
    this.discount = 0,
    this.surcharge = 0,
    this.taxPercent = 0,
    this.paid = 0,
    this.notes = '',
    this.rack = '',
    this.readyAt,
  });

  final String id;

  /// Printed number, e.g. `ORD-1042`.
  final String number;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final OrderStatus status;
  final DateTime bookedAt;
  final DateTime? trialAt;
  final DateTime dueAt;
  final DateTime? deliveredAt;
  final bool isExpress;
  final int discount;
  final int surcharge;
  final double taxPercent;

  /// Sum of payments minus refunds, minor units.
  final int paid;
  final String notes;

  /// Where the finished order hangs, e.g. "B-12".
  final String rack;

  /// When the order became ready to collect (null while in work).
  final DateTime? readyAt;
  final List<OrderItem> items;
  final DateTime createdAt;
  final DateTime updatedAt;

  OrderTotals get totals => OrderTotals.of(
    items,
    discount: discount,
    surcharge: surcharge,
    taxPercent: taxPercent,
  );

  int get balance => totals.total - paid;
  bool get isPaid => balance <= 0;
  int get pieces => items.fold(0, (sum, item) => sum + item.quantity);

  /// Whole days a ready order has waited for pickup at [now].
  int daysWaiting(DateTime now) =>
      status == OrderStatus.ready && readyAt != null
      ? now.difference(readyAt!).inDays
      : 0;

  /// Open and past its due date at [now].
  bool isOverdue(DateTime now) => status.isOpen && dueAt.isBefore(now);

  /// 0–1: how far along the workshop the pieces are.
  double get progress {
    if (items.isEmpty) return 0;
    const last = ProductionStage.ready;
    final done = items.fold<double>(
      0,
      (sum, i) => sum + (i.stage.index.clamp(0, last.index) / last.index),
    );
    return done / items.length;
  }

  @override
  List<Object?> get props => [
    id,
    number,
    customerId,
    customerName,
    customerPhone,
    status,
    bookedAt,
    trialAt,
    dueAt,
    deliveredAt,
    isExpress,
    discount,
    surcharge,
    taxPercent,
    paid,
    notes,
    rack,
    readyAt,
    items,
    createdAt,
    updatedAt,
  ];
}

/// A line the user is building in the order form.
class OrderItemDraft extends Equatable {
  const new({
    required this.garmentKey,
    required this.garmentName,
    this.id,
    this.quantity = 1,
    this.unitPrice = 0,
    this.measurements = const {},
    this.fit = FitPreference.regular,
    this.styles = const {},
    this.fabricSource = FabricSource.customer,
    this.fabricNotes = '',
    this.notes = '',
  });

  factory fromItem(OrderItem i) => OrderItemDraft(
    id: i.id,
    garmentKey: i.garmentKey,
    garmentName: i.garmentName,
    quantity: i.quantity,
    unitPrice: i.unitPrice,
    measurements: i.measurements,
    fit: i.fit,
    styles: i.styles,
    fabricSource: i.fabricSource,
    fabricNotes: i.fabricNotes,
    notes: i.notes,
  );

  final String? id;
  final String garmentKey;
  final String garmentName;
  final int quantity;
  final int unitPrice;
  final Map<String, double> measurements;
  final FitPreference fit;
  final Map<String, String> styles;
  final FabricSource fabricSource;
  final String fabricNotes;
  final String notes;

  int get total => unitPrice * quantity;

  OrderItemDraft copyWith({
    int? quantity,
    int? unitPrice,
    Map<String, double>? measurements,
    FitPreference? fit,
    Map<String, String>? styles,
    FabricSource? fabricSource,
    String? fabricNotes,
    String? notes,
  }) => OrderItemDraft(
    id: id,
    garmentKey: garmentKey,
    garmentName: garmentName,
    quantity: quantity ?? this.quantity,
    unitPrice: unitPrice ?? this.unitPrice,
    measurements: measurements ?? this.measurements,
    fit: fit ?? this.fit,
    styles: styles ?? this.styles,
    fabricSource: fabricSource ?? this.fabricSource,
    fabricNotes: fabricNotes ?? this.fabricNotes,
    notes: notes ?? this.notes,
  );

  @override
  List<Object?> get props => [
    id,
    garmentKey,
    garmentName,
    quantity,
    unitPrice,
    measurements,
    fit,
    styles,
    fabricSource,
    fabricNotes,
    notes,
  ];
}

class OrderDraft extends Equatable {
  const new({
    required this.customerId,
    required this.bookedAt,
    required this.dueAt,
    this.id,
    this.items = const [],
    this.trialAt,
    this.isExpress = false,
    this.discount = 0,
    this.surcharge = 0,
    this.taxPercent = 0,
    this.advance = 0,
    this.advanceMethod = PaymentMethod.cash,
    this.notes = '',
  });

  static const customerRequired = 'customer_required';
  static const itemsRequired = 'items_required';
  static const dueBeforeBooking = 'due_before_booking';
  static const quantityInvalid = 'quantity_invalid';
  static const amountInvalid = 'amount_invalid';

  final String? id;
  final String customerId;
  final List<OrderItemDraft> items;
  final DateTime bookedAt;
  final DateTime? trialAt;
  final DateTime dueAt;
  final bool isExpress;
  final int discount;
  final int surcharge;
  final double taxPercent;

  /// Paid at booking; recorded as an advance payment. New orders only.
  final int advance;

  final PaymentMethod advanceMethod;
  final String notes;

  bool get isNew => id == null;

  int get subtotal => items.fold(0, (sum, i) => sum + i.total);
  int get total {
    final taxable = (subtotal - discount + surcharge).clamp(0, 1 << 52);
    return taxable + (taxable * taxPercent / 100).round();
  }

  ValidationFailure? validate() {
    final errors = <String, String>{
      if (customerId.isEmpty) 'customer': customerRequired,
      if (items.isEmpty) 'items': itemsRequired,
      if (items.any((i) => i.quantity < 1)) 'items': quantityInvalid,
      if (dueAt.isBefore(
        DateTime.utc(bookedAt.year, bookedAt.month, bookedAt.day),
      ))
        'dueAt': dueBeforeBooking,
      if (discount < 0 || surcharge < 0 || advance < 0)
        'amounts': amountInvalid,
      if (items.any((i) => i.unitPrice < 0)) 'items': amountInvalid,
    };
    return errors.isEmpty ? null : ValidationFailure(fieldErrors: errors);
  }

  OrderDraft copyWith({
    String? customerId,
    List<OrderItemDraft>? items,
    DateTime? bookedAt,
    DateTime? trialAt,
    bool clearTrial = false,
    DateTime? dueAt,
    bool? isExpress,
    int? discount,
    int? surcharge,
    double? taxPercent,
    int? advance,
    PaymentMethod? advanceMethod,
    String? notes,
  }) => OrderDraft(
    id: id,
    customerId: customerId ?? this.customerId,
    items: items ?? this.items,
    bookedAt: bookedAt ?? this.bookedAt,
    trialAt: clearTrial ? null : trialAt ?? this.trialAt,
    dueAt: dueAt ?? this.dueAt,
    isExpress: isExpress ?? this.isExpress,
    discount: discount ?? this.discount,
    surcharge: surcharge ?? this.surcharge,
    taxPercent: taxPercent ?? this.taxPercent,
    advance: advance ?? this.advance,
    advanceMethod: advanceMethod ?? this.advanceMethod,
    notes: notes ?? this.notes,
  );

  @override
  List<Object?> get props => [
    id,
    customerId,
    items,
    bookedAt,
    trialAt,
    dueAt,
    isExpress,
    discount,
    surcharge,
    taxPercent,
    advance,
    advanceMethod,
    notes,
  ];
}

/// One piece on the workshop board, with enough of its order to act on it.
class ProductionCard extends Equatable {
  const new({
    required this.item,
    required this.orderId,
    required this.orderNumber,
    required this.customerName,
    required this.dueAt,
    this.isExpress = false,
  });

  final OrderItem item;
  final String orderId;
  final String orderNumber;
  final String customerName;
  final DateTime dueAt;
  final bool isExpress;

  @override
  List<Object?> get props => [
    item,
    orderId,
    orderNumber,
    customerName,
    dueAt,
    isExpress,
  ];
}

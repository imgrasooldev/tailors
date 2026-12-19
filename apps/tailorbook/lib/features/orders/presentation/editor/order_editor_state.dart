part of 'order_editor_bloc.dart';

enum OrderEditorStatus {
  loading,
  editing,
  saving,

  /// Finished; the page listens and leaves.
  saved,
}

class OrderEditorState extends Equatable {
  const new({
    required this.draft,
    this.status = OrderEditorStatus.loading,
    this.customer,
    this.defaultDeliveryDays = 7,
    this.dueDayOrders = 0,
    this.expressPercent = 0,
    this.surchargeIsAuto = false,
    this.fieldErrors = const {},
    this.failure,
    this.saved,
  });

  final OrderEditorStatus status;
  final OrderDraft draft;
  final Customer? customer;
  final int defaultDeliveryDays;

  /// Other open orders already due on the chosen delivery day.
  final int dueDayOrders;

  /// The shop's express surcharge, % of the subtotal (0 = none).
  final int expressPercent;

  /// The surcharge is the one express added, not typed by the tailor:
  /// it follows the pieces and goes away with express.
  final bool surchargeIsAuto;

  /// The surcharge express adds for [subtotal].
  int expressSurchargeFor(int subtotal) =>
      (subtotal * expressPercent / 100).round();

  /// Field → `OrderDraft` error code.
  final Map<String, String> fieldErrors;
  final Failure? failure;

  /// The stored order once saved.
  final Order? saved;

  bool get isNew => draft.isNew;
  bool get isBusy =>
      status == OrderEditorStatus.loading || status == OrderEditorStatus.saving;

  OrderTotals get totals => OrderTotals(
    subtotal: draft.subtotal,
    discount: draft.discount,
    surcharge: draft.surcharge,
    taxPercent: draft.taxPercent,
  );

  OrderEditorState copyWith({
    OrderEditorStatus? status,
    OrderDraft? draft,
    Customer? customer,
    int? defaultDeliveryDays,
    int? dueDayOrders,
    int? expressPercent,
    bool? surchargeIsAuto,
    Map<String, String>? fieldErrors,
    Failure? failure,
    Order? saved,
  }) => OrderEditorState(
    status: status ?? this.status,
    draft: draft ?? this.draft,
    customer: customer ?? this.customer,
    defaultDeliveryDays: defaultDeliveryDays ?? this.defaultDeliveryDays,
    dueDayOrders: dueDayOrders ?? this.dueDayOrders,
    expressPercent: expressPercent ?? this.expressPercent,
    surchargeIsAuto: surchargeIsAuto ?? this.surchargeIsAuto,
    fieldErrors: fieldErrors ?? this.fieldErrors,
    failure: failure,
    saved: saved ?? this.saved,
  );

  @override
  List<Object?> get props => [
    status,
    draft,
    customer,
    defaultDeliveryDays,
    dueDayOrders,
    expressPercent,
    surchargeIsAuto,
    fieldErrors,
    failure,
    saved,
  ];
}

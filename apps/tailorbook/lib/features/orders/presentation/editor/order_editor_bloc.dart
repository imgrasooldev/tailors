import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';

import '../../../../core/domain/entities/customer.dart';
import '../../../../core/domain/entities/measurement.dart';
import '../../../../core/domain/entities/order.dart';
import '../../../../core/domain/entities/payment.dart';
import '../../../../core/domain/repositories/business_repository.dart';
import '../../../../core/domain/repositories/customer_repository.dart';
import '../../../../core/domain/repositories/measurement_repository.dart';
import '../../../../core/domain/repositories/order_repository.dart';

part 'order_editor_event.dart';
part 'order_editor_state.dart';

/// Book a new order or change one: customer, pieces, dates and money.
///
/// Save uses `droppable()`: tapping "Save" twice books one order.
class OrderEditorBloc extends Bloc<OrderEditorEvent, OrderEditorState> {
  new({
    required this._orders,
    required this._customers,
    required this._measurements,
    required this._business,
    required this._clock,
    this.onSaved,
  }) : super(
         OrderEditorState(
           draft: OrderDraft(
             customerId: '',
             bookedAt: _clock.nowUtc(),
             dueAt: _clock.nowUtc().add(const Duration(days: 7)),
           ),
         ),
       ) {
    on<OrderEditorStarted>(_onStarted);
    on<OrderEditorCustomerSelected>(_onCustomerSelected);
    on<OrderEditorItemAdded>(_onItemAdded);
    on<OrderEditorItemChanged>(_onItemChanged);
    on<OrderEditorItemRemoved>(_onItemRemoved);
    on<OrderEditorDatesChanged>(_onDatesChanged);
    on<OrderEditorTermsChanged>(_onTermsChanged);
    on<OrderEditorSaved>(_onSaved, transformer: droppable());
  }

  final OrderRepository _orders;
  final CustomerRepository _customers;
  final MeasurementRepository _measurements;
  final BusinessRepository _business;
  final Clock _clock;

  /// Runs after every successful save (store-review moments).
  final Future<void> Function()? onSaved;

  /// Newest measurements of the selected customer for [garmentKey], to
  /// prefill a piece. `null` when none were taken.
  Future<MeasurementRecord?> latestMeasurements(String garmentKey) async {
    final customerId = state.draft.customerId;
    if (customerId.isEmpty) return null;
    return (await _measurements.latest(customerId, garmentKey)).valueOrNull;
  }

  Future<void> _onStarted(
    OrderEditorStarted event,
    Emitter<OrderEditorState> emit,
  ) async {
    final profile = (await _business.getProfile()).valueOrNull;
    final days = profile?.defaultDeliveryDays ?? 7;
    final now = _clock.nowUtc();
    var draft = OrderDraft(
      customerId: '',
      bookedAt: now,
      dueAt: _dueFrom(now, days),
      taxPercent: profile?.taxPercent ?? 0,
    );
    Customer? customer;
    Failure? failure;

    final sourceId = event.orderId ?? event.duplicateOf;
    if (sourceId != null) {
      switch (await _orders.getOrder(sourceId)) {
        case Ok(value: final order):
          final items = order.items.map(OrderItemDraft.fromItem);
          draft = event.orderId != null
              ? OrderDraft(
                  id: order.id,
                  customerId: order.customerId,
                  items: items.toList(),
                  bookedAt: order.bookedAt,
                  trialAt: order.trialAt,
                  dueAt: order.dueAt,
                  isExpress: order.isExpress,
                  discount: order.discount,
                  surcharge: order.surcharge,
                  taxPercent: order.taxPercent,
                  notes: order.notes,
                )
              // A copy: same pieces and terms, new dates, fresh piece ids.
              : draft.copyWith(
                  customerId: order.customerId,
                  items: [
                    for (final i in items)
                      OrderItemDraft(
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
                      ),
                  ],
                  discount: order.discount,
                  taxPercent: order.taxPercent,
                );
        case Err(failure: final f):
          failure = f;
      }
    }

    final customerId = event.customerId ?? draft.customerId;
    if (customerId.isNotEmpty) {
      customer = (await _customers.getCustomer(customerId)).valueOrNull;
      if (customer != null) draft = draft.copyWith(customerId: customer.id);
    }

    final expressPercent = profile?.expressPercent ?? 0;
    final auto =
        draft.isExpress &&
        expressPercent > 0 &&
        draft.surcharge > 0 &&
        draft.surcharge == (draft.subtotal * expressPercent / 100).round();
    emit(
      OrderEditorState(
        status: OrderEditorStatus.editing,
        draft: draft,
        customer: customer,
        defaultDeliveryDays: days,
        expressPercent: expressPercent,
        surchargeIsAuto: auto,
        dueDayOrders: await _ordersDueOn(draft.dueAt, exceptId: draft.id),
        failure: failure,
      ),
    );
  }

  /// Other open orders due on the same local day as [due]: shown under the
  /// delivery date so the tailor does not overbook a day.
  Future<int> _ordersDueOn(DateTime due, {String? exceptId}) async {
    final local = due.toLocal();
    bool sameDay(DateTime t) {
      final l = t.toLocal();
      return l.year == local.year &&
          l.month == local.month &&
          l.day == local.day;
    }

    try {
      final orders = await _orders.watchOrders().first;
      return orders
          .where((o) => o.status.isOpen && o.id != exceptId && sameDay(o.dueAt))
          .length;
    } on Object {
      return 0; // A hint only; never blocks booking.
    }
  }

  void _onCustomerSelected(
    OrderEditorCustomerSelected event,
    Emitter<OrderEditorState> emit,
  ) => emit(
    state.copyWith(
      customer: event.customer,
      draft: state.draft.copyWith(customerId: event.customer.id),
      fieldErrors: _without('customer'),
    ),
  );

  void _onItemAdded(
    OrderEditorItemAdded event,
    Emitter<OrderEditorState> emit,
  ) => emit(
    state.copyWith(
      draft: _withAutoSurcharge(
        state.draft.copyWith(items: [...state.draft.items, event.item]),
      ),
      fieldErrors: _without('items'),
    ),
  );

  /// Keeps an express surcharge the app added in step with the pieces.
  OrderDraft _withAutoSurcharge(OrderDraft draft) =>
      state.surchargeIsAuto && draft.isExpress
      ? draft.copyWith(surcharge: state.expressSurchargeFor(draft.subtotal))
      : draft;

  void _onItemChanged(
    OrderEditorItemChanged event,
    Emitter<OrderEditorState> emit,
  ) {
    final items = [...state.draft.items];
    if (event.index < 0 || event.index >= items.length) return;
    items[event.index] = event.item;
    emit(
      state.copyWith(
        draft: _withAutoSurcharge(state.draft.copyWith(items: items)),
        fieldErrors: _without('items'),
      ),
    );
  }

  void _onItemRemoved(
    OrderEditorItemRemoved event,
    Emitter<OrderEditorState> emit,
  ) {
    final items = [...state.draft.items];
    if (event.index < 0 || event.index >= items.length) return;
    items.removeAt(event.index);
    emit(
      state.copyWith(
        draft: _withAutoSurcharge(state.draft.copyWith(items: items)),
      ),
    );
  }

  Future<void> _onDatesChanged(
    OrderEditorDatesChanged event,
    Emitter<OrderEditorState> emit,
  ) async {
    final draft = state.draft.copyWith(
      bookedAt: event.bookedAt,
      dueAt: event.dueAt,
      trialAt: event.trialAt,
      clearTrial: event.clearTrial,
    );
    emit(state.copyWith(draft: draft, fieldErrors: _without('dueAt')));
    if (event.dueAt == null) return;
    final load = await _ordersDueOn(draft.dueAt, exceptId: draft.id);
    // A later date change may have finished first.
    if (state.draft.dueAt == draft.dueAt) {
      emit(state.copyWith(dueDayOrders: load));
    }
  }

  void _onTermsChanged(
    OrderEditorTermsChanged event,
    Emitter<OrderEditorState> emit,
  ) {
    var draft = state.draft.copyWith(
      isExpress: event.isExpress,
      discount: event.discount,
      surcharge: event.surcharge,
      taxPercent: event.taxPercent,
      advance: event.advance,
      advanceMethod: event.advanceMethod,
      notes: event.notes,
    );
    // Typing a surcharge makes it the tailor's own: express stops touching it.
    var auto = event.surcharge == null && state.surchargeIsAuto;
    final expressChanged =
        event.isExpress != null && event.isExpress != state.draft.isExpress;
    if (expressChanged && event.surcharge == null) {
      if (draft.isExpress &&
          state.expressPercent > 0 &&
          (draft.surcharge == 0 || auto)) {
        draft = draft.copyWith(
          surcharge: state.expressSurchargeFor(draft.subtotal),
        );
        auto = true;
      } else if (!draft.isExpress && auto) {
        draft = draft.copyWith(surcharge: 0);
        auto = false;
      }
    }
    emit(
      state.copyWith(
        draft: draft,
        surchargeIsAuto: auto,
        fieldErrors: _without('amounts'),
      ),
    );
  }

  Future<void> _onSaved(
    OrderEditorSaved event,
    Emitter<OrderEditorState> emit,
  ) async {
    emit(
      state.copyWith(status: OrderEditorStatus.saving, fieldErrors: const {}),
    );
    switch (await _orders.saveOrder(state.draft)) {
      case Ok(value: final order):
        emit(state.copyWith(status: OrderEditorStatus.saved, saved: order));
        await onSaved?.call();
      case Err(failure: ValidationFailure(:final fieldErrors)):
        emit(
          state.copyWith(
            status: OrderEditorStatus.editing,
            fieldErrors: fieldErrors,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(status: OrderEditorStatus.editing, failure: failure),
        );
    }
  }

  Map<String, String> _without(String field) =>
      Map.of(state.fieldErrors)..remove(field);

  /// Due dates are calendar days: evening of the day, local time.
  static DateTime _dueFrom(DateTime bookedUtc, int days) {
    final local = bookedUtc.toLocal();
    return DateTime(local.year, local.month, local.day + days, 18).toUtc();
  }
}

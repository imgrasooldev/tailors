import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';

import '../../../../core/domain/catalog/garment_library.dart';
import '../../../../core/domain/catalog/measurement_fields.dart';
import '../../../../core/domain/entities/customer.dart';
import '../../../../core/domain/entities/garment_settings.dart';
import '../../../../core/domain/entities/measurement.dart';
import '../../../../core/domain/repositories/customer_repository.dart';
import '../../../../core/domain/repositories/garment_repository.dart';
import '../../../../core/domain/repositories/measurement_repository.dart';

part 'measurement_editor_event.dart';
part 'measurement_editor_state.dart';

/// Taking measurements for one customer and one garment.
///
/// Every save is a new version; the newest older version is shown next to
/// each field so changes stand out, and can be copied in one tap.
class MeasurementEditorBloc
    extends Bloc<MeasurementEditorEvent, MeasurementEditorState> {
  new({
    required this._customers,
    required this._measurements,
    required this._garments,
    this.onSaved,
  }) : super(const MeasurementEditorState()) {
    on<MeasurementEditorStarted>(_onStarted, transformer: droppable());
    on<MeasurementEditorGarmentSelected>(_onGarmentSelected);
    on<MeasurementEditorValueChanged>(_onValueChanged);
    on<MeasurementEditorFitChanged>(
      (e, emit) => emit(state.copyWith(fit: e.fit)),
    );
    on<MeasurementEditorNotesChanged>(
      (e, emit) => emit(state.copyWith(notes: e.notes)),
    );
    on<MeasurementEditorPreviousCopied>(_onPreviousCopied);
    on<MeasurementEditorCleared>(_onCleared);
    on<MeasurementEditorSaved>(_onSaved, transformer: droppable());
  }

  final CustomerRepository _customers;
  final MeasurementRepository _measurements;
  final GarmentRepository _garments;

  /// Runs after each successful save (store review prompt).
  final Future<void> Function()? onSaved;

  List<MeasurementRecord> _history = const [];
  GarmentCatalog _catalog = const GarmentCatalog();

  Future<void> _onStarted(
    MeasurementEditorStarted event,
    Emitter<MeasurementEditorState> emit,
  ) async {
    _catalog = await _garments.currentCatalog();
    final customer = await _customers.getCustomer(event.customerId);
    if (customer case Err(:final failure)) {
      emit(
        state.copyWith(
          status: MeasurementEditorStatus.failure,
          failure: failure,
        ),
      );
      return;
    }
    _history = await _measurements
        .watchForCustomer(event.customerId)
        .first
        .catchError((Object _) => const <MeasurementRecord>[]);

    final from = event.fromId == null
        ? null
        : _history.where((r) => r.id == event.fromId).firstOrNull;
    final garmentKey = from?.garmentKey ?? event.garmentKey;
    final garment = garmentKey == null ? null : _catalog.garment(garmentKey);

    emit(
      state.copyWith(
        status: garment == null
            ? MeasurementEditorStatus.choosingGarment
            : MeasurementEditorStatus.editing,
        customer: customer.valueOrNull,
        measuredGarments: _history.map((r) => r.garmentKey).toSet(),
      ),
    );
    if (garment != null) {
      _select(garment, emit, copyFrom: from);
    }
  }

  void _onGarmentSelected(
    MeasurementEditorGarmentSelected event,
    Emitter<MeasurementEditorState> emit,
  ) => _select(event.garment, emit);

  void _select(
    GarmentType garment,
    Emitter<MeasurementEditorState> emit, {
    MeasurementRecord? copyFrom,
  }) {
    final previous = _history
        .where((r) => r.garmentKey == garment.key)
        .firstOrNull;
    final source = copyFrom;
    emit(
      MeasurementEditorState(
        status: MeasurementEditorStatus.editing,
        customer: state.customer,
        measuredGarments: state.measuredGarments,
        garment: garment,
        fields: _catalog.fieldsOf(garment),
        previous: previous,
        values: source?.values ?? const {},
        fit: source?.fit ?? previous?.fit ?? FitPreference.regular,
        notes: source?.notes ?? '',
        revision: state.revision + 1,
      ),
    );
  }

  void _onValueChanged(
    MeasurementEditorValueChanged event,
    Emitter<MeasurementEditorState> emit,
  ) {
    final values = Map.of(state.values);
    final value = event.inches;
    if (value == null || value <= 0) {
      values.remove(event.fieldKey);
    } else {
      values[event.fieldKey] = value;
    }
    final errors = Map.of(state.fieldErrors)
      ..remove(event.fieldKey)
      ..remove('values');
    emit(state.copyWith(values: values, fieldErrors: errors));
  }

  void _onPreviousCopied(
    MeasurementEditorPreviousCopied event,
    Emitter<MeasurementEditorState> emit,
  ) {
    final previous = state.previous;
    if (previous == null) return;
    emit(
      state.copyWith(
        values: {...previous.values, ...state.values},
        fit: previous.fit,
        notes: state.notes.isEmpty ? previous.notes : state.notes,
        fieldErrors: const {},
        revision: state.revision + 1,
      ),
    );
  }

  void _onCleared(
    MeasurementEditorCleared event,
    Emitter<MeasurementEditorState> emit,
  ) => emit(
    state.copyWith(
      values: const {},
      fieldErrors: const {},
      revision: state.revision + 1,
    ),
  );

  Future<void> _onSaved(
    MeasurementEditorSaved event,
    Emitter<MeasurementEditorState> emit,
  ) async {
    final customer = state.customer;
    final garment = state.garment;
    if (customer == null || garment == null) return;
    emit(
      state.copyWith(
        status: MeasurementEditorStatus.saving,
        fieldErrors: const {},
      ),
    );
    final result = await _measurements.save(
      MeasurementDraft(
        customerId: customer.id,
        garmentKey: garment.key,
        values: state.values,
        fit: state.fit,
        notes: state.notes,
      ),
    );
    switch (result) {
      case Ok(value: final record):
        emit(
          state.copyWith(
            status: MeasurementEditorStatus.saved,
            savedRecord: record,
          ),
        );
        await onSaved?.call();
      case Err(failure: ValidationFailure(:final fieldErrors)):
        emit(
          state.copyWith(
            status: MeasurementEditorStatus.editing,
            fieldErrors: fieldErrors,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(
            status: MeasurementEditorStatus.editing,
            failure: failure,
          ),
        );
    }
  }
}

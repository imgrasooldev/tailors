import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';

import '../../../../core/domain/entities/worker.dart';
import '../../../../core/domain/repositories/worker_repository.dart';

enum WorkerEditorStatus { loading, editing, saving, saved, deleted }

class WorkerEditorState extends Equatable {
  const new({
    this.status = WorkerEditorStatus.loading,
    this.draft = const WorkerDraft(name: ''),
    this.fieldErrors = const {},
    this.savedId,
    this.failure,
  });

  final WorkerEditorStatus status;
  final WorkerDraft draft;
  final Map<String, String> fieldErrors;
  final String? savedId;
  final Failure? failure;

  bool get isNew => draft.isNew;
  bool get isBusy =>
      status == WorkerEditorStatus.loading ||
      status == WorkerEditorStatus.saving;

  WorkerEditorState copyWith({
    WorkerEditorStatus? status,
    WorkerDraft? draft,
    Map<String, String>? fieldErrors,
    String? savedId,
    Failure? failure,
  }) => WorkerEditorState(
    status: status ?? this.status,
    draft: draft ?? this.draft,
    fieldErrors: fieldErrors ?? this.fieldErrors,
    savedId: savedId ?? this.savedId,
    failure: failure,
  );

  @override
  List<Object?> get props => [status, draft, fieldErrors, savedId, failure];
}

/// Create / edit / remove one karigar and their rates per garment.
class WorkerEditorCubit extends Cubit<WorkerEditorState> {
  new(this._workers) : super(const WorkerEditorState());

  final WorkerRepository _workers;

  /// [id] null = new karigar.
  Future<void> start([String? id]) async {
    if (id == null) {
      emit(state.copyWith(status: WorkerEditorStatus.editing));
      return;
    }
    switch (await _workers.getWorker(id)) {
      case Ok(value: final worker):
        emit(
          state.copyWith(
            status: WorkerEditorStatus.editing,
            draft: WorkerDraft.fromWorker(worker),
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(status: WorkerEditorStatus.editing, failure: failure),
        );
    }
  }

  void nameChanged(String value) =>
      _update(state.draft.copyWith(name: value), clear: 'name');
  void phoneChanged(String value) =>
      _update(state.draft.copyWith(phone: value));
  void skillChanged(String value) =>
      _update(state.draft.copyWith(skill: value));
  void notesChanged(String value) =>
      _update(state.draft.copyWith(notes: value));
  void activeChanged({required bool active}) =>
      _update(state.draft.copyWith(isActive: active));

  /// [amount] in minor units; 0 or null removes the rate.
  void rateChanged(String garmentKey, int? amount) {
    final rates = {...state.draft.rates};
    if (amount == null || amount == 0) {
      rates.remove(garmentKey);
    } else {
      rates[garmentKey] = amount;
    }
    _update(state.draft.copyWith(rates: rates), clear: 'rates');
  }

  void _update(WorkerDraft draft, {String? clear}) => emit(
    state.copyWith(
      draft: draft,
      fieldErrors: clear == null || !state.fieldErrors.containsKey(clear)
          ? state.fieldErrors
          : ({...state.fieldErrors}..remove(clear)),
    ),
  );

  Future<void> save() async {
    if (state.isBusy) return;
    // Only real rates are kept: blank or zero means "doesn't make this".
    final draft = state.draft.copyWith(
      name: state.draft.name.trim(),
      phone: state.draft.phone.trim(),
      skill: state.draft.skill.trim(),
      notes: state.draft.notes.trim(),
      rates: {
        for (final MapEntry(:key, :value) in state.draft.rates.entries)
          if (value != 0) key: value,
      },
    );
    if (draft.validate() case final invalid?) {
      emit(state.copyWith(fieldErrors: invalid.fieldErrors));
      return;
    }
    emit(state.copyWith(status: WorkerEditorStatus.saving, draft: draft));
    switch (await _workers.saveWorker(draft)) {
      case Ok(value: final worker):
        emit(
          state.copyWith(
            status: WorkerEditorStatus.saved,
            savedId: worker.id,
            fieldErrors: const {},
          ),
        );
      case Err(failure: ValidationFailure(:final fieldErrors)):
        emit(
          state.copyWith(
            status: WorkerEditorStatus.editing,
            fieldErrors: fieldErrors,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(status: WorkerEditorStatus.editing, failure: failure),
        );
    }
  }

  Future<void> delete() async {
    final id = state.draft.id;
    if (id == null || state.isBusy) return;
    emit(state.copyWith(status: WorkerEditorStatus.saving));
    switch (await _workers.deleteWorker(id)) {
      case Ok():
        emit(state.copyWith(status: WorkerEditorStatus.deleted));
      case Err(:final failure):
        emit(
          state.copyWith(status: WorkerEditorStatus.editing, failure: failure),
        );
    }
  }
}

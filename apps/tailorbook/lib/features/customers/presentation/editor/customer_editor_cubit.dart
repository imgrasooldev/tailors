import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';

import '../../../../core/domain/entities/customer.dart';
import '../../../../core/domain/repositories/customer_repository.dart';

enum CustomerEditorStatus { loading, editing, saving, saved, deleted }

class CustomerEditorState extends Equatable {
  const new({
    this.status = CustomerEditorStatus.loading,
    this.draft = const CustomerDraft(name: ''),
    this.familyHead,
    this.duplicates = const [],
    this.fieldErrors = const {},
    this.savedId,
    this.failure,
  });

  final CustomerEditorStatus status;
  final CustomerDraft draft;

  /// Set when adding / editing a family member.
  final Customer? familyHead;

  /// Other customers with the same phone number (a warning, not an error).
  final List<Customer> duplicates;
  final Map<String, String> fieldErrors;
  final String? savedId;
  final Failure? failure;

  bool get isNew => draft.isNew;
  bool get isFamilyMember => draft.familyHeadId != null;
  bool get isBusy =>
      status == CustomerEditorStatus.loading ||
      status == CustomerEditorStatus.saving;

  CustomerEditorState copyWith({
    CustomerEditorStatus? status,
    CustomerDraft? draft,
    Customer? familyHead,
    List<Customer>? duplicates,
    Map<String, String>? fieldErrors,
    String? savedId,
    Failure? failure,
  }) => CustomerEditorState(
    status: status ?? this.status,
    draft: draft ?? this.draft,
    familyHead: familyHead ?? this.familyHead,
    duplicates: duplicates ?? this.duplicates,
    fieldErrors: fieldErrors ?? this.fieldErrors,
    savedId: savedId ?? this.savedId,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    status,
    draft,
    familyHead,
    duplicates,
    fieldErrors,
    savedId,
    failure,
  ];
}

/// Create / edit / delete one customer (or family member).
class CustomerEditorCubit extends Cubit<CustomerEditorState> {
  new(this._repository) : super(const CustomerEditorState());

  final CustomerRepository _repository;

  /// [id] null = new customer; [familyOf] links a new family member.
  Future<void> start({String? id, String? familyOf}) async {
    if (id != null) {
      switch (await _repository.getCustomer(id)) {
        case Ok(value: final customer):
          final head = customer.familyHeadId == null
              ? null
              : (await _repository.getCustomer(customer.familyHeadId!))
                    .valueOrNull;
          emit(
            state.copyWith(
              status: CustomerEditorStatus.editing,
              draft: CustomerDraft.fromCustomer(customer),
              familyHead: head,
            ),
          );
        case Err(:final failure):
          emit(
            state.copyWith(
              status: CustomerEditorStatus.editing,
              failure: failure,
            ),
          );
      }
      return;
    }

    Customer? head;
    if (familyOf != null) {
      head = (await _repository.getCustomer(familyOf)).valueOrNull;
    }
    emit(
      state.copyWith(
        status: CustomerEditorStatus.editing,
        familyHead: head,
        // A family member shares the household's phone and address.
        draft: CustomerDraft(
          name: '',
          familyHeadId: head?.id,
          phone: head?.phone ?? '',
          whatsapp: head?.whatsapp ?? '',
          address: head?.address ?? '',
        ),
      ),
    );
  }

  void update(CustomerDraft Function(CustomerDraft draft) change) {
    final next = change(state.draft);
    final errors = Map.of(state.fieldErrors);
    if (next.name != state.draft.name) errors.remove('name');
    if (next.phone != state.draft.phone) errors.remove('phone');
    if (next.whatsapp != state.draft.whatsapp) errors.remove('whatsapp');
    if (next.email != state.draft.email) errors.remove('email');
    emit(state.copyWith(draft: next, fieldErrors: errors));
  }

  /// Looks for other customers with this number. Family members share a
  /// household number on purpose, so they are not warned about.
  Future<void> checkDuplicates() async {
    final draft = state.draft;
    if (draft.familyHeadId != null || draft.phone.trim().isEmpty) {
      if (state.duplicates.isNotEmpty) {
        emit(state.copyWith(duplicates: const []));
      }
      return;
    }
    final found = await _repository.findByPhone(
      draft.phone,
      exceptId: draft.id,
    );
    if (isClosed) return;
    final others = (found.valueOrNull ?? const <Customer>[])
        .where((c) => c.familyHeadId == null || c.familyHeadId != draft.id)
        .toList();
    emit(state.copyWith(duplicates: others));
  }

  Future<void> save() async {
    if (state.isBusy) return;
    emit(
      state.copyWith(
        status: CustomerEditorStatus.saving,
        fieldErrors: const {},
      ),
    );
    switch (await _repository.saveCustomer(state.draft)) {
      case Ok(value: final customer):
        emit(
          state.copyWith(
            status: CustomerEditorStatus.saved,
            savedId: customer.id,
          ),
        );
      case Err(failure: ValidationFailure(:final fieldErrors)):
        emit(
          state.copyWith(
            status: CustomerEditorStatus.editing,
            fieldErrors: fieldErrors,
          ),
        );
      case Err(:final failure):
        emit(
          state.copyWith(
            status: CustomerEditorStatus.editing,
            failure: failure,
          ),
        );
    }
  }

  Future<void> delete() async {
    final id = state.draft.id;
    if (id == null || state.isBusy) return;
    emit(state.copyWith(status: CustomerEditorStatus.saving));
    final result = await _repository.deleteCustomer(id);
    emit(
      state.copyWith(
        status: result.isOk
            ? CustomerEditorStatus.deleted
            : CustomerEditorStatus.editing,
        failure: result.failureOrNull,
      ),
    );
  }
}

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';

import '../../../../core/domain/entities/business_profile.dart';
import '../../../../core/domain/repositories/business_repository.dart';

enum BusinessProfileStatus { loading, editing, saving, saved }

class BusinessProfileState extends Equatable {
  const new({
    this.status = BusinessProfileStatus.loading,
    this.profile = const BusinessProfile(name: ''),
    this.fieldErrors = const {},
    this.failure,
  });

  final BusinessProfileStatus status;
  final BusinessProfile profile;
  final Map<String, String> fieldErrors;
  final Failure? failure;

  bool get isBusy =>
      status == BusinessProfileStatus.loading ||
      status == BusinessProfileStatus.saving;

  BusinessProfileState copyWith({
    BusinessProfileStatus? status,
    BusinessProfile? profile,
    Map<String, String>? fieldErrors,
    Failure? failure,
  }) => BusinessProfileState(
    status: status ?? this.status,
    profile: profile ?? this.profile,
    fieldErrors: fieldErrors ?? this.fieldErrors,
    failure: failure,
  );

  @override
  List<Object?> get props => [status, profile, fieldErrors, failure];
}

/// Edit the shop profile: contact, region, numbering and invoice defaults.
class BusinessProfileCubit extends Cubit<BusinessProfileState> {
  new(this._repository) : super(const BusinessProfileState());

  final BusinessRepository _repository;

  static const nameRequired = 'name_required';
  static const prefixRequired = 'prefix_required';

  /// Express can at most triple the price.
  static const maxExpressPercent = 200;

  Future<void> load() async {
    final result = await _repository.getProfile();
    emit(
      state.copyWith(
        status: BusinessProfileStatus.editing,
        profile: result.valueOrNull,
      ),
    );
  }

  /// Applies one change to the draft profile.
  void update(BusinessProfile Function(BusinessProfile p) change) {
    final next = change(state.profile);
    final errors = Map.of(state.fieldErrors);
    if (next.name != state.profile.name) errors.remove('name');
    if (next.orderPrefix != state.profile.orderPrefix) errors.remove('prefix');
    emit(state.copyWith(profile: next, fieldErrors: errors));
  }

  void countryChanged(CountryPreset c) => update(
    (p) => p.copyWith(
      countryCode: c.code,
      currencyCode: c.currencyCode,
      currencySymbol: c.currencySymbol,
      currencyDecimals: c.decimals,
    ),
  );

  Future<void> save() async {
    if (state.isBusy) return;
    final p = state.profile;
    final errors = <String, String>{
      if (p.name.trim().isEmpty) 'name': nameRequired,
      if (p.orderPrefix.trim().isEmpty) 'prefix': prefixRequired,
    };
    if (errors.isNotEmpty) {
      emit(state.copyWith(fieldErrors: errors));
      return;
    }
    emit(state.copyWith(status: BusinessProfileStatus.saving));
    final result = await _repository.saveProfile(p);
    emit(
      state.copyWith(
        status: result.isOk
            ? BusinessProfileStatus.saved
            : BusinessProfileStatus.editing,
        failure: result.failureOrNull,
      ),
    );
  }
}

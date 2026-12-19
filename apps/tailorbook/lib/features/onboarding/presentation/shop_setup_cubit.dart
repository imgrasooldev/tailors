import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';

import '../../../core/domain/entities/business_profile.dart';
import '../../../core/domain/repositories/business_repository.dart';

enum ShopSetupStatus { loading, editing, saving, done }

class ShopSetupState extends Equatable {
  const new({
    this.status = ShopSetupStatus.loading,
    this.name = '',
    this.ownerName = '',
    this.phone = '',
    this.whatsapp = '',
    this.address = '',
    this.country = _defaultCountry,
    this.unit = MeasurementUnit.inch,
    this.fieldErrors = const {},
    this.failure,
  });

  static const _defaultCountry = CountryPreset(
    'PK',
    'Pakistan',
    'PKR',
    'Rs',
    decimals: 0,
    dialCode: '92',
  );

  static const nameRequired = 'name_required';
  static const phoneInvalid = 'phone_invalid';

  final ShopSetupStatus status;
  final String name;
  final String ownerName;
  final String phone;
  final String whatsapp;
  final String address;
  final CountryPreset country;
  final MeasurementUnit unit;
  final Map<String, String> fieldErrors;
  final Failure? failure;

  bool get isBusy =>
      status == ShopSetupStatus.loading || status == ShopSetupStatus.saving;

  ShopSetupState copyWith({
    ShopSetupStatus? status,
    String? name,
    String? ownerName,
    String? phone,
    String? whatsapp,
    String? address,
    CountryPreset? country,
    MeasurementUnit? unit,
    Map<String, String>? fieldErrors,
    Failure? failure,
  }) => ShopSetupState(
    status: status ?? this.status,
    name: name ?? this.name,
    ownerName: ownerName ?? this.ownerName,
    phone: phone ?? this.phone,
    whatsapp: whatsapp ?? this.whatsapp,
    address: address ?? this.address,
    country: country ?? this.country,
    unit: unit ?? this.unit,
    fieldErrors: fieldErrors ?? this.fieldErrors,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    status,
    name,
    ownerName,
    phone,
    whatsapp,
    address,
    country,
    unit,
    fieldErrors,
    failure,
  ];
}

/// The last onboarding step: name the shop and pick its region. No
/// account, no server — the profile is saved on the device.
class ShopSetupCubit extends Cubit<ShopSetupState> {
  new(this._business, {required this.onCompleted})
    : super(const ShopSetupState());

  final BusinessRepository _business;

  /// Marks onboarding as done; the router guard then opens the app.
  final Future<void> Function() onCompleted;

  static final _phone = RegExp(r'^\+?[0-9 ()\-]{6,20}$');

  /// Pre-fills from an existing profile (e.g. after restoring a backup).
  Future<void> start() async {
    final existing = await _business.getProfile();
    switch (existing) {
      case Ok(value: final p) when p.name.isNotEmpty:
        emit(
          state.copyWith(
            status: ShopSetupStatus.editing,
            name: p.name,
            ownerName: p.ownerName,
            phone: p.phone,
            whatsapp: p.whatsapp,
            address: p.address,
            country: CountryPreset.byCode(p.countryCode) ?? state.country,
            unit: p.unit,
          ),
        );
      case _:
        emit(state.copyWith(status: ShopSetupStatus.editing));
    }
  }

  void nameChanged(String value) =>
      emit(state.copyWith(name: value, fieldErrors: _without('name')));
  void ownerChanged(String value) => emit(state.copyWith(ownerName: value));
  void phoneChanged(String value) =>
      emit(state.copyWith(phone: value, fieldErrors: _without('phone')));
  void whatsappChanged(String value) =>
      emit(state.copyWith(whatsapp: value, fieldErrors: _without('whatsapp')));
  void addressChanged(String value) => emit(state.copyWith(address: value));

  /// A country also sets the usual unit for its tailors.
  void countryChanged(CountryPreset country) =>
      emit(state.copyWith(country: country, unit: country.unit));

  void unitChanged(MeasurementUnit unit) => emit(state.copyWith(unit: unit));

  Future<void> submit() async {
    if (state.isBusy) return;
    final errors = <String, String>{
      if (state.name.trim().isEmpty) 'name': ShopSetupState.nameRequired,
      if (state.phone.trim().isNotEmpty && !_phone.hasMatch(state.phone.trim()))
        'phone': ShopSetupState.phoneInvalid,
      if (state.whatsapp.trim().isNotEmpty &&
          !_phone.hasMatch(state.whatsapp.trim()))
        'whatsapp': ShopSetupState.phoneInvalid,
    };
    if (errors.isNotEmpty) {
      emit(state.copyWith(fieldErrors: errors));
      return;
    }

    emit(state.copyWith(status: ShopSetupStatus.saving));
    final existing = (await _business.getProfile()).valueOrNull;
    final base = existing ?? BusinessProfile(name: state.name);
    final profile = base.copyWith(
      name: state.name.trim(),
      ownerName: state.ownerName.trim(),
      phone: state.phone.trim(),
      whatsapp: state.whatsapp.trim(),
      address: state.address.trim(),
      countryCode: state.country.code,
      currencyCode: state.country.currencyCode,
      currencySymbol: state.country.currencySymbol,
      currencyDecimals: state.country.decimals,
      unit: state.unit,
    );
    final saved = await _business.saveProfile(profile);
    switch (saved) {
      case Ok():
        emit(state.copyWith(status: ShopSetupStatus.done));
        await onCompleted();
      case Err(failure: ValidationFailure(:final fieldErrors)):
        emit(
          state.copyWith(
            status: ShopSetupStatus.editing,
            fieldErrors: fieldErrors,
          ),
        );
      case Err(:final failure):
        emit(state.copyWith(status: ShopSetupStatus.editing, failure: failure));
    }
  }

  Map<String, String> _without(String key) =>
      Map.of(state.fieldErrors)..remove(key);
}

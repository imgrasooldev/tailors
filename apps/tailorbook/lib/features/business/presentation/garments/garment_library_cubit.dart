import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';

import '../../../../core/domain/entities/garment_settings.dart';
import '../../../../core/domain/repositories/garment_repository.dart';

class GarmentLibraryState extends Equatable {
  const new({this.failure});

  final Failure? failure;

  @override
  List<Object?> get props => [failure];
}

/// Quick actions on the library list. The list itself is the live catalog
/// from `ShopCubit`, so it needs no loading here.
class GarmentLibraryCubit extends Cubit<GarmentLibraryState> {
  new(this._repository) : super(const GarmentLibraryState());

  final GarmentRepository _repository;

  Future<void> setHidden(
    GarmentPreference preference, {
    required bool hidden,
  }) async {
    final result = await _repository.savePreference(
      preference.copyWith(hidden: hidden),
    );
    if (result case Err(:final failure)) {
      emit(GarmentLibraryState(failure: failure));
    }
  }
}

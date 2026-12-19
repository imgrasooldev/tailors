import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rxdart/rxdart.dart';

import '../../domain/entities/business_profile.dart';
import '../../domain/entities/garment_settings.dart';
import '../../domain/repositories/business_repository.dart';
import '../../domain/repositories/garment_repository.dart';

class ShopState extends Equatable {
  const new({
    this.profile = const BusinessProfile(name: ''),
    this.catalog = const GarmentCatalog(),
    this.isLoaded = false,
  });

  final BusinessProfile profile;
  final GarmentCatalog catalog;
  final bool isLoaded;

  @override
  List<Object?> get props => [profile, catalog, isLoaded];
}

/// App-wide: the shop profile (currency, unit, numbering) and the garment
/// catalog. Provided above the router, so every screen formats money and
/// measurements the same way and sees garment changes instantly.
class ShopCubit extends Cubit<ShopState> {
  new(this._business, this._garments) : super(const ShopState()) {
    _subscription =
        Rx.combineLatest2(
          _business.watchProfile(),
          _garments.watchCatalog(),
          (profile, catalog) => ShopState(
            profile: profile ?? const BusinessProfile(name: ''),
            catalog: catalog,
            isLoaded: true,
          ),
        ).listen(emit, onError: (Object _) {});
  }

  final BusinessRepository _business;
  final GarmentRepository _garments;
  late final StreamSubscription<ShopState> _subscription;

  @override
  Future<void> close() async {
    await _subscription.cancel();
    await super.close();
  }
}

import 'package:kit_core/kit_core.dart';

import '../entities/business_profile.dart';

abstract interface class BusinessRepository {
  /// The shop profile; `null` until setup is finished.
  Stream<BusinessProfile?> watchProfile();

  Future<Result<BusinessProfile>> getProfile();

  Future<Result<void>> saveProfile(BusinessProfile profile);
}

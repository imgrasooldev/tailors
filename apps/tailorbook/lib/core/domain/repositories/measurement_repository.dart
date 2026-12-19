import 'package:kit_core/kit_core.dart';

import '../entities/measurement.dart';

abstract interface class MeasurementRepository {
  /// Every version for the customer, newest first.
  Stream<List<MeasurementRecord>> watchForCustomer(String customerId);

  /// Newest version for one garment, or [NotFoundFailure].
  Future<Result<MeasurementRecord>> latest(
    String customerId,
    String garmentKey,
  );

  /// Always stores a new version.
  Future<Result<MeasurementRecord>> save(MeasurementDraft draft);

  Future<Result<void>> delete(String id);
}

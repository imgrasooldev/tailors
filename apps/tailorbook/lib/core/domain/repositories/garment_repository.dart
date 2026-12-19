import 'package:kit_core/kit_core.dart';

import '../catalog/garment_library.dart';
import '../catalog/measurement_fields.dart';
import '../entities/garment_settings.dart';

abstract interface class GarmentRepository {
  Stream<GarmentCatalog> watchCatalog();

  Future<GarmentCatalog> currentCatalog();

  Future<Result<void>> savePreference(GarmentPreference preference);

  /// Creates or updates a garment made by the shop. A new garment gets a
  /// `custom.` key.
  Future<Result<GarmentType>> saveCustomGarment(GarmentType garment);

  Future<Result<void>> deleteCustomGarment(String key);

  /// A new measurement field usable by any garment.
  Future<Result<MeasurementField>> addCustomField(
    String name,
    BodyRegion region,
  );
}

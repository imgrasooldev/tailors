import 'package:equatable/equatable.dart';
import 'package:kit_core/kit_core.dart';

enum FitPreference { slim, regular, loose }

/// One set of measurements for one customer and one garment.
///
/// Measurements are never edited in place: every save is a new version, so
/// the full history stays and old orders keep the sizes they were cut with.
class MeasurementRecord extends Equatable {
  const new({
    required this.id,
    required this.customerId,
    required this.garmentKey,
    required this.values,
    required this.takenAt,
    this.fit = FitPreference.regular,
    this.notes = '',
  });

  final String id;
  final String customerId;
  final String garmentKey;

  /// Field key → value in **inches**.
  final Map<String, double> values;
  final FitPreference fit;
  final String notes;
  final DateTime takenAt;

  /// Fields whose value differs from [older] by at least [threshold] inches.
  Map<String, double> differencesFrom(
    MeasurementRecord older, {
    double threshold = 0.01,
  }) => {
    for (final key in {...values.keys, ...older.values.keys})
      if (((values[key] ?? 0) - (older.values[key] ?? 0)).abs() >= threshold)
        key: (values[key] ?? 0) - (older.values[key] ?? 0),
  };

  @override
  List<Object?> get props => [
    id,
    customerId,
    garmentKey,
    values,
    fit,
    notes,
    takenAt,
  ];
}

class MeasurementDraft extends Equatable {
  const new({
    required this.customerId,
    required this.garmentKey,
    required this.values,
    this.fit = FitPreference.regular,
    this.notes = '',
  });

  static const valuesRequired = 'values_required';
  static const valueOutOfRange = 'value_out_of_range';

  /// No body measurement is above 120 inches (≈ 3 m).
  static const maxInches = 120.0;

  final String customerId;
  final String garmentKey;
  final Map<String, double> values;
  final FitPreference fit;
  final String notes;

  ValidationFailure? validate() {
    final filled = {
      for (final e in values.entries)
        if (e.value > 0) e.key: e.value,
    };
    final errors = <String, String>{
      if (filled.isEmpty) 'values': valuesRequired,
      for (final e in filled.entries)
        if (e.value > maxInches) e.key: valueOutOfRange,
    };
    return errors.isEmpty ? null : ValidationFailure(fieldErrors: errors);
  }

  @override
  List<Object?> get props => [customerId, garmentKey, values, fit, notes];
}

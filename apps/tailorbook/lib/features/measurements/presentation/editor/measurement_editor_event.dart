part of 'measurement_editor_bloc.dart';

sealed class MeasurementEditorEvent {
  const new();
}

/// Screen opened. [garmentKey] preselects a garment; [fromId] pre-fills the
/// values of that older version.
final class MeasurementEditorStarted extends MeasurementEditorEvent {
  const new(this.customerId, {this.garmentKey, this.fromId});

  final String customerId;
  final String? garmentKey;
  final String? fromId;
}

final class MeasurementEditorGarmentSelected extends MeasurementEditorEvent {
  const new(this.garment);

  final GarmentType garment;
}

/// [inches] null or 0 clears the field.
final class MeasurementEditorValueChanged extends MeasurementEditorEvent {
  const new(this.fieldKey, this.inches);

  final String fieldKey;
  final double? inches;
}

final class MeasurementEditorFitChanged extends MeasurementEditorEvent {
  const new(this.fit);

  final FitPreference fit;
}

final class MeasurementEditorNotesChanged extends MeasurementEditorEvent {
  const new(this.notes);

  final String notes;
}

/// Fills every empty field from the previous version.
final class MeasurementEditorPreviousCopied extends MeasurementEditorEvent {
  const new();
}

final class MeasurementEditorCleared extends MeasurementEditorEvent {
  const new();
}

final class MeasurementEditorSaved extends MeasurementEditorEvent {
  const new();
}

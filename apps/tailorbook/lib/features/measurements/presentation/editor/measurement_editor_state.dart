part of 'measurement_editor_bloc.dart';

enum MeasurementEditorStatus {
  loading,

  /// No garment chosen yet — the page offers the garment picker.
  choosingGarment,
  editing,
  saving,
  saved,
  failure,
}

class MeasurementEditorState extends Equatable {
  const new({
    this.status = MeasurementEditorStatus.loading,
    this.customer,
    this.garment,
    this.fields = const [],
    this.values = const {},
    this.previous,
    this.measuredGarments = const {},
    this.fit = FitPreference.regular,
    this.notes = '',
    this.revision = 0,
    this.fieldErrors = const {},
    this.savedRecord,
    this.failure,
  });

  final MeasurementEditorStatus status;
  final Customer? customer;
  final GarmentType? garment;
  final List<MeasurementField> fields;

  /// Field key → inches. Only filled fields.
  final Map<String, double> values;

  /// Newest saved version for this garment, if any.
  final MeasurementRecord? previous;

  /// Garments this customer already has measurements for.
  final Set<String> measuredGarments;
  final FitPreference fit;
  final String notes;

  /// Bumps when values are replaced in bulk (garment change, copy, clear),
  /// so the page re-creates its text fields from [values].
  final int revision;
  final Map<String, String> fieldErrors;
  final MeasurementRecord? savedRecord;
  final Failure? failure;

  int get filledCount => fields.where((f) => values.containsKey(f.key)).length;
  double get progress => fields.isEmpty ? 0 : filledCount / fields.length;
  bool get hasPrevious => previous != null;
  bool get isSaving => status == MeasurementEditorStatus.saving;

  /// Field keys whose value differs from the previous version.
  Set<String> get changedKeys {
    final prev = previous;
    if (prev == null) return const {};
    return {
      for (final e in values.entries)
        if (prev.values[e.key] case final old?)
          if ((old - e.value).abs() >= 0.01) e.key,
    };
  }

  MeasurementEditorState copyWith({
    MeasurementEditorStatus? status,
    Customer? customer,
    Map<String, double>? values,
    Set<String>? measuredGarments,
    FitPreference? fit,
    String? notes,
    int? revision,
    Map<String, String>? fieldErrors,
    MeasurementRecord? savedRecord,
    Failure? failure,
  }) => MeasurementEditorState(
    status: status ?? this.status,
    customer: customer ?? this.customer,
    garment: garment,
    fields: fields,
    values: values ?? this.values,
    previous: previous,
    measuredGarments: measuredGarments ?? this.measuredGarments,
    fit: fit ?? this.fit,
    notes: notes ?? this.notes,
    revision: revision ?? this.revision,
    fieldErrors: fieldErrors ?? this.fieldErrors,
    savedRecord: savedRecord ?? this.savedRecord,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    status,
    customer,
    garment,
    fields,
    values,
    previous,
    measuredGarments,
    fit,
    notes,
    revision,
    fieldErrors,
    savedRecord,
    failure,
  ];
}

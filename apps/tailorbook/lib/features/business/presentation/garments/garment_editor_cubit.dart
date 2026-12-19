import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';

import '../../../../core/domain/catalog/garment_library.dart';
import '../../../../core/domain/catalog/localized_text.dart';
import '../../../../core/domain/catalog/measurement_fields.dart';
import '../../../../core/domain/entities/garment_settings.dart';
import '../../../../core/domain/repositories/garment_repository.dart';

enum GarmentEditorStatus { loading, editing, saving, saved, deleted, notFound }

class GarmentEditorState extends Equatable {
  const new({
    this.status = GarmentEditorStatus.loading,
    this.key,
    this.isCustom = true,
    this.builtInName,
    this.name = '',
    this.category = GarmentCategory.custom,
    this.audience = Audience.unisex,
    this.baseFieldKeys = const [],
    this.fieldKeys = const [],
    this.styleKeys = const [],
    this.price = 0,
    this.hidden = false,
    this.fieldErrors = const {},
    this.failure,
  });

  static const nameRequired = 'name_required';
  static const fieldsRequired = 'fields_required';

  final GarmentEditorStatus status;

  /// Null for a garment being created.
  final String? key;
  final bool isCustom;

  /// Name of a built-in garment (read-only, translated).
  final LocalizedText? builtInName;
  final String name;
  final GarmentCategory category;
  final Audience audience;

  /// Built-in fields of a library garment (cannot be removed).
  final List<String> baseFieldKeys;

  /// Custom garment: all its fields. Built-in garment: the extra fields.
  final List<String> fieldKeys;
  final List<String> styleKeys;

  /// Minor units per piece; 0 = not set.
  final int price;
  final bool hidden;
  final Map<String, String> fieldErrors;
  final Failure? failure;

  bool get isNew => key == null;
  bool get isBusy =>
      status == GarmentEditorStatus.loading ||
      status == GarmentEditorStatus.saving;

  /// Every field this garment measures, in order.
  List<String> get allFieldKeys => [
    ...baseFieldKeys,
    ...fieldKeys.where((k) => !baseFieldKeys.contains(k)),
  ];

  GarmentEditorState copyWith({
    GarmentEditorStatus? status,
    String? key,
    String? name,
    GarmentCategory? category,
    Audience? audience,
    List<String>? fieldKeys,
    List<String>? styleKeys,
    int? price,
    bool? hidden,
    Map<String, String>? fieldErrors,
    Failure? failure,
  }) => GarmentEditorState(
    status: status ?? this.status,
    key: key ?? this.key,
    isCustom: isCustom,
    builtInName: builtInName,
    name: name ?? this.name,
    category: category ?? this.category,
    audience: audience ?? this.audience,
    baseFieldKeys: baseFieldKeys,
    fieldKeys: fieldKeys ?? this.fieldKeys,
    styleKeys: styleKeys ?? this.styleKeys,
    price: price ?? this.price,
    hidden: hidden ?? this.hidden,
    fieldErrors: fieldErrors ?? this.fieldErrors,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    status,
    key,
    isCustom,
    builtInName,
    name,
    category,
    audience,
    baseFieldKeys,
    fieldKeys,
    styleKeys,
    price,
    hidden,
    fieldErrors,
    failure,
  ];
}

/// Price, visibility and measurement fields of one garment; full editing
/// for garments the shop created.
class GarmentEditorCubit extends Cubit<GarmentEditorState> {
  new(this._repository) : super(const GarmentEditorState());

  final GarmentRepository _repository;

  /// [key] null = create a new custom garment.
  Future<void> start(String? key) async {
    if (key == null) {
      emit(const GarmentEditorState(status: GarmentEditorStatus.editing));
      return;
    }
    final catalog = await _repository.currentCatalog();
    final builtIn = GarmentLibrary.byKey[key];
    final custom = catalog.custom.where((g) => g.key == key).firstOrNull;
    final pref = catalog.preferenceOf(key);
    if (builtIn != null) {
      emit(
        GarmentEditorState(
          status: GarmentEditorStatus.editing,
          key: key,
          isCustom: false,
          builtInName: builtIn.name,
          name: builtIn.name.en,
          category: builtIn.category,
          audience: builtIn.audience,
          baseFieldKeys: builtIn.fieldKeys,
          fieldKeys: pref.extraFieldKeys,
          styleKeys: builtIn.styleKeys,
          price: pref.price,
          hidden: pref.hidden,
        ),
      );
    } else if (custom != null) {
      emit(
        GarmentEditorState(
          status: GarmentEditorStatus.editing,
          key: key,
          name: custom.name.en,
          category: custom.category,
          audience: custom.audience,
          fieldKeys: custom.fieldKeys,
          styleKeys: custom.styleKeys,
          price: pref.price,
          hidden: pref.hidden,
        ),
      );
    } else {
      emit(const GarmentEditorState(status: GarmentEditorStatus.notFound));
    }
  }

  void nameChanged(String value) => emit(
    state.copyWith(
      name: value,
      fieldErrors: Map.of(state.fieldErrors)..remove('name'),
    ),
  );
  void categoryChanged(GarmentCategory value) =>
      emit(state.copyWith(category: value));
  void audienceChanged(Audience value) => emit(state.copyWith(audience: value));
  void priceChanged(int value) => emit(state.copyWith(price: value));
  void hiddenChanged({required bool hidden}) =>
      emit(state.copyWith(hidden: hidden));

  void toggleField(String key) {
    if (state.baseFieldKeys.contains(key)) return;
    final fields = [...state.fieldKeys];
    fields.contains(key) ? fields.remove(key) : fields.add(key);
    emit(
      state.copyWith(
        fieldKeys: fields,
        fieldErrors: Map.of(state.fieldErrors)..remove('fields'),
      ),
    );
  }

  void toggleStyle(String key) {
    if (!state.isCustom) return;
    final styles = [...state.styleKeys];
    styles.contains(key) ? styles.remove(key) : styles.add(key);
    emit(state.copyWith(styleKeys: styles));
  }

  /// Creates a new measurement field and adds it to this garment.
  Future<void> createField(String name, BodyRegion region) async {
    final result = await _repository.addCustomField(name, region);
    switch (result) {
      case Ok(value: final field):
        emit(state.copyWith(fieldKeys: [...state.fieldKeys, field.key]));
      case Err(:final failure):
        emit(state.copyWith(failure: failure));
    }
  }

  Future<void> save() async {
    if (state.isBusy) return;
    if (state.isCustom) {
      final errors = <String, String>{
        if (state.name.trim().isEmpty) 'name': GarmentEditorState.nameRequired,
        if (state.fieldKeys.isEmpty)
          'fields': GarmentEditorState.fieldsRequired,
      };
      if (errors.isNotEmpty) {
        emit(state.copyWith(fieldErrors: errors));
        return;
      }
    }
    emit(state.copyWith(status: GarmentEditorStatus.saving));

    var key = state.key;
    if (state.isCustom) {
      final saved = await _repository.saveCustomGarment(
        GarmentType(
          key: key ?? '',
          name: LocalizedText.plain(state.name.trim()),
          category: state.category,
          audience: state.audience,
          fieldKeys: state.fieldKeys,
          styleKeys: state.styleKeys,
          isCustom: true,
        ),
      );
      if (saved case Err(:final failure)) {
        emit(
          state.copyWith(status: GarmentEditorStatus.editing, failure: failure),
        );
        return;
      }
      key = saved.valueOrNull!.key;
    }

    final pref = await _repository.savePreference(
      GarmentPreference(
        garmentKey: key!,
        price: state.price,
        hidden: state.hidden,
        extraFieldKeys: state.isCustom ? const [] : state.fieldKeys,
      ),
    );
    emit(
      state.copyWith(
        key: key,
        status: pref.isOk
            ? GarmentEditorStatus.saved
            : GarmentEditorStatus.editing,
        failure: pref.failureOrNull,
      ),
    );
  }

  Future<void> delete() async {
    final key = state.key;
    if (key == null || !state.isCustom || state.isBusy) return;
    emit(state.copyWith(status: GarmentEditorStatus.saving));
    final result = await _repository.deleteCustomGarment(key);
    emit(
      state.copyWith(
        status: result.isOk
            ? GarmentEditorStatus.deleted
            : GarmentEditorStatus.editing,
        failure: result.failureOrNull,
      ),
    );
  }
}

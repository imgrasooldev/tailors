import 'package:equatable/equatable.dart';

import '../catalog/garment_library.dart';
import '../catalog/measurement_fields.dart';

/// How this shop uses one garment: its price, whether it shows up when
/// ordering, and extra measurement fields added to it.
class GarmentPreference extends Equatable {
  const new({
    required this.garmentKey,
    this.price = 0,
    this.hidden = false,
    this.extraFieldKeys = const [],
  });

  final String garmentKey;

  /// Default stitching charge per piece, minor units. 0 = not set.
  final int price;
  final bool hidden;
  final List<String> extraFieldKeys;

  GarmentPreference copyWith({
    int? price,
    bool? hidden,
    List<String>? extraFieldKeys,
  }) => GarmentPreference(
    garmentKey: garmentKey,
    price: price ?? this.price,
    hidden: hidden ?? this.hidden,
    extraFieldKeys: extraFieldKeys ?? this.extraFieldKeys,
  );

  @override
  List<Object?> get props => [garmentKey, price, hidden, extraFieldKeys];
}

/// Everything the app knows about garments, built-in and custom, merged
/// with the shop's preferences. Screens read garments only through this.
class GarmentCatalog extends Equatable {
  const new({
    this.custom = const [],
    this.customFields = const [],
    this.preferences = const {},
  });

  final List<GarmentType> custom;
  final List<MeasurementField> customFields;
  final Map<String, GarmentPreference> preferences;

  /// Built-in first, then the shop's own; extra fields appended.
  List<GarmentType> get all => [
    for (final g in [...GarmentLibrary.builtIn, ...custom]) _withExtras(g),
  ];

  /// Garments offered when ordering.
  List<GarmentType> get visible =>
      all.where((g) => !(preferences[g.key]?.hidden ?? false)).toList();

  GarmentType? garment(String key) {
    final found =
        GarmentLibrary.byKey[key] ??
        custom.where((g) => g.key == key).firstOrNull;
    return found == null ? null : _withExtras(found);
  }

  MeasurementField? field(String key) =>
      MeasurementFields.byKey[key] ??
      customFields.where((f) => f.key == key).firstOrNull;

  /// The garment's fields, skipping any that no longer exist.
  List<MeasurementField> fieldsOf(GarmentType garment) => [
    for (final key in garment.fieldKeys) ?field(key),
  ];

  int priceOf(String garmentKey) => preferences[garmentKey]?.price ?? 0;

  GarmentPreference preferenceOf(String key) =>
      preferences[key] ?? GarmentPreference(garmentKey: key);

  GarmentType _withExtras(GarmentType g) {
    final extras = preferences[g.key]?.extraFieldKeys ?? const [];
    if (extras.isEmpty) return g;
    return g.copyWith(
      fieldKeys: [
        ...g.fieldKeys,
        ...extras.where((k) => !g.fieldKeys.contains(k)),
      ],
    );
  }

  @override
  List<Object?> get props => [custom, customFields, preferences];
}

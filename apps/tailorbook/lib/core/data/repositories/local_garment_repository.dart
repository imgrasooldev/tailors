import 'package:drift/drift.dart';
import 'package:kit_core/kit_core.dart';
import 'package:rxdart/rxdart.dart';

import '../../../app/database/app_database.dart';
import '../../domain/catalog/garment_library.dart';
import '../../domain/catalog/localized_text.dart';
import '../../domain/catalog/measurement_fields.dart';
import '../../domain/entities/garment_settings.dart';
import '../../domain/repositories/garment_repository.dart';
import '../local/codecs.dart';

class LocalGarmentRepository implements GarmentRepository {
  new({required this._db, required this._ids, required this._clock});

  final AppDatabase _db;
  final IdGenerator _ids;
  final Clock _clock;

  @override
  Stream<GarmentCatalog> watchCatalog() => Rx.combineLatest3(
    (_db.select(_db.customGarments)
          ..where((t) => t.deletedAt.isNull())
          ..orderBy([(t) => OrderingTerm.asc(t.name)]))
        .watch(),
    (_db.select(_db.customFields)..where((t) => t.deletedAt.isNull())).watch(),
    (_db.select(_db.garmentPreferences)..where((t) => t.deletedAt.isNull()))
        .watch(),
    _toCatalog,
  );

  @override
  Future<GarmentCatalog> currentCatalog() async => _toCatalog(
    await (_db.select(
      _db.customGarments,
    )..where((t) => t.deletedAt.isNull())).get(),
    await (_db.select(
      _db.customFields,
    )..where((t) => t.deletedAt.isNull())).get(),
    await (_db.select(
      _db.garmentPreferences,
    )..where((t) => t.deletedAt.isNull())).get(),
  );

  @override
  Future<Result<void>> savePreference(GarmentPreference p) => storage(() async {
    final now = _clock.nowUtc();
    await _db
        .into(_db.garmentPreferences)
        .insertOnConflictUpdate(
          GarmentPreferencesCompanion.insert(
            id: p.garmentKey,
            createdAt: now,
            updatedAt: now,
            price: Value(p.price),
            hidden: Value(p.hidden),
            extraFieldKeysJson: Value(Codecs.encodeList(p.extraFieldKeys)),
          ),
        );
  });

  @override
  Future<Result<GarmentType>> saveCustomGarment(GarmentType g) async {
    if (g.name.en.trim().isEmpty) {
      return const Result.err(
        ValidationFailure(fieldErrors: {'name': 'name_required'}),
      );
    }
    return await storage(() async {
      final now = _clock.nowUtc();
      final key = g.key.startsWith(customKeyPrefix)
          ? g.key
          : '$customKeyPrefix${_ids.newId()}';
      await _db
          .into(_db.customGarments)
          .insertOnConflictUpdate(
            CustomGarmentsCompanion.insert(
              id: key,
              createdAt: now,
              updatedAt: now,
              name: g.name.en.trim(),
              category: Value(g.category.name),
              audience: Value(g.audience.name),
              fieldKeysJson: Value(Codecs.encodeList(g.fieldKeys)),
              styleKeysJson: Value(Codecs.encodeList(g.styleKeys)),
            ),
          );
      return GarmentType(
        key: key,
        name: LocalizedText.plain(g.name.en.trim()),
        category: g.category,
        audience: g.audience,
        fieldKeys: g.fieldKeys,
        styleKeys: g.styleKeys,
        isCustom: true,
      );
    });
  }

  @override
  Future<Result<void>> deleteCustomGarment(String key) => storage(() async {
    final now = _clock.nowUtc();
    await (_db.update(_db.customGarments)..where((t) => t.id.equals(key)))
        .write(
          CustomGarmentsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
        );
  });

  @override
  Future<Result<MeasurementField>> addCustomField(
    String name,
    BodyRegion region,
  ) async {
    if (name.trim().isEmpty) {
      return const Result.err(
        ValidationFailure(fieldErrors: {'name': 'name_required'}),
      );
    }
    return await storage(() async {
      final now = _clock.nowUtc();
      final key = '${MeasurementField.customPrefix}${_ids.newId()}';
      await _db
          .into(_db.customFields)
          .insert(
            CustomFieldsCompanion.insert(
              id: key,
              createdAt: now,
              updatedAt: now,
              name: name.trim(),
              region: Value(region.name),
            ),
          );
      return MeasurementField(key, LocalizedText.plain(name.trim()), region);
    });
  }

  static const customKeyPrefix = 'custom.';

  static GarmentCatalog _toCatalog(
    List<CustomGarmentRow> garments,
    List<CustomFieldRow> fields,
    List<GarmentPreferenceRow> prefs,
  ) => GarmentCatalog(
    custom: [
      for (final g in garments)
        GarmentType(
          key: g.id,
          name: LocalizedText.plain(g.name),
          category: Codecs.enumByName(
            GarmentCategory.values,
            g.category,
            GarmentCategory.custom,
          ),
          audience: Codecs.enumByName(
            Audience.values,
            g.audience,
            Audience.unisex,
          ),
          fieldKeys: Codecs.decodeList(g.fieldKeysJson),
          styleKeys: Codecs.decodeList(g.styleKeysJson),
          isCustom: true,
        ),
    ],
    customFields: [
      for (final f in fields)
        MeasurementField(
          f.id,
          LocalizedText.plain(f.name),
          Codecs.enumByName(BodyRegion.values, f.region, BodyRegion.other),
        ),
    ],
    preferences: {
      for (final p in prefs)
        p.id: GarmentPreference(
          garmentKey: p.id,
          price: p.price,
          hidden: p.hidden,
          extraFieldKeys: Codecs.decodeList(p.extraFieldKeysJson),
        ),
    },
  );
}

import 'package:drift/drift.dart';
import 'package:kit_core/kit_core.dart';

import '../../../app/database/app_database.dart';
import '../../domain/entities/measurement.dart';
import '../../domain/repositories/measurement_repository.dart';
import '../local/codecs.dart';

class LocalMeasurementRepository implements MeasurementRepository {
  new({required this._db, required this._ids, required this._clock});

  final AppDatabase _db;
  final IdGenerator _ids;
  final Clock _clock;

  $MeasurementsTable get _t => _db.measurements;

  @override
  Stream<List<MeasurementRecord>> watchForCustomer(String customerId) =>
      (_db.select(_t)
            ..where(
              (t) => t.customerId.equals(customerId) & t.deletedAt.isNull(),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.takenAt)]))
          .watch()
          .map((rows) => rows.map(toEntity).toList());

  @override
  Future<Result<MeasurementRecord>> latest(
    String customerId,
    String garmentKey,
  ) async {
    final found = await storage(
      () =>
          (_db.select(_t)
                ..where(
                  (t) =>
                      t.customerId.equals(customerId) &
                      t.garmentKey.equals(garmentKey) &
                      t.deletedAt.isNull(),
                )
                ..orderBy([(t) => OrderingTerm.desc(t.takenAt)])
                ..limit(1))
              .getSingleOrNull(),
    );
    return switch (found) {
      Ok(value: final row?) => Result.ok(toEntity(row)),
      Ok() => const Result.err(NotFoundFailure()),
      Err(:final failure) => Result.err(failure),
    };
  }

  @override
  Future<Result<MeasurementRecord>> save(MeasurementDraft d) async {
    if (d.validate() case final failure?) return Result.err(failure);
    return await storage(() async {
      final now = _clock.nowUtc();
      final values = {
        for (final e in d.values.entries)
          if (e.value > 0) e.key: e.value,
      };
      final record = MeasurementRecord(
        id: _ids.newId(),
        customerId: d.customerId,
        garmentKey: d.garmentKey,
        values: values,
        fit: d.fit,
        notes: d.notes.trim(),
        takenAt: now,
      );
      await _db
          .into(_t)
          .insert(
            MeasurementsCompanion.insert(
              id: record.id,
              createdAt: now,
              updatedAt: now,
              customerId: record.customerId,
              garmentKey: record.garmentKey,
              valuesJson: Codecs.encodeDoubles(values),
              fit: Value(record.fit.name),
              notes: Value(record.notes),
              takenAt: now,
            ),
          );
      return record;
    });
  }

  @override
  Future<Result<void>> delete(String id) => storage(() async {
    final now = _clock.nowUtc();
    await (_db.update(_t)..where((t) => t.id.equals(id))).write(
      MeasurementsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  });

  static MeasurementRecord toEntity(MeasurementRow r) => MeasurementRecord(
    id: r.id,
    customerId: r.customerId,
    garmentKey: r.garmentKey,
    values: Codecs.decodeDoubles(r.valuesJson),
    fit: Codecs.enumByName(FitPreference.values, r.fit, FitPreference.regular),
    notes: r.notes,
    takenAt: r.takenAt,
  );
}

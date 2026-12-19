import 'package:drift/drift.dart';
import 'package:kit_core/kit_core.dart';

import '../../../app/database/app_database.dart';
import '../../domain/entities/business_profile.dart';
import '../../domain/repositories/business_repository.dart';
import '../local/codecs.dart';

/// The shop profile, stored as the single row `main`.
class LocalBusinessRepository implements BusinessRepository {
  new(this._db, this._clock);

  static const rowId = 'main';

  final AppDatabase _db;
  final Clock _clock;

  @override
  Stream<BusinessProfile?> watchProfile() =>
      (_db.select(_db.businessProfiles)..where((t) => t.id.equals(rowId)))
          .watchSingleOrNull()
          .map((row) => row == null ? null : toEntity(row));

  @override
  Future<Result<BusinessProfile>> getProfile() async {
    final found = await storage(
      () => (_db.select(
        _db.businessProfiles,
      )..where((t) => t.id.equals(rowId))).getSingleOrNull(),
    );
    return switch (found) {
      Ok(value: final row?) => Result.ok(toEntity(row)),
      Ok() => const Result.err(NotFoundFailure()),
      Err(:final failure) => Result.err(failure),
    };
  }

  @override
  Future<Result<void>> saveProfile(BusinessProfile p) async {
    if (p.name.trim().isEmpty) {
      return const Result.err(
        ValidationFailure(fieldErrors: {'name': 'name_required'}),
      );
    }
    return await storage(() async {
      final now = _clock.nowUtc();
      await _db
          .into(_db.businessProfiles)
          .insert(
            BusinessProfilesCompanion.insert(
              id: rowId,
              createdAt: now,
              updatedAt: now,
              name: p.name.trim(),
              ownerName: Value(p.ownerName.trim()),
              phone: Value(p.phone.trim()),
              whatsapp: Value(p.whatsapp.trim()),
              address: Value(p.address.trim()),
              countryCode: Value(p.countryCode),
              currencyCode: Value(p.currencyCode),
              currencySymbol: Value(p.currencySymbol),
              currencyDecimals: Value(p.currencyDecimals),
              unit: Value(p.unit.name),
              taxPercent: Value(p.taxPercent),
              orderPrefix: Value(p.orderPrefix),
              nextOrderNumber: Value(p.nextOrderNumber),
              nextCustomerNumber: Value(p.nextCustomerNumber),
              defaultDeliveryDays: Value(p.defaultDeliveryDays),
              invoiceTerms: Value(p.invoiceTerms),
              reminderHour: Value(p.reminderHour),
              expressPercent: Value(p.expressPercent),
            ),
            onConflict: DoUpdate(
              (old) => BusinessProfilesCompanion(
                updatedAt: Value(now),
                name: Value(p.name.trim()),
                ownerName: Value(p.ownerName.trim()),
                phone: Value(p.phone.trim()),
                whatsapp: Value(p.whatsapp.trim()),
                address: Value(p.address.trim()),
                countryCode: Value(p.countryCode),
                currencyCode: Value(p.currencyCode),
                currencySymbol: Value(p.currencySymbol),
                currencyDecimals: Value(p.currencyDecimals),
                unit: Value(p.unit.name),
                taxPercent: Value(p.taxPercent),
                orderPrefix: Value(p.orderPrefix),
                // Counters only move forward, never back to a used number.
                defaultDeliveryDays: Value(p.defaultDeliveryDays),
                invoiceTerms: Value(p.invoiceTerms),
                reminderHour: Value(p.reminderHour),
                expressPercent: Value(p.expressPercent),
              ),
            ),
          );
    });
  }

  static BusinessProfile toEntity(BusinessProfileRow r) => BusinessProfile(
    name: r.name,
    ownerName: r.ownerName,
    phone: r.phone,
    whatsapp: r.whatsapp,
    address: r.address,
    countryCode: r.countryCode,
    currencyCode: r.currencyCode,
    currencySymbol: r.currencySymbol,
    currencyDecimals: r.currencyDecimals,
    unit: Codecs.enumByName(
      MeasurementUnit.values,
      r.unit,
      MeasurementUnit.inch,
    ),
    taxPercent: r.taxPercent,
    orderPrefix: r.orderPrefix,
    nextOrderNumber: r.nextOrderNumber,
    nextCustomerNumber: r.nextCustomerNumber,
    defaultDeliveryDays: r.defaultDeliveryDays,
    invoiceTerms: r.invoiceTerms,
    reminderHour: r.reminderHour,
    expressPercent: r.expressPercent,
  );
}

/// Hands out the next customer / order number inside the caller's
/// transaction, creating the profile row if setup was skipped.
class Counters {
  const new(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  Future<int> nextCustomerNumber() async {
    final row = await _ensureRow();
    await (_db.update(
      _db.businessProfiles,
    )..where((t) => t.id.equals(LocalBusinessRepository.rowId))).write(
      BusinessProfilesCompanion(
        nextCustomerNumber: Value(row.nextCustomerNumber + 1),
      ),
    );
    return row.nextCustomerNumber;
  }

  /// e.g. `ORD-1042`.
  Future<String> nextOrderNumber() async {
    final row = await _ensureRow();
    await (_db.update(
      _db.businessProfiles,
    )..where((t) => t.id.equals(LocalBusinessRepository.rowId))).write(
      BusinessProfilesCompanion(
        nextOrderNumber: Value(row.nextOrderNumber + 1),
      ),
    );
    return '${row.orderPrefix}${row.nextOrderNumber}';
  }

  Future<BusinessProfileRow> _ensureRow() async {
    final query = _db.select(_db.businessProfiles)
      ..where((t) => t.id.equals(LocalBusinessRepository.rowId));
    final existing = await query.getSingleOrNull();
    if (existing != null) return existing;
    final now = _clock.nowUtc();
    await _db
        .into(_db.businessProfiles)
        .insert(
          BusinessProfilesCompanion.insert(
            id: LocalBusinessRepository.rowId,
            createdAt: now,
            updatedAt: now,
            name: '',
          ),
        );
    return await query.getSingle();
  }
}

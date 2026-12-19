import 'package:drift/drift.dart';
import 'package:kit_core/kit_core.dart';

import '../../../app/database/app_database.dart';
import '../../domain/entities/customer.dart';
import '../../domain/repositories/customer_repository.dart';
import '../local/codecs.dart';
import 'local_business_repository.dart';

class LocalCustomerRepository implements CustomerRepository {
  new({required this._db, required this._ids, required this._clock});

  final AppDatabase _db;
  final IdGenerator _ids;
  final Clock _clock;

  $CustomersTable get _t => _db.customers;

  @override
  Stream<List<Customer>> watchCustomers({String query = ''}) {
    final q = query.trim();
    final select = _db.select(_t)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]);
    if (q.isNotEmpty) {
      final digits = q.replaceAll(RegExp(r'\D'), '');
      final number = int.tryParse(
        q.toUpperCase().replaceFirst('C-', '').trim(),
      );
      select.where(
        (t) =>
            t.name.like('%$q%') |
            (digits.length >= 3
                ? t.phone.like('%$digits%') | t.whatsapp.like('%$digits%')
                : const Constant(false)) |
            (number != null ? t.number.equals(number) : const Constant(false)),
      );
    }
    return select.watch().map((rows) => rows.map(toEntity).toList());
  }

  @override
  Stream<Customer?> watchCustomer(String id) =>
      (_db.select(_t)..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
          .watchSingleOrNull()
          .map((row) => row == null ? null : toEntity(row));

  @override
  Stream<List<Customer>> watchFamily(String headId) =>
      (_db.select(_t)
            ..where((t) => t.familyHeadId.equals(headId) & t.deletedAt.isNull())
            ..orderBy([(t) => OrderingTerm.asc(t.name)]))
          .watch()
          .map((rows) => rows.map(toEntity).toList());

  @override
  Future<Result<Customer>> getCustomer(String id) async {
    final found = await storage(
      () =>
          (_db.select(_t)..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
              .getSingleOrNull(),
    );
    return switch (found) {
      Ok(value: final row?) => Result.ok(toEntity(row)),
      Ok() => const Result.err(NotFoundFailure()),
      Err(:final failure) => Result.err(failure),
    };
  }

  @override
  Future<Result<Customer>> saveCustomer(CustomerDraft d) async {
    if (d.validate() case final failure?) return Result.err(failure);
    return await storage(
      () => _db.transaction(() async {
        final now = _clock.nowUtc();
        final id = d.id ?? _ids.newId();
        final existing = d.isNew
            ? null
            : await (_db.select(
                _t,
              )..where((t) => t.id.equals(id))).getSingleOrNull();
        final number =
            existing?.number ??
            await Counters(_db, _clock).nextCustomerNumber();
        await _db
            .into(_t)
            .insertOnConflictUpdate(
              CustomersCompanion.insert(
                id: id,
                createdAt: existing?.createdAt ?? now,
                updatedAt: now,
                number: number,
                name: d.name.trim(),
                phone: Value(d.phone.trim()),
                whatsapp: Value(d.whatsapp.trim()),
                email: Value(d.email.trim()),
                gender: Value(d.gender.name),
                address: Value(d.address.trim()),
                notes: Value(d.notes.trim()),
                isVip: Value(d.isVip),
                birthday: Value(d.birthday),
                // A family member never heads another family.
                familyHeadId: Value(
                  d.familyHeadId == id ? null : d.familyHeadId,
                ),
                relation: Value(d.relation.trim()),
              ),
            );
        return toEntity(
          await (_db.select(_t)..where((t) => t.id.equals(id))).getSingle(),
        );
      }),
    );
  }

  @override
  Future<Result<void>> deleteCustomer(String id) => storage(() async {
    final now = _clock.nowUtc();
    await (_db.update(_t)..where((t) => t.id.equals(id))).write(
      CustomersCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  });

  @override
  Future<Result<List<Customer>>> findByPhone(
    String phone, {
    String? exceptId,
  }) => storage(() async {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 7) return const <Customer>[];
    // Match on the last 10 digits so +92 300… equals 0300…. Stored numbers
    // keep their formatting, so SQL narrows by the last digit and Dart
    // compares the digits.
    final tail = digits.substring(digits.length > 10 ? digits.length - 10 : 0);
    bool same(String? value) {
      final d = (value ?? '').replaceAll(RegExp(r'\D'), '');
      return d.length >= 7 && (d.endsWith(tail) || tail.endsWith(d));
    }

    final last = digits[digits.length - 1];
    final rows =
        await (_db.select(_t)..where(
              (t) =>
                  t.deletedAt.isNull() &
                  (t.phone.like('%$last') | t.whatsapp.like('%$last')),
            ))
            .get();
    return rows
        .where((r) => r.id != exceptId && (same(r.phone) || same(r.whatsapp)))
        .map(toEntity)
        .toList();
  });

  static Customer toEntity(CustomerRow r) => Customer(
    id: r.id,
    number: r.number,
    name: r.name,
    phone: r.phone,
    whatsapp: r.whatsapp,
    email: r.email,
    gender: Codecs.enumByName(Gender.values, r.gender, Gender.unspecified),
    address: r.address,
    notes: r.notes,
    isVip: r.isVip,
    birthday: r.birthday,
    familyHeadId: r.familyHeadId,
    relation: r.relation,
    createdAt: r.createdAt,
    updatedAt: r.updatedAt,
  );
}

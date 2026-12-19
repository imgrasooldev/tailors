import 'package:equatable/equatable.dart';
import 'package:kit_core/kit_core.dart';

import '../../../../core/domain/entities/customer.dart';
import '../../../../core/domain/entities/measurement.dart';
import '../../../../core/domain/repositories/customer_repository.dart';
import '../../../../core/domain/repositories/measurement_repository.dart';
import 'register_mapping.dart';

/// One register row, read through the column mapping.
class RegisterRow extends Equatable {
  const new({
    required this.name,
    this.phone = '',
    this.whatsapp = '',
    this.address = '',
    this.notes = '',
    this.measurements = const {},
  });

  /// Reads [cells] (a missing cell is blank). [parseMeasure] turns typed
  /// text into inches, `null` when it is not a measurement.
  factory read(
    List<String> cells,
    List<ColumnTarget> targets,
    double? Function(String text) parseMeasure,
  ) {
    final details = <CustomerColumn, String>{};
    final measurements = <String, double>{};
    for (var i = 0; i < targets.length; i++) {
      final text = i < cells.length ? cells[i].trim() : '';
      if (text.isEmpty) continue;
      switch (targets[i]) {
        case CustomerTarget(:final column):
          details[column] = text;
        case MeasurementTarget(:final fieldKey):
          final inches = parseMeasure(text);
          if (inches != null && inches <= MeasurementDraft.maxInches) {
            measurements[fieldKey] = inches;
          }
        case IgnoreColumn():
          break;
      }
    }
    return RegisterRow(
      name: details[CustomerColumn.name] ?? '',
      phone: details[CustomerColumn.phone] ?? '',
      whatsapp: details[CustomerColumn.whatsapp] ?? '',
      address: details[CustomerColumn.address] ?? '',
      notes: details[CustomerColumn.notes] ?? '',
      measurements: measurements,
    );
  }

  final String name;
  final String phone;
  final String whatsapp;
  final String address;
  final String notes;

  /// Field key → inches, for the garment chosen for the import.
  final Map<String, double> measurements;

  bool get hasName => name.isNotEmpty;

  @override
  List<Object?> get props => [
    name,
    phone,
    whatsapp,
    address,
    notes,
    measurements,
  ];
}

class ImportSummary extends Equatable {
  const new({
    this.imported = 0,
    this.duplicates = 0,
    this.empty = 0,
    this.failed = 0,
    this.measurements = 0,
  });

  /// New customers saved.
  final int imported;

  /// Skipped: a customer with that phone number is already in the book.
  final int duplicates;

  /// Skipped: no name.
  final int empty;

  /// Could not be saved (storage error).
  final int failed;

  /// Measurement records saved with the new customers.
  final int measurements;

  int get processed => imported + duplicates + empty + failed;

  ImportSummary copyWith({
    int? imported,
    int? duplicates,
    int? empty,
    int? failed,
    int? measurements,
  }) => ImportSummary(
    imported: imported ?? this.imported,
    duplicates: duplicates ?? this.duplicates,
    empty: empty ?? this.empty,
    failed: failed ?? this.failed,
    measurements: measurements ?? this.measurements,
  );

  @override
  List<Object?> get props => [
    imported,
    duplicates,
    empty,
    failed,
    measurements,
  ];
}

/// Saves register rows as customers (and measurements), skipping rows with
/// no name and phone numbers already in the book.
class RegisterImporter {
  const new({required this._customers, required this._measurements});

  final CustomerRepository _customers;
  final MeasurementRepository _measurements;

  /// A phone from a spreadsheet: Excel may have dropped it into a number
  /// ("3001234567.0") or added stray text. `''` when nothing usable is left.
  static String cleanPhone(String raw) {
    var text = raw.trim();
    if (RegExp(r'^\d+\.0+$').hasMatch(text)) {
      text = text.substring(0, text.indexOf('.'));
    }
    text = text.replaceAll(RegExp(r'[^0-9+ ()\-]'), '').trim();
    final digits = text.replaceAll(RegExp(r'\D'), '');
    return digits.length >= 6 && digits.length <= 15 ? text : '';
  }

  /// [onProgress] gets the running summary after every row.
  Future<ImportSummary> run(
    List<RegisterRow> rows, {
    String? garmentKey,
    void Function(ImportSummary summary)? onProgress,
  }) async {
    var summary = const ImportSummary();
    for (final row in rows) {
      summary = await _one(row, garmentKey, summary);
      onProgress?.call(summary);
    }
    return summary;
  }

  Future<ImportSummary> _one(
    RegisterRow row,
    String? garmentKey,
    ImportSummary summary,
  ) async {
    if (!row.hasName) return summary.copyWith(empty: summary.empty + 1);
    final phone = cleanPhone(row.phone);
    final whatsapp = cleanPhone(row.whatsapp);
    final lookup = phone.isNotEmpty ? phone : whatsapp;
    if (lookup.isNotEmpty) {
      final existing = (await _customers.findByPhone(lookup)).valueOrNull;
      if (existing != null && existing.isNotEmpty) {
        return summary.copyWith(duplicates: summary.duplicates + 1);
      }
    }
    // A number that would not validate is kept in the notes, not lost.
    final unusable = [
      if (phone.isEmpty && row.phone.isNotEmpty) row.phone,
      if (whatsapp.isEmpty && row.whatsapp.isNotEmpty) row.whatsapp,
    ];
    final notes = [
      row.notes,
      ...unusable,
    ].where((n) => n.isNotEmpty).join('\n');
    final saved = await _customers.saveCustomer(
      CustomerDraft(
        name: row.name,
        phone: phone,
        whatsapp: whatsapp == phone ? '' : whatsapp,
        address: row.address,
        notes: notes,
      ),
    );
    final Customer customer;
    switch (saved) {
      case Ok(:final value):
        customer = value;
      case Err():
        return summary.copyWith(failed: summary.failed + 1);
    }
    var measured = summary.measurements;
    if (garmentKey != null && row.measurements.isNotEmpty) {
      final result = await _measurements.save(
        MeasurementDraft(
          customerId: customer.id,
          garmentKey: garmentKey,
          values: row.measurements,
        ),
      );
      if (result.isOk) measured++;
    }
    return summary.copyWith(
      imported: summary.imported + 1,
      measurements: measured,
    );
  }
}

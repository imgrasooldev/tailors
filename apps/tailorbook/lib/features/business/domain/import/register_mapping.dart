import 'package:equatable/equatable.dart';

import '../../../../core/domain/catalog/measurement_fields.dart';

/// Customer details a register column can fill.
enum CustomerColumn { name, phone, whatsapp, address, notes }

/// What one column of the file becomes.
sealed class ColumnTarget extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Left out of the import.
final class IgnoreColumn extends ColumnTarget {
  const new();
}

final class CustomerTarget extends ColumnTarget {
  const new(this.column);

  final CustomerColumn column;

  @override
  List<Object?> get props => [column];
}

/// A measurement of the garment chosen for the import.
final class MeasurementTarget extends ColumnTarget {
  const new(this.fieldKey);

  final String fieldKey;

  @override
  List<Object?> get props => [fieldKey];
}

/// Guesses what each column holds from its header, in English or Urdu.
abstract final class RegisterMapping {
  /// Header words for each detail, most specific first. WhatsApp is
  /// checked before phone so "WhatsApp number" is not read as a phone, and
  /// phone before name so "Customer phone" is not read as a name.
  static const synonyms = <CustomerColumn, List<String>>{
    CustomerColumn.whatsapp: [
      'whatsapp',
      'whats app',
      'wa number',
      'واٹس ایپ',
      'واٹساپ',
    ],
    CustomerColumn.phone: [
      'phone',
      'mobile',
      'cell',
      'contact',
      'tel',
      'number',
      'فون',
      'موبائل',
      'نمبر',
      'رابطہ',
    ],
    CustomerColumn.name: [
      'name',
      'customer',
      'client',
      'full name',
      'نام',
      'گاہک',
      'کسٹمر',
    ],
    CustomerColumn.address: [
      'address',
      'area',
      'city',
      'location',
      'پتہ',
      'ایڈریس',
      'علاقہ',
    ],
    CustomerColumn.notes: [
      'notes',
      'note',
      'remarks',
      'comment',
      'details',
      'نوٹ',
      'تفصیل',
      'ریمارکس',
    ],
  };

  /// Lower case, single spaces, no punctuation (Urdu letters kept).
  static String normalize(String header) => header
      .toLowerCase()
      .replaceAll(RegExp(r'[_\-./:()#*]+'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  /// One target per column. Each customer detail and each measurement is
  /// used once: the first column that fits wins.
  static List<ColumnTarget> autoMap(
    List<String> headers,
    List<MeasurementField> fields,
  ) {
    final targets = List<ColumnTarget>.filled(
      headers.length,
      const IgnoreColumn(),
    );
    final usedColumns = <CustomerColumn>{};
    final usedFields = <String>{};
    final normalized = headers.map(normalize).toList();

    // Exact names first, then "contains", so "Name" beats "Father name".
    for (final exact in const [true, false]) {
      for (var i = 0; i < headers.length; i++) {
        if (targets[i] is! IgnoreColumn || normalized[i].isEmpty) continue;
        if (_customerColumn(normalized[i], usedColumns, exact: exact)
            case final column?) {
          targets[i] = CustomerTarget(column);
          usedColumns.add(column);
          continue;
        }
        if (_field(normalized[i], fields, usedFields, exact: exact)
            case final field?) {
          targets[i] = MeasurementTarget(field.key);
          usedFields.add(field.key);
        }
      }
    }
    return targets;
  }

  /// Keeps customer columns, re-guesses measurement columns for a new
  /// garment's [fields].
  static List<ColumnTarget> remapMeasurements(
    List<String> headers,
    List<ColumnTarget> current,
    List<MeasurementField> fields,
  ) {
    final guessed = autoMap(headers, fields);
    return [
      for (var i = 0; i < headers.length; i++)
        switch (current[i]) {
          CustomerTarget() => current[i],
          _ =>
            guessed[i] is MeasurementTarget ? guessed[i] : const IgnoreColumn(),
        },
    ];
  }

  static CustomerColumn? _customerColumn(
    String header,
    Set<CustomerColumn> used, {
    required bool exact,
  }) {
    for (final MapEntry(key: column, value: words) in synonyms.entries) {
      if (used.contains(column)) continue;
      for (final word in words) {
        if (exact ? header == word : _containsWord(header, word)) {
          return column;
        }
      }
    }
    return null;
  }

  static MeasurementField? _field(
    String header,
    List<MeasurementField> fields,
    Set<String> used, {
    required bool exact,
  }) {
    for (final field in fields) {
      if (used.contains(field.key)) continue;
      final key = normalize(field.key);
      // "Neck / Collar" may be headed "Neck", "Collar" or the whole name.
      final names = [
        for (final name in [
          field.name.en,
          ?field.name.ur,
          ?field.name.ar,
          ?field.name.hi,
        ]) ...[name, ...name.split('/')],
      ].map(normalize);
      if (exact) {
        if (header == key || names.contains(header)) return field;
      } else if (header.length >= 3 &&
          (field.name.matches(header) || header.contains(key))) {
        return field;
      }
    }
    return null;
  }

  /// [word] appears in [header] as a whole word (or the header is Urdu,
  /// where a plain substring is good enough).
  static bool _containsWord(String header, String word) {
    if (!header.contains(word)) return false;
    if (RegExp('[a-z]').hasMatch(word)) {
      return RegExp('(^| )${RegExp.escape(word)}( |\$)').hasMatch(header);
    }
    return true;
  }
}

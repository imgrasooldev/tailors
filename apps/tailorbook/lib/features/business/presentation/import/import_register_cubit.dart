import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/domain/catalog/measurement_fields.dart';
import '../../data/register_files.dart';
import '../../domain/import/csv_parser.dart';
import '../../domain/import/register_importer.dart';
import '../../domain/import/register_mapping.dart';

enum ImportStep { pick, map, importing, done }

/// Why a file could not be used.
enum ImportProblem { none, unreadable, empty }

class ImportRegisterState extends Equatable {
  const new({
    this.step = ImportStep.pick,
    this.fileName = '',
    this.headers = const [],
    this.rows = const [],
    this.targets = const [],
    this.garmentKey,
    this.summary = const ImportSummary(),
    this.total = 0,
    this.problem = ImportProblem.none,
  });

  final ImportStep step;
  final String fileName;
  final List<String> headers;

  /// Data rows, without the header row.
  final List<List<String>> rows;

  /// What each header becomes, same length as [headers].
  final List<ColumnTarget> targets;

  /// Garment the measurement columns belong to; `null` = no measurements.
  final String? garmentKey;
  final ImportSummary summary;

  /// Rows being imported, for the progress bar.
  final int total;
  final ImportProblem problem;

  int? get _nameColumn {
    final i = targets.indexOf(const CustomerTarget(CustomerColumn.name));
    return i < 0 ? null : i;
  }

  bool get hasNameColumn => _nameColumn != null;

  /// Rows that will become customers (duplicates are found while saving).
  int get namedRows {
    final column = _nameColumn;
    if (column == null) return 0;
    return rows
        .where((r) => column < r.length && r[column].trim().isNotEmpty)
        .length;
  }

  bool get canImport => step == ImportStep.map && namedRows > 0;

  ImportRegisterState copyWith({
    ImportStep? step,
    String? fileName,
    List<String>? headers,
    List<List<String>>? rows,
    List<ColumnTarget>? targets,
    String? Function()? garmentKey,
    ImportSummary? summary,
    int? total,
    ImportProblem? problem,
  }) => ImportRegisterState(
    step: step ?? this.step,
    fileName: fileName ?? this.fileName,
    headers: headers ?? this.headers,
    rows: rows ?? this.rows,
    targets: targets ?? this.targets,
    garmentKey: garmentKey != null ? garmentKey() : this.garmentKey,
    summary: summary ?? this.summary,
    total: total ?? this.total,
    problem: problem ?? ImportProblem.none,
  );

  @override
  List<Object?> get props => [
    step,
    fileName,
    headers,
    rows,
    targets,
    garmentKey,
    summary,
    total,
    problem,
  ];
}

/// Pick a register (CSV from Excel / Sheets) → check the columns →
/// import, skipping blank names and numbers already in the book.
class ImportRegisterCubit extends Cubit<ImportRegisterState> {
  new(this._files, this._importer) : super(const ImportRegisterState());

  final RegisterFiles _files;
  final RegisterImporter _importer;

  /// The sample a tailor can fill in and send back to themselves.
  static const templateFileName = 'customer-register-template.csv';
  static const template = [
    [
      'Name',
      'Phone',
      'WhatsApp',
      'Address',
      'Notes',
      'Chest',
      'Waist',
      'Shoulder',
      'Length',
      'Sleeve',
    ],
    [
      'Ali Raza',
      '0300 1234567',
      '',
      'Model Town, Lahore',
      'Likes loose fit',
      '40',
      '34',
      '18',
      '42',
      '24',
    ],
    [
      'احمد خان',
      '0321 7654321',
      '0321 7654321',
      'صدر، کراچی',
      '',
      '38½',
      '32',
      '17.5',
      '41',
      '23',
    ],
  ];

  Future<void> shareTemplate() =>
      _files.share(templateFileName, CsvParser.encode(template));

  Future<void> pick() async {
    final picked = await _files.open();
    if (picked == null) return;
    load(picked.name, picked.text);
  }

  /// Reads [text]; the first non-blank row is the header.
  void load(String fileName, String text) {
    final List<List<String>> table;
    try {
      table = CsvParser.parse(text);
    } on Object {
      emit(state.copyWith(problem: ImportProblem.unreadable));
      return;
    }
    if (table.length < 2) {
      emit(state.copyWith(problem: ImportProblem.empty));
      return;
    }
    final headers = [for (final h in table.first) h.trim()];
    emit(
      ImportRegisterState(
        step: ImportStep.map,
        fileName: fileName,
        headers: headers,
        rows: table.sublist(1),
        targets: RegisterMapping.autoMap(headers, const []),
      ),
    );
  }

  void setTarget(int column, ColumnTarget target) {
    if (column < 0 || column >= state.targets.length) return;
    final targets = [
      for (final (i, t) in state.targets.indexed)
        if (i == column)
          target
        // One column per detail: the newer choice wins.
        else if (t == target && target is! IgnoreColumn)
          const IgnoreColumn()
        else
          t,
    ];
    emit(state.copyWith(targets: targets));
  }

  /// Picks the garment for measurement columns and re-guesses them from
  /// its [fields].
  void selectGarment(String? garmentKey, List<MeasurementField> fields) => emit(
    state.copyWith(
      garmentKey: () => garmentKey,
      targets: RegisterMapping.remapMeasurements(
        state.headers,
        state.targets,
        garmentKey == null ? const [] : fields,
      ),
    ),
  );

  /// [parseMeasure] turns typed text into inches in the shop's unit.
  Future<void> import(double? Function(String text) parseMeasure) async {
    if (!state.canImport) return;
    final rows = [
      for (final cells in state.rows)
        RegisterRow.read(cells, state.targets, parseMeasure),
    ];
    emit(
      state.copyWith(
        step: ImportStep.importing,
        total: rows.length,
        summary: const ImportSummary(),
      ),
    );
    final summary = await _importer.run(
      rows,
      garmentKey: state.garmentKey,
      onProgress: (s) {
        // Every row is cheap; redraw every few to keep the bar smooth.
        if (s.processed % 5 == 0 && !isClosed) {
          emit(state.copyWith(summary: s));
        }
      },
    );
    if (!isClosed) {
      emit(state.copyWith(step: ImportStep.done, summary: summary));
    }
  }

  /// Back to the start, for another file.
  void reset() => emit(const ImportRegisterState());
}

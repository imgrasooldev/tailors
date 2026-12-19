import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_core/kit_core.dart';
import 'package:tailorbook/app/database/app_database.dart';
import 'package:tailorbook/core/data/repositories/local_customer_repository.dart';
import 'package:tailorbook/core/data/repositories/local_measurement_repository.dart';
import 'package:tailorbook/core/domain/catalog/garment_library.dart';
import 'package:tailorbook/core/domain/catalog/measurement_fields.dart';
import 'package:tailorbook/core/domain/entities/business_profile.dart';
import 'package:tailorbook/core/domain/entities/customer.dart';
import 'package:tailorbook/core/presentation/format/measure_format.dart';
import 'package:tailorbook/features/business/data/register_files.dart';
import 'package:tailorbook/features/business/domain/import/csv_parser.dart';
import 'package:tailorbook/features/business/domain/import/register_importer.dart';
import 'package:tailorbook/features/business/domain/import/register_mapping.dart';
import 'package:tailorbook/features/business/presentation/import/import_register_cubit.dart';

void main() {
  late AppDatabase db;
  late LocalCustomerRepository customers;
  late LocalMeasurementRepository measurements;
  late RegisterImporter importer;
  final parse = const MeasureFormat(MeasurementUnit.inch).parse;
  final kameez = GarmentLibrary.byKey['shalwar_kameez']!;
  final fields = [
    for (final key in kameez.fieldKeys) ?MeasurementFields.byKey[key],
  ];

  setUp(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = AppDatabase(NativeDatabase.memory());
    final ids = SequentialIdGenerator();
    final clock = FixedClock(DateTime.utc(2026, 12, 19, 9));
    customers = LocalCustomerRepository(db: db, ids: ids, clock: clock);
    measurements = LocalMeasurementRepository(db: db, ids: ids, clock: clock);
    importer = RegisterImporter(
      customers: customers,
      measurements: measurements,
    );
  });
  tearDown(() => db.close());

  test('phones from spreadsheets are cleaned', () {
    expect(RegisterImporter.cleanPhone('0300-1234567'), '0300-1234567');
    expect(RegisterImporter.cleanPhone('3001234567.0'), '3001234567');
    expect(
      RegisterImporter.cleanPhone('Tel: +92 300 1234567'),
      '+92 300 1234567',
    );
    expect(RegisterImporter.cleanPhone('n/a'), '');
    expect(RegisterImporter.cleanPhone('123'), '');
  });

  test('a row reads through the mapping; measurements parsed', () {
    final row = RegisterRow.read(
      const ['Ali', '0300 1234567', '38½', 'big', '500'],
      const [
        CustomerTarget(CustomerColumn.name),
        CustomerTarget(CustomerColumn.phone),
        MeasurementTarget('chest'),
        MeasurementTarget('waist'),
        MeasurementTarget('shoulder'),
      ],
      parse,
    );
    expect(row.name, 'Ali');
    expect(row.phone, '0300 1234567');
    // "big" is not a number and 500" is no body measurement.
    expect(row.measurements, {'chest': 38.5});
  });

  test('imports, skips blanks and known phones, saves measurements', () async {
    await customers.saveCustomer(
      const CustomerDraft(name: 'Old Friend', phone: '0300 1111111'),
    );
    const csv =
        'Name,Phone,Chest,Waist\n'
        'Ali Raza,0300 2222222,40,34\n'
        ',0300 3333333,38,30\n'
        'Old Friend again,0300-1111111,39,33\n'
        'Sara,,,\n'
        'Ali Twin,03002222222,41,35\n';
    final table = CsvParser.parse(csv);
    final targets = RegisterMapping.autoMap(table.first, fields);
    final rows = [
      for (final cells in table.skip(1))
        RegisterRow.read(cells, targets, parse),
    ];
    final progress = <int>[];
    final summary = await importer.run(
      rows,
      garmentKey: kameez.key,
      onProgress: (s) => progress.add(s.processed),
    );

    expect(summary.imported, 2, reason: 'Ali Raza and Sara');
    expect(summary.duplicates, 2, reason: 'known phone, and repeated in file');
    expect(summary.empty, 1);
    expect(summary.failed, 0);
    expect(summary.measurements, 1, reason: 'Sara has none');
    expect(progress, [1, 2, 3, 4, 5]);

    final all = await customers.watchCustomers().first;
    expect(all.map((c) => c.name), containsAll(['Ali Raza', 'Sara']));
    final ali = all.firstWhere((c) => c.name == 'Ali Raza');
    final record = (await measurements.latest(ali.id, kameez.key)).valueOrNull!;
    expect(record.values, {'chest': 40.0, 'waist': 34.0});
  });

  test('cubit: pick → map → import → summary', () async {
    final files = _FakeFiles(
      '\uFEFFنام,فون,پتہ\r\nاحمد,0321 7654321,صدر\r\n,,\r\nبلال,0333 1234567,\r\n',
    );
    final cubit = ImportRegisterCubit(files, importer);
    await cubit.pick();
    expect(cubit.state.step, ImportStep.map);
    expect(cubit.state.fileName, 'register.csv');
    expect(cubit.state.namedRows, 2);
    expect(cubit.state.canImport, isTrue);

    // Taking the name away blocks the import.
    cubit.setTarget(0, const IgnoreColumn());
    expect(cubit.state.canImport, isFalse);

    // Choosing "phone" for the address column moves it, never doubles it.
    cubit
      ..setTarget(0, const CustomerTarget(CustomerColumn.name))
      ..setTarget(2, const CustomerTarget(CustomerColumn.phone));
    expect(cubit.state.targets[1], const IgnoreColumn());
    cubit
      ..setTarget(1, const CustomerTarget(CustomerColumn.phone))
      ..setTarget(2, const CustomerTarget(CustomerColumn.address));

    await cubit.import(parse);
    expect(cubit.state.step, ImportStep.done);
    expect(cubit.state.summary.imported, 2);
    final ahmad = (await customers.findByPhone('03217654321')).valueOrNull!;
    expect(ahmad.single.address, 'صدر');

    await cubit.shareTemplate();
    expect(files.shared, ImportRegisterCubit.templateFileName);
    final template = CsvParser.parse(files.sharedText!);
    expect(
      RegisterMapping.autoMap(template.first, fields).whereType<IgnoreColumn>(),
      isEmpty,
      reason: 'every template column is recognised',
    );
    await cubit.close();
  });

  test('a file with only a header is refused', () {
    final cubit = ImportRegisterCubit(_FakeFiles(''), importer)
      ..load('x.csv', 'Name,Phone\n');
    expect(cubit.state.step, ImportStep.pick);
    expect(cubit.state.problem, ImportProblem.empty);
  });
}

class _FakeFiles implements RegisterFiles {
  new(this.text);

  final String text;
  String? shared;
  String? sharedText;

  @override
  Future<PickedRegister?> open() async => (name: 'register.csv', text: text);

  @override
  Future<void> share(String fileName, String contents) async {
    shared = fileName;
    sharedText = contents;
  }
}

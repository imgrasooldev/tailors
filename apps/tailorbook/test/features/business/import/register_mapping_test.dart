import 'package:flutter_test/flutter_test.dart';
import 'package:tailorbook/core/domain/catalog/garment_library.dart';
import 'package:tailorbook/core/domain/catalog/measurement_fields.dart';
import 'package:tailorbook/features/business/domain/import/register_mapping.dart';

void main() {
  final kameez = GarmentLibrary.byKey['shalwar_kameez']!;
  final fields = [
    for (final key in kameez.fieldKeys) ?MeasurementFields.byKey[key],
  ];

  test('English headers map to customer details', () {
    final targets = RegisterMapping.autoMap([
      'Customer Name',
      'Mobile No.',
      'WhatsApp Number',
      'Address',
      'Remarks',
      'Order #',
    ], const []);
    expect(targets, [
      const CustomerTarget(CustomerColumn.name),
      const CustomerTarget(CustomerColumn.phone),
      const CustomerTarget(CustomerColumn.whatsapp),
      const CustomerTarget(CustomerColumn.address),
      const CustomerTarget(CustomerColumn.notes),
      const IgnoreColumn(),
    ]);
  });

  test('Urdu headers map too', () {
    expect(RegisterMapping.autoMap(['نام', 'فون', 'پتہ'], const []), [
      const CustomerTarget(CustomerColumn.name),
      const CustomerTarget(CustomerColumn.phone),
      const CustomerTarget(CustomerColumn.address),
    ]);
  });

  test('exact "Name" wins over "Father name"; each detail used once', () {
    final targets = RegisterMapping.autoMap([
      'Father Name',
      'Name',
      'Phone',
      'Phone 2',
    ], const []);
    expect(targets, [
      const IgnoreColumn(),
      const CustomerTarget(CustomerColumn.name),
      const CustomerTarget(CustomerColumn.phone),
      const IgnoreColumn(),
    ]);
  });

  test('measurement headers map to the garment fields by name or key', () {
    final targets = RegisterMapping.autoMap([
      'Name',
      'Chest',
      'WAIST',
      'shoulder',
      'Collar',
      'Colour',
    ], fields);
    expect(targets[0], const CustomerTarget(CustomerColumn.name));
    expect(targets[1], const MeasurementTarget('chest'));
    expect(targets[2], const MeasurementTarget('waist'));
    expect(targets[3], const MeasurementTarget('shoulder'));
    expect(
      targets[4],
      const MeasurementTarget('neck'),
      reason: 'Neck / Collar',
    );
    expect(targets[5], const IgnoreColumn());
  });

  test('changing garment keeps details and re-guesses measurements', () {
    final headers = ['Name', 'Chest', 'Notes'];
    final first = RegisterMapping.autoMap(headers, fields);
    expect(first[1], const MeasurementTarget('chest'));
    final none = RegisterMapping.remapMeasurements(headers, first, const []);
    expect(none, [
      const CustomerTarget(CustomerColumn.name),
      const IgnoreColumn(),
      const CustomerTarget(CustomerColumn.notes),
    ]);
  });
}

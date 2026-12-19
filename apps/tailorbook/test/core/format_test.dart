import 'package:flutter_test/flutter_test.dart';
import 'package:tailorbook/core/domain/catalog/garment_library.dart';
import 'package:tailorbook/core/domain/catalog/measurement_fields.dart';
import 'package:tailorbook/core/domain/catalog/style_options.dart';
import 'package:tailorbook/core/domain/entities/business_profile.dart';
import 'package:tailorbook/core/domain/entities/order.dart';
import 'package:tailorbook/core/presentation/format/measure_format.dart';
import 'package:tailorbook/core/presentation/format/money_format.dart';

void main() {
  group('MeasureFormat in inches', () {
    const f = MeasureFormat(MeasurementUnit.inch);

    test('shows tailor fractions', () {
      expect(f.format(38.5), '38½');
      expect(f.format(15.75), '15¾');
      expect(f.format(40), '40');
      expect(f.format(0.25), '¼');
      expect(f.formatDelta(-1.25), '−1¼');
    });

    test('parses decimals, fractions and glyphs', () {
      expect(f.parse('38.5'), 38.5);
      expect(f.parse('38 1/2'), 38.5);
      expect(f.parse('38½'), 38.5);
      expect(f.parse('38,25'), 38.25);
      expect(f.parse(''), isNull);
      expect(f.parse('abc'), isNull);
    });
  });

  group('MeasureFormat in cm', () {
    const f = MeasureFormat(MeasurementUnit.cm);

    test('stores inches, shows centimetres', () {
      expect(f.parse('100'), closeTo(39.37, 0.01));
      expect(f.format(10), '25.4');
      expect(f.toInput(10), '25.4');
    });
  });

  group('MoneyFormat', () {
    test('no decimals (PKR)', () {
      const m = MoneyFormat(symbol: 'Rs', decimals: 0, locale: 'en');
      expect(m.format(150000), 'Rs 150,000');
      expect(m.parse('1,500'), 1500);
      expect(m.toInput(1500), '1500');
    });

    test('two decimals (USD)', () {
      const m = MoneyFormat(symbol: r'$', decimals: 2, locale: 'en');
      expect(m.format(1250), r'$ 12.50');
      expect(m.parse('12.5'), 1250);
      expect(m.toInput(1250), '12.50');
    });
  });

  test('OrderStatus follows the slowest stage', () {
    expect(OrderStatus.fromStages([]), OrderStatus.booked);
    expect(
      OrderStatus.fromStages([ProductionStage.ready, ProductionStage.cutting]),
      OrderStatus.inProgress,
    );
    expect(
      OrderStatus.fromStages([ProductionStage.ready, ProductionStage.trial]),
      OrderStatus.trial,
    );
  });

  test('catalog keys are unique and every reference resolves', () {
    final keys = GarmentLibrary.builtIn.map((g) => g.key).toList();
    expect(keys.toSet().length, keys.length);
    for (final g in GarmentLibrary.builtIn) {
      for (final f in g.fieldKeys) {
        expect(MeasurementFields.byKey, contains(f), reason: '${g.key}.$f');
      }
      expect(g.fieldKeys.toSet().length, g.fieldKeys.length, reason: g.key);
      for (final s in g.styleKeys) {
        expect(StyleGroups.byKey, contains(s), reason: '${g.key}.$s');
      }
    }
  });
}

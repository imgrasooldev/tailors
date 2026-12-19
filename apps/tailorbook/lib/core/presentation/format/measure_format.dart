import '../../domain/entities/business_profile.dart';

/// Measurements are stored in inches. Tailors in inches think in fractions
/// (38½, 15¾); in centimetres one decimal is enough.
class MeasureFormat {
  const new(this.unit);

  final MeasurementUnit unit;

  static const _fractions = {
    0: '',
    1: '⅛',
    2: '¼',
    3: '⅜',
    4: '½',
    5: '⅝',
    6: '¾',
    7: '⅞',
  };

  String get suffix => unit == MeasurementUnit.inch ? '"' : ' cm';

  /// Inches → display text, without the unit.
  String format(double inches) {
    if (unit == MeasurementUnit.cm) {
      final cm = unit.fromInches(inches);
      return cm == cm.roundToDouble()
          ? cm.round().toString()
          : cm.toStringAsFixed(1);
    }
    final eighths = (inches * 8).round();
    final whole = eighths ~/ 8;
    final fraction = _fractions[eighths % 8]!;
    if (whole == 0 && fraction.isNotEmpty) return fraction;
    return '$whole$fraction';
  }

  /// Signed difference, e.g. "+½" or "−1¼".
  String formatDelta(double inches) {
    final sign = inches > 0 ? '+' : (inches < 0 ? '−' : '');
    return '$sign${format(inches.abs())}';
  }

  /// Text the user typed → inches. Accepts "38.5", "38 1/2", "38½", "97 cm".
  double? parse(String text) {
    var t = text.trim().replaceAll(',', '.');
    if (t.isEmpty) return null;
    var extra = 0.0;
    for (final MapEntry(:key, :value) in _fractions.entries) {
      if (value.isNotEmpty && t.contains(value)) {
        extra += key / 8;
        t = t.replaceAll(value, ' ');
      }
    }
    final slash = RegExp(r'(\d+)\s*/\s*(\d+)').firstMatch(t);
    if (slash != null) {
      final den = double.parse(slash.group(2)!);
      if (den != 0) extra += double.parse(slash.group(1)!) / den;
      t = t.replaceRange(slash.start, slash.end, ' ');
    }
    final number = RegExp(r'\d+(\.\d+)?').firstMatch(t);
    final base = number == null ? 0.0 : double.parse(number.group(0)!);
    final value = base + extra;
    if (value <= 0) return null;
    return unit.toInches(value);
  }

  /// Inches → text for an input field, e.g. "38.5" (no fraction glyphs, so
  /// the number keyboard can edit it).
  String toInput(double inches) {
    final v = unit.fromInches(inches);
    final rounded = (v * 100).round() / 100;
    return rounded == rounded.roundToDouble()
        ? rounded.round().toString()
        : rounded.toString();
  }
}

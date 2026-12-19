import 'package:intl/intl.dart';

/// Money is stored as integer minor units (paisa, cents, fils). This turns
/// it into text and back, with the shop's symbol and decimals.
class MoneyFormat {
  const new({required this.symbol, required this.decimals, this.locale});

  final String symbol;
  final int decimals;
  final String? locale;

  int get _factor => switch (decimals) {
    0 => 1,
    1 => 10,
    2 => 100,
    _ => 1000,
  };

  /// Minor units per one major unit, e.g. 100 for dollars.
  int get factor => _factor;

  String format(int minor, {bool withSymbol = true}) {
    final number = NumberFormat.decimalPatternDigits(
      locale: locale,
      decimalDigits: decimals,
    ).format(minor / _factor);
    return withSymbol ? '$symbol $number' : number;
  }

  /// "1,500" → 1500 minor units (or 150000 with 2 decimals). Null if empty
  /// or not a number.
  int? parse(String text) {
    final cleaned = text.replaceAll(RegExp('[^0-9.]'), '');
    if (cleaned.isEmpty) return null;
    final value = double.tryParse(cleaned);
    return value == null ? null : (value * _factor).round();
  }

  /// Minor units → editable text without grouping, e.g. "1500" or "12.50".
  String toInput(int minor) {
    if (minor == 0) return '';
    final value = minor / _factor;
    return decimals == 0 || value == value.roundToDouble()
        ? value.round().toString()
        : value.toStringAsFixed(decimals);
  }
}

import 'dart:convert';

import 'package:kit_core/kit_core.dart';

/// JSON columns ↔ domain maps and lists, tolerant of bad data (a corrupt
/// cell reads as empty instead of crashing a screen).
abstract final class Codecs {
  static String encodeDoubles(Map<String, double> map) => jsonEncode(map);

  static Map<String, double> decodeDoubles(String json) {
    try {
      final raw = jsonDecode(json);
      if (raw is! Map) return const {};
      return {
        for (final e in raw.entries)
          if (e.value is num) '${e.key}': (e.value as num).toDouble(),
      };
    } on FormatException {
      return const {};
    }
  }

  static String encodeInts(Map<String, int> map) => jsonEncode(map);

  static Map<String, int> decodeInts(String json) {
    try {
      final raw = jsonDecode(json);
      if (raw is! Map) return const {};
      return {
        for (final e in raw.entries)
          if (e.value is num) '${e.key}': (e.value as num).toInt(),
      };
    } on FormatException {
      return const {};
    }
  }

  static String encodeStrings(Map<String, String> map) => jsonEncode(map);

  static Map<String, String> decodeStrings(String json) {
    try {
      final raw = jsonDecode(json);
      if (raw is! Map) return const {};
      return {for (final e in raw.entries) '${e.key}': '${e.value}'};
    } on FormatException {
      return const {};
    }
  }

  static String encodeList(List<String> list) => jsonEncode(list);

  static List<String> decodeList(String json) {
    try {
      final raw = jsonDecode(json);
      return raw is List ? [for (final v in raw) '$v'] : const [];
    } on FormatException {
      return const [];
    }
  }

  /// Enum by name with a fallback, so renamed values never crash old rows.
  static T enumByName<T extends Enum>(
    List<T> values,
    String name,
    T fallback,
  ) => values.asNameMap()[name] ?? fallback;
}

/// Database errors become a [StorageFailure], never a raw exception.
Future<Result<T>> storage<T>(Future<T> Function() action) => guard(
  action,
  onError: (error, stackTrace) =>
      StorageFailure(cause: error, stackTrace: stackTrace),
);

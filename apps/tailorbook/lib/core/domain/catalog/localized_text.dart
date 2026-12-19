import 'package:equatable/equatable.dart';

/// A name in several languages, for catalog content (garments, measurement
/// fields, style options) that ships with the app.
///
/// UI chrome lives in the ARB files; catalog content lives here because it is
/// data: users add their own garments and fields, and a new language only
/// needs new entries in the catalog, not new code.
class LocalizedText extends Equatable {
  const new(this.en, {this.ur, this.ar, this.hi});

  /// User-made content is stored in one language only.
  const new plain(String text) : this(text);

  final String en;
  final String? ur;
  final String? ar;
  final String? hi;

  /// The text for [languageCode], falling back to English.
  String resolve(String languageCode) =>
      switch (languageCode) {
        'ur' => ur,
        'ar' => ar,
        'hi' => hi,
        _ => null,
      } ??
      en;

  /// Case-insensitive search across every language.
  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return [
      en,
      ur,
      ar,
      hi,
    ].any((t) => t != null && t.toLowerCase().contains(q));
  }

  @override
  List<Object?> get props => [en, ur, ar, hi];
}

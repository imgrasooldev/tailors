import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:kit_core/kit_core.dart';
import 'package:rxdart/rxdart.dart';

import '../domain/guide_content.dart';

/// Reads a bundled text asset; null when it is missing.
typedef AssetReader = Future<String?> Function(String path);

Future<String?> _rootBundleReader(String path) async {
  try {
    return await rootBundle.loadString(path, cache: false);
  } on Object {
    return null;
  }
}

/// Loads `assets/guide/guide_<language>.json`, falling back to English.
/// Each language is parsed once and kept in memory.
class GuideRepository {
  new({AssetReader? reader}) : _read = reader ?? _rootBundleReader;

  static String pathFor(String language) => 'assets/guide/guide_$language.json';

  static String dictionaryPathFor(String language) =>
      'assets/guide/dictionary_$language.json';

  final AssetReader _read;
  final _cache = <String, Future<GuideContent>>{};
  final _dictionaries = <String, Future<GuideDictionary>>{};

  /// The visual dictionary for [language], falling back to English.
  Future<GuideDictionary> dictionary(String language) =>
      _dictionaries[language] ??= _loadDictionary(language);

  Future<GuideDictionary> _loadDictionary(String language) async {
    for (final lang in {language, 'en'}) {
      final raw = await _read(dictionaryPathFor(lang));
      if (raw == null || raw.trim().isEmpty) continue;
      try {
        final d = GuideDictionary.fromJson(jsonDecode(raw));
        if (!d.isEmpty) return d;
      } on FormatException {
        continue;
      }
    }
    return GuideDictionary.empty;
  }

  Future<GuideContent> load(String language) =>
      _cache[language] ??= _load(language);

  Future<GuideContent> _load(String language) async {
    for (final lang in {language, 'en'}) {
      final content = await _parse(await _read(pathFor(lang)));
      if (content != null && !content.isEmpty) return content;
    }
    return GuideContent.empty;
  }

  Future<GuideContent?> _parse(String? raw) async {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      return GuideContent.fromJson(jsonDecode(raw));
    } on FormatException {
      return null;
    }
  }
}

/// What the tailor has finished and saved, kept on the phone.
class GuideProgressState {
  const new({this.done = const {}, this.saved = const {}});

  /// Completed lesson ids.
  final Set<String> done;

  /// Bookmarked ids, lessons and trends alike.
  final Set<String> saved;
}

class GuideProgress {
  new(this._prefs);

  static const doneKey = 'guide.done';
  static const savedKey = 'guide.saved';

  final PreferencesStore _prefs;
  final _subject = BehaviorSubject<GuideProgressState>();
  GuideProgressState _value = const GuideProgressState();
  Future<void>? _restored;

  Future<void> _ready() => _restored ??= _restore();

  Future<void> _restore() async {
    Set<String> read(String? raw) {
      if (raw == null || raw.isEmpty) return {};
      try {
        return {for (final v in jsonDecode(raw) as List) '$v'};
      } on Object {
        return {};
      }
    }

    try {
      _value = GuideProgressState(
        done: read(await _prefs.getString(doneKey)),
        saved: read(await _prefs.getString(savedKey)),
      );
    } on Object {
      _value = const GuideProgressState();
    }
    _subject.add(_value);
  }

  Stream<GuideProgressState> watch() {
    unawaited(_ready());
    return _subject.stream;
  }

  Future<GuideProgressState> get current async {
    await _ready();
    return _value;
  }

  Future<void> toggleDone(String lessonId) async {
    await _ready();
    final done = {..._value.done};
    if (!done.remove(lessonId)) done.add(lessonId);
    _value = GuideProgressState(done: done, saved: _value.saved);
    _subject.add(_value);
    await _prefs.setString(doneKey, jsonEncode(done.toList()));
  }

  Future<void> toggleSaved(String id) async {
    await _ready();
    final saved = {..._value.saved};
    if (!saved.remove(id)) saved.add(id);
    _value = GuideProgressState(done: _value.done, saved: saved);
    _subject.add(_value);
    await _prefs.setString(savedKey, jsonEncode(saved.toList()));
  }

  Future<void> dispose() => _subject.close();
}

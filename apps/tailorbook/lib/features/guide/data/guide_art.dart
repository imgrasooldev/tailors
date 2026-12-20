import 'package:flutter/services.dart' show AssetManifest, rootBundle;

/// Lists the bundled asset paths; replaced in tests.
typedef AssetLister = Future<Iterable<String>> Function();

Future<Iterable<String>> _manifestAssets() async {
  try {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    return manifest.listAssets();
  } on Object {
    return const [];
  }
}

/// Finds the guide's drawings by file-name convention (see
/// `assets/guide/art/STYLE.md`), so content and art can ship separately:
///
/// * trend / design `id` → `flat-<id>.svg`
/// * lesson `id` → `lesson-<id>.svg`, step N → `step-<id>-<N>.svg`
///
/// Missing drawings return null and are simply not shown.
class GuideArt {
  new({AssetLister? lister}) : _list = lister ?? _manifestAssets;

  static const dir = 'assets/guide/art/';

  final AssetLister _list;
  Set<String> _files = const {};
  Future<void>? _loading;

  /// Reads the asset manifest once.
  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    _files = {
      for (final a in await _list())
        if (a.startsWith(dir) && a.endsWith('.svg')) a.substring(dir.length),
    };
  }

  bool get isEmpty => _files.isEmpty;

  /// Full asset path for a file name in [dir], or null if it isn't bundled.
  String? file(String name) =>
      name.isNotEmpty && _files.contains(name) ? '$dir$name' : null;

  String? flatFor(String trendId) => file('flat-$trendId.svg');

  String? coverFor(String lessonId) => file('lesson-$lessonId.svg');

  /// [n] is 1-based.
  String? stepFor(String lessonId, int n) => file('step-$lessonId-$n.svg');
}

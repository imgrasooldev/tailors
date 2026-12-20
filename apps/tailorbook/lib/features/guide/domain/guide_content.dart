import 'package:equatable/equatable.dart';

/// The bundled "Learn" content: stitching lessons and season trends.
///
/// Parsed defensively — a missing or malformed field falls back to an empty
/// value instead of failing, so a typo in the JSON never breaks the screen.
/// Format: `assets/guide/README.md`.
class GuideContent extends Equatable {
  const new({
    this.version = 1,
    this.updated = '',
    this.season = const GuideSeason(),
    this.categories = const [],
    this.lessons = const [],
    this.trends = const [],
    this.tips = const [],
  });

  factory fromJson(Object? json) {
    final map = _map(json);
    return GuideContent(
      version: _int(map['version'], 1),
      updated: _str(map['updated']),
      season: GuideSeason.fromJson(map['season']),
      categories: _list(
        map['categories'],
        GuideCategory.fromJson,
      ).where((c) => c.id.isNotEmpty).toList(),
      lessons: _list(
        map['lessons'],
        GuideLesson.fromJson,
      ).where((l) => l.id.isNotEmpty && l.title.isNotEmpty).toList(),
      trends: _list(
        map['trends'],
        GuideTrend.fromJson,
      ).where((t) => t.id.isNotEmpty && t.title.isNotEmpty).toList(),
      tips: _strings(map['tips']),
    );
  }

  static const empty = GuideContent();

  final int version;

  /// "2026-12" — year and month the content was written.
  final String updated;
  final GuideSeason season;
  final List<GuideCategory> categories;
  final List<GuideLesson> lessons;
  final List<GuideTrend> trends;
  final List<String> tips;

  bool get isEmpty => lessons.isEmpty && trends.isEmpty;

  /// [updated] as a date (first of the month), or null.
  DateTime? get updatedAt {
    final parts = updated.split('-');
    final year = parts.isNotEmpty ? int.tryParse(parts[0]) : null;
    if (year == null) return null;
    final month = parts.length > 1 ? int.tryParse(parts[1]) ?? 1 : 1;
    return DateTime(year, month.clamp(1, 12));
  }

  GuideLesson? lesson(String id) {
    for (final l in lessons) {
      if (l.id == id) return l;
    }
    return null;
  }

  GuideTrend? trend(String id) {
    for (final t in trends) {
      if (t.id == id) return t;
    }
    return null;
  }

  GuideCategory? category(String id) {
    for (final c in categories) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// The lesson after [id] in reading order, if any.
  GuideLesson? nextLesson(String id) {
    final i = lessons.indexWhere((l) => l.id == id);
    return i < 0 || i + 1 >= lessons.length ? null : lessons[i + 1];
  }

  List<GuideTrend> get seasonTrends => [
    for (final t in trends)
      if (!t.isClassic) t,
  ];

  List<GuideTrend> get designs => [
    for (final t in trends)
      if (t.isClassic) t,
  ];

  /// Lessons that teach a garment of [trend] — the base technique.
  List<GuideLesson> lessonsFor(GuideTrend trend) {
    final keys = trend.garments.toSet();
    if (keys.isEmpty) return const [];
    return [
      for (final l in lessons)
        if (l.garments.any(keys.contains)) l,
    ];
  }

  /// One tip per calendar day, the same all day.
  String? tipFor(DateTime day) {
    if (tips.isEmpty) return null;
    final start = DateTime(day.year);
    final dayOfYear = DateTime(
      day.year,
      day.month,
      day.day,
    ).difference(start).inDays;
    return tips[(day.year * 366 + dayOfYear) % tips.length];
  }

  @override
  List<Object?> get props => [
    version,
    updated,
    season,
    categories,
    lessons,
    trends,
    tips,
  ];
}

class GuideSeason extends Equatable {
  const new({this.title = '', this.subtitle = ''});

  factory fromJson(Object? json) {
    final map = _map(json);
    return GuideSeason(
      title: _str(map['title']),
      subtitle: _str(map['subtitle']),
    );
  }

  final String title;
  final String subtitle;

  @override
  List<Object?> get props => [title, subtitle];
}

class GuideCategory extends Equatable {
  const new({required this.id, this.title = '', this.summary = ''});

  factory fromJson(Object? json) {
    final map = _map(json);
    final id = _str(map['id']);
    return GuideCategory(
      id: id,
      title: _str(map['title'], id),
      summary: _str(map['summary']),
    );
  }

  final String id;
  final String title;
  final String summary;

  @override
  List<Object?> get props => [id, title, summary];
}

enum LessonLevel {
  beginner,
  intermediate,
  advanced;

  static LessonLevel parse(Object? raw) => switch ('$raw'.toLowerCase()) {
    'intermediate' => intermediate,
    'advanced' => advanced,
    _ => beginner,
  };
}

class GuideStep extends Equatable {
  const new({
    this.title = '',
    this.body = '',
    this.tip = '',
    this.imageCaption = '',
  });

  factory fromJson(Object? json) {
    if (json is String) return GuideStep(body: json);
    final map = _map(json);
    return GuideStep(
      title: _str(map['title']),
      body: _str(map['body']),
      tip: _str(map['tip']),
      imageCaption: _str(map['imageCaption']),
    );
  }

  final String title;
  final String body;
  final String tip;

  /// Explains the numbers on this step's drawing (`step-<lesson>-<n>.svg`).
  final String imageCaption;

  bool get isEmpty => title.isEmpty && body.isEmpty;

  @override
  List<Object?> get props => [title, body, tip, imageCaption];
}

class GuideLesson extends Equatable {
  const new({
    required this.id,
    required this.title,
    this.category = '',
    this.summary = '',
    this.level = LessonLevel.beginner,
    this.minutes = 0,
    this.garments = const [],
    this.tools = const [],
    this.steps = const [],
    this.mistakes = const [],
    this.proTips = const [],
    this.coverCaption = '',
  });

  factory fromJson(Object? json) {
    final map = _map(json);
    return GuideLesson(
      coverCaption: _str(map['coverCaption']),
      id: _str(map['id']),
      title: _str(map['title']),
      category: _str(map['category']),
      summary: _str(map['summary']),
      level: LessonLevel.parse(map['level']),
      minutes: _int(map['minutes'], 0).clamp(0, 999),
      garments: _strings(map['garments']),
      tools: _strings(map['tools']),
      steps: _list(
        map['steps'],
        GuideStep.fromJson,
      ).where((s) => !s.isEmpty).toList(),
      mistakes: _strings(map['mistakes']),
      proTips: _strings(map['proTips']),
    );
  }

  final String id;
  final String title;
  final String category;
  final String summary;
  final LessonLevel level;
  final int minutes;
  final List<String> garments;
  final List<String> tools;
  final List<GuideStep> steps;
  final List<String> mistakes;
  final List<String> proTips;

  /// Explains the numbers on the cover drawing (`lesson-<id>.svg`).
  final String coverCaption;

  /// Case-insensitive match on the visible text.
  bool matches(String query) => _matches(query, [
    title,
    summary,
    ...garments,
    ...tools,
    for (final s in steps) s.title,
  ]);

  @override
  List<Object?> get props => [
    id,
    title,
    category,
    summary,
    level,
    minutes,
    garments,
    tools,
    steps,
    mistakes,
    proTips,
    coverCaption,
  ];
}

enum TrendAudience {
  all,
  men,
  women,
  kids;

  static TrendAudience parse(Object? raw) => switch ('$raw'.toLowerCase()) {
    'men' => men,
    'women' => women,
    'kids' => kids,
    _ => all,
  };
}

class TrendColor extends Equatable {
  const new({required this.name, required this.value});

  /// Null when [json] has no usable `#RRGGBB` hex.
  static TrendColor? tryParse(Object? json) {
    final map = _map(json);
    var hex = _str(map['hex']).replaceFirst('#', '').trim();
    if (hex.length == 6) hex = 'FF$hex';
    final value = hex.length == 8 ? int.tryParse(hex, radix: 16) : null;
    if (value == null) return null;
    return TrendColor(name: _str(map['name']), value: value);
  }

  final String name;

  /// ARGB, e.g. 0xFF9CAF88.
  final int value;

  @override
  List<Object?> get props => [name, value];
}

/// A season trend (what's in now / coming) or a classic design from the
/// library of established styles.
enum TrendKind {
  trend,
  classic;

  static TrendKind parse(Object? raw) =>
      '$raw'.toLowerCase() == 'classic' ? classic : trend;
}

class GuideTrend extends Equatable {
  const new({
    required this.id,
    required this.title,
    this.kind = TrendKind.trend,
    this.summary = '',
    this.when = '',
    this.audience = TrendAudience.all,
    this.heat = 1,
    this.garments = const [],
    this.details = const [],
    this.measurements = const [],
    this.stitching = const [],
    this.fabrics = const [],
    this.colors = const [],
    this.businessTip = '',
  });

  factory fromJson(Object? json) {
    final map = _map(json);
    return GuideTrend(
      id: _str(map['id']),
      title: _str(map['title']),
      kind: TrendKind.parse(map['kind']),
      summary: _str(map['summary']),
      when: _str(map['when']),
      audience: TrendAudience.parse(map['audience']),
      heat: _int(map['heat'], 1).clamp(1, 3),
      garments: _strings(map['garments']),
      details: _strings(map['details']),
      measurements: _strings(map['measurements']),
      stitching: _list(
        map['stitching'],
        GuideStep.fromJson,
      ).where((s) => !s.isEmpty).toList(),
      fabrics: _strings(map['fabrics']),
      colors: [
        for (final c in _rawList(map['colors'])) ?TrendColor.tryParse(c),
      ],
      businessTip: _str(map['businessTip']),
    );
  }

  final String id;
  final String title;
  final TrendKind kind;
  final String summary;

  bool get isClassic => kind == TrendKind.classic;

  /// Season or occasion, e.g. "Eid ul Fitr 2027".
  final String when;
  final TrendAudience audience;

  /// 1..3 — how hot the trend is.
  final int heat;
  final List<String> garments;
  final List<String> details;

  /// Which measurements matter for this look, with ease.
  final List<String> measurements;

  /// How to cut and stitch it, step by step.
  final List<GuideStep> stitching;
  final List<String> fabrics;
  final List<TrendColor> colors;
  final String businessTip;

  bool matches(String query) => _matches(query, [
    title,
    summary,
    when,
    ...garments,
    ...fabrics,
    ...details,
    for (final c in colors) c.name,
  ]);

  @override
  List<Object?> get props => [
    id,
    title,
    kind,
    summary,
    when,
    audience,
    heat,
    garments,
    details,
    measurements,
    stitching,
    fabrics,
    colors,
    businessTip,
  ];
}

// ---------------------------------------------------------------------------
// Visual dictionary (`assets/guide/dictionary_<lang>.json`).

/// Necklines, collars, sleeves… and measuring charts, as drawings with names.
class GuideDictionary extends Equatable {
  const new({this.groups = const [], this.charts = const []});

  factory fromJson(Object? json) {
    final map = _map(json);
    return GuideDictionary(
      groups: _list(
        map['groups'],
        DictionaryGroup.fromJson,
      ).where((g) => g.id.isNotEmpty && g.items.isNotEmpty).toList(),
      charts: _list(
        map['charts'],
        MeasureChart.fromJson,
      ).where((c) => c.id.isNotEmpty && c.image.isNotEmpty).toList(),
    );
  }

  static const empty = GuideDictionary();

  final List<DictionaryGroup> groups;
  final List<MeasureChart> charts;

  bool get isEmpty => groups.isEmpty && charts.isEmpty;

  DictionaryGroup? group(String id) {
    for (final g in groups) {
      if (g.id == id) return g;
    }
    return null;
  }

  MeasureChart? chart(String id) {
    for (final c in charts) {
      if (c.id == id) return c;
    }
    return null;
  }

  /// Items matching [query], with their group, for search results.
  List<(DictionaryGroup, DictionaryItem)> search(String query) => [
    if (query.trim().isNotEmpty)
      for (final g in groups)
        for (final i in g.items)
          if (_matches(query, [i.name, i.note, g.title])) (g, i),
  ];

  @override
  List<Object?> get props => [groups, charts];
}

class DictionaryGroup extends Equatable {
  const new({
    required this.id,
    required this.title,
    this.summary = '',
    this.items = const [],
  });

  factory fromJson(Object? json) {
    final map = _map(json);
    return DictionaryGroup(
      id: _str(map['id']),
      title: _str(map['title']),
      summary: _str(map['summary']),
      items: _list(
        map['items'],
        DictionaryItem.fromJson,
      ).where((i) => i.id.isNotEmpty && i.image.isNotEmpty).toList(),
    );
  }

  final String id;
  final String title;
  final String summary;
  final List<DictionaryItem> items;

  @override
  List<Object?> get props => [id, title, summary, items];
}

class DictionaryItem extends Equatable {
  const new({
    required this.id,
    required this.name,
    required this.image,
    this.note = '',
  });

  factory fromJson(Object? json) {
    final map = _map(json);
    return DictionaryItem(
      id: _str(map['id']),
      name: _str(map['name']),
      note: _str(map['note']),
      image: _str(map['image']),
    );
  }

  final String id;
  final String name;
  final String note;

  /// File name inside `assets/guide/art/`.
  final String image;

  @override
  List<Object?> get props => [id, name, note, image];
}

class MeasureChart extends Equatable {
  const new({
    required this.id,
    required this.title,
    required this.image,
    this.summary = '',
    this.points = const [],
  });

  factory fromJson(Object? json) {
    final map = _map(json);
    return MeasureChart(
      id: _str(map['id']),
      title: _str(map['title']),
      summary: _str(map['summary']),
      image: _str(map['image']),
      points: [
        for (final (i, raw) in _rawList(map['points']).indexed)
          if (raw is Map) MeasurePoint.fromJson(raw, i + 1),
      ].where((p) => p.name.isNotEmpty).toList(),
    );
  }

  final String id;
  final String title;
  final String summary;
  final String image;
  final List<MeasurePoint> points;

  @override
  List<Object?> get props => [id, title, summary, image, points];
}

class MeasurePoint extends Equatable {
  const new({required this.n, required this.name, this.how = ''});

  factory fromJson(Object? json, int fallbackN) {
    final map = _map(json);
    return MeasurePoint(
      n: _int(map['n'], fallbackN),
      name: _str(map['name']),
      how: _str(map['how']),
    );
  }

  final int n;
  final String name;
  final String how;

  @override
  List<Object?> get props => [n, name, how];
}

// ---------------------------------------------------------------------------
// Tolerant JSON helpers.

Map<String, Object?> _map(Object? json) =>
    json is Map ? json.cast<String, Object?>() : const {};

List<Object?> _rawList(Object? json) => json is List ? json : const [];

List<T> _list<T>(Object? json, T Function(Object? item) parse) => [
  for (final item in _rawList(json))
    if (item is Map || item is String) parse(item),
];

String _str(Object? value, [String fallback = '']) {
  if (value is String) return value.trim();
  if (value is num) return '$value';
  return fallback;
}

int _int(Object? value, int fallback) => switch (value) {
  final int v => v,
  final num v => v.round(),
  final String v => int.tryParse(v.trim()) ?? fallback,
  _ => fallback,
};

List<String> _strings(Object? json) => [
  for (final item in _rawList(json))
    if (_str(item).isNotEmpty) _str(item),
];

bool _matches(String query, Iterable<String> fields) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return true;
  return fields.any((f) => f.toLowerCase().contains(q));
}

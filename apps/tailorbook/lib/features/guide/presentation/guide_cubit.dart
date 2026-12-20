import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/guide_art.dart';
import '../data/guide_repository.dart';
import '../domain/guide_content.dart';

enum GuideStatus { loading, ready }

enum GuideTab { lessons, trends, designs, saved }

class GuideState extends Equatable {
  const new({
    this.status = GuideStatus.loading,
    this.content = GuideContent.empty,
    this.done = const {},
    this.saved = const {},
    this.tab = GuideTab.lessons,
    this.category,
    this.query = '',
    this.audience,
    this.dictionary = GuideDictionary.empty,
    this.art,
  });

  final GuideStatus status;
  final GuideContent content;
  final Set<String> done;
  final Set<String> saved;
  final GuideTab tab;

  /// Selected lesson category id; null = all.
  final String? category;
  final String query;

  /// Designs tab filter; null = everyone.
  final TrendAudience? audience;

  /// Necklines, collars, sleeves… and measuring charts.
  final GuideDictionary dictionary;

  /// Finds drawings by file name; null until the asset list is read.
  final GuideArt? art;

  String? flatFor(String trendId) => art?.flatFor(trendId);

  String? coverFor(String lessonId) => art?.coverFor(lessonId);

  String? stepFor(String lessonId, int n) => art?.stepFor(lessonId, n);

  /// Path of a dictionary / chart drawing, if bundled.
  String? artFile(String name) => art?.file(name);

  /// Dictionary items matching the search box.
  List<(DictionaryGroup, DictionaryItem)> get dictionaryMatches =>
      dictionary.search(query);

  int get doneCount => content.lessons.where((l) => done.contains(l.id)).length;

  List<GuideLesson> get visibleLessons => [
    for (final l in content.lessons)
      if ((category == null || l.category == category) && l.matches(query)) l,
  ];

  List<GuideTrend> get visibleTrends => [
    for (final t in content.seasonTrends)
      if (t.matches(query)) t,
  ];

  /// Classic designs; a men/women/kids filter keeps "everyone" designs too.
  List<GuideTrend> get visibleDesigns => [
    for (final t in content.designs)
      if ((audience == null ||
              t.audience == audience ||
              t.audience == TrendAudience.all) &&
          t.matches(query))
        t,
  ];

  List<GuideLesson> get savedLessons => [
    for (final l in content.lessons)
      if (saved.contains(l.id) && l.matches(query)) l,
  ];

  List<GuideTrend> get savedTrends => [
    for (final t in content.trends)
      if (saved.contains(t.id) && t.matches(query)) t,
  ];

  GuideState copyWith({
    GuideStatus? status,
    GuideContent? content,
    Set<String>? done,
    Set<String>? saved,
    GuideTab? tab,
    String? Function()? category,
    String? query,
    TrendAudience? Function()? audience,
    GuideDictionary? dictionary,
    GuideArt? art,
  }) => GuideState(
    status: status ?? this.status,
    content: content ?? this.content,
    done: done ?? this.done,
    saved: saved ?? this.saved,
    tab: tab ?? this.tab,
    category: category == null ? this.category : category(),
    query: query ?? this.query,
    audience: audience == null ? this.audience : audience(),
    dictionary: dictionary ?? this.dictionary,
    art: art ?? this.art,
  );

  @override
  List<Object?> get props => [
    status,
    content,
    done,
    saved,
    tab,
    category,
    query,
    audience,
    dictionary,
    art,
  ];
}

/// Guide home, lesson and trend pages all read this: the content for the
/// app language plus the tailor's progress.
class GuideCubit extends Cubit<GuideState> {
  new(
    this._repository,
    this._progress, {
    this._art,
    GuideTab tab = GuideTab.lessons,
  }) : super(GuideState(tab: tab));

  final GuideRepository _repository;
  final GuideProgress _progress;
  final GuideArt? _art;
  StreamSubscription<GuideProgressState>? _sub;

  Future<void> start(String language) async {
    final (content, dictionary, _) = await (
      _repository.load(language),
      _repository.dictionary(language),
      _art?.load() ?? Future<void>.value(),
    ).wait;
    if (isClosed) return;
    emit(
      state.copyWith(
        status: GuideStatus.ready,
        content: content,
        dictionary: dictionary,
        art: _art,
      ),
    );
    await _sub?.cancel();
    _sub = _progress.watch().listen((p) {
      if (!isClosed) emit(state.copyWith(done: p.done, saved: p.saved));
    });
  }

  void selectTab(GuideTab tab) => emit(state.copyWith(tab: tab));

  void selectCategory(String? id) =>
      emit(state.copyWith(category: () => id == state.category ? null : id));

  void selectAudience(TrendAudience? a) =>
      emit(state.copyWith(audience: () => a == state.audience ? null : a));

  void search(String query) => emit(state.copyWith(query: query));

  Future<void> toggleDone(String lessonId) => _progress.toggleDone(lessonId);

  Future<void> toggleSaved(String id) => _progress.toggleSaved(id);

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return await super.close();
  }
}

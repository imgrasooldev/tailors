import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/presentation/routes.dart';
import '../../l10n/l10n.dart';
import 'data/guide_art.dart';
import 'data/guide_repository.dart';
import 'presentation/guide_cubit.dart';
import 'presentation/pages/guide_page.dart';
import 'presentation/pages/lesson_page.dart';
import 'presentation/pages/trend_page.dart';
import 'presentation/widgets/guide_section.dart';

/// "Learn": stitching lessons and season trends, bundled with the app as
/// JSON (`assets/guide/`), so it works offline. Progress and bookmarks stay
/// on the phone.
class GuideModule extends FeatureModule {
  const new();

  @override
  String get name => 'guide';

  @override
  void register(GetIt di, AppConfig config) => di
    ..registerLazySingleton(GuideRepository.new)
    ..registerLazySingleton(GuideArt.new)
    ..registerLazySingleton(
      () => GuideProgress(di()),
      dispose: (p) => p.dispose(),
    )
    ..registerFactory(() => GuideCubit(di(), di(), art: di()));

  @override
  List<RouteBase> routes(GetIt di) {
    Widget provide(BuildContext context, Widget child) => BlocProvider(
      create: (_) =>
          di<GuideCubit>()
            ..start(Localizations.localeOf(context).languageCode).ignore(),
      child: child,
    );

    return [
      GoRoute(
        path: AppRoutes.guide,
        builder: (context, state) => provide(context, const GuidePage()),
      ),
      GoRoute(
        path: AppRoutes.guideLessonPattern,
        builder: (context, state) =>
            provide(context, LessonPage(lessonId: state.pathParameters['id']!)),
      ),
      GoRoute(
        path: AppRoutes.guideTrendPattern,
        builder: (context, state) =>
            provide(context, TrendPage(trendId: state.pathParameters['id']!)),
      ),
    ];
  }

  @override
  List<SettingsSection> settingsSections(GetIt di) => [
    SettingsSection(
      title: (context) => context.l10n.guideSectionTitle,
      order: 3,
      builder: (_) => const GuideSection(),
    ),
  ];
}

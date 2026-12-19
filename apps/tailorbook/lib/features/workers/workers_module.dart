import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';

import '../../core/presentation/routes.dart';
import '../../l10n/l10n.dart';
import 'presentation/detail/worker_detail_cubit.dart';
import 'presentation/detail/worker_detail_page.dart';
import 'presentation/editor/worker_editor_cubit.dart';
import 'presentation/editor/worker_editor_page.dart';
import 'presentation/list/workers_cubit.dart';
import 'presentation/list/workers_page.dart';
import 'presentation/widgets/workers_section.dart';

/// Karigars paid by the piece: rates, work in hand, advances and wage slips.
/// Pieces are assigned on the workshop board; the account lives in core
/// (`WorkerRepository`).
class WorkersModule extends FeatureModule {
  const new();

  @override
  String get name => 'workers';

  @override
  void register(GetIt di, AppConfig config) => di
    ..registerFactory(() => WorkersCubit(di()))
    ..registerFactory(() => WorkerEditorCubit(di()))
    ..registerFactory(() => WorkerDetailCubit(di(), di()));

  @override
  List<RouteBase> routes(GetIt di) => [
    GoRoute(
      path: AppRoutes.workers,
      builder: (context, state) => BlocProvider(
        create: (_) => di<WorkersCubit>()..start(),
        child: const WorkersPage(),
      ),
    ),
    // Before the `:id` pattern, so "new" is not read as an id.
    GoRoute(
      path: AppRoutes.workerNew,
      builder: (context, state) => BlocProvider(
        create: (_) => di<WorkerEditorCubit>()..start().ignore(),
        child: const WorkerEditorPage(),
      ),
    ),
    GoRoute(
      path: AppRoutes.workerEditPattern,
      builder: (context, state) => BlocProvider(
        create: (_) =>
            di<WorkerEditorCubit>()..start(state.pathParameters['id']).ignore(),
        child: const WorkerEditorPage(),
      ),
    ),
    GoRoute(
      path: AppRoutes.workerPattern,
      builder: (context, state) => BlocProvider(
        create: (_) =>
            di<WorkerDetailCubit>()..start(state.pathParameters['id']!),
        child: const WorkerDetailPage(),
      ),
    ),
  ];

  @override
  List<SettingsSection> settingsSections(GetIt di) => [
    SettingsSection(
      title: (context) => context.l10n.workersSectionTitle,
      order: 2,
      builder: (_) => const WorkersSection(),
    ),
  ];
}

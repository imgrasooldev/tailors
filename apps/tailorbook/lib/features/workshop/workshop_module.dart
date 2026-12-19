import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/presentation/routes.dart';
import '../../l10n/l10n.dart';
import 'presentation/board/workshop_cubit.dart';
import 'presentation/pages/workshop_page.dart';

/// The production board: every piece by stage, received → ready.
class WorkshopModule extends FeatureModule {
  const new();

  @override
  String get name => 'workshop';

  @override
  void register(GetIt di, AppConfig config) {
    di.registerFactory(() => WorkshopCubit(di(), di(), di()));
  }

  @override
  ShellDestination get destination => ShellDestination(
    path: AppRoutes.workshop,
    icon: Icons.view_kanban_outlined,
    selectedIcon: Icons.view_kanban,
    label: (context) => context.l10n.navWorkshop,
  );

  @override
  List<RouteBase> shellRoutes(GetIt di) => [
    GoRoute(
      path: AppRoutes.workshop,
      builder: (context, state) => BlocProvider(
        create: (_) => di<WorkshopCubit>()..start(),
        child: const WorkshopPage(),
      ),
    ),
  ];
}

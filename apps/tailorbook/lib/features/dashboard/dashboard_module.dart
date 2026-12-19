import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/domain/repositories/backup_history.dart';
import '../../core/presentation/routes.dart';
import '../../l10n/l10n.dart';
import 'presentation/cubit/dashboard_cubit.dart';
import 'presentation/pages/dashboard_page.dart';

/// Home tab: today's work, money and the workshop at a glance.
class DashboardModule extends FeatureModule {
  const new();

  @override
  String get name => 'dashboard';

  @override
  void register(GetIt di, AppConfig config) => di.registerFactory(
    () => DashboardCubit(
      orders: di(),
      customers: di(),
      clock: di(),
      // Registered by the backup module, which is off outside offline mode.
      backups: di.isRegistered<BackupHistory>() ? di<BackupHistory>() : null,
    ),
  );

  @override
  ShellDestination get destination => ShellDestination(
    path: AppRoutes.home,
    icon: Icons.space_dashboard_outlined,
    selectedIcon: Icons.space_dashboard,
    label: (context) => context.l10n.navHome,
  );

  @override
  List<RouteBase> shellRoutes(GetIt di) => [
    GoRoute(
      path: AppRoutes.home,
      builder: (context, state) => BlocProvider(
        create: (_) => di<DashboardCubit>()..start(),
        child: const DashboardPage(),
      ),
    ),
  ];
}

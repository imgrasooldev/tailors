import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import 'data/appearance_repository.dart';
import 'presentation/appearance_cubit.dart';
import 'presentation/settings_page.dart';
import 'presentation/sync_status_cubit.dart';

/// Theme, language, data mode and sync status.
class SettingsModule extends FeatureModule {
  const new();

  static const path = '/settings';

  /// Same name the onboarding module looks up.
  static const localeSetterName = 'app.setLocale';

  @override
  String get name => 'settings';

  @override
  void register(GetIt di, AppConfig config) {
    di
      ..registerLazySingleton(() => AppearanceRepository(di()))
      // App-wide: one instance, provided above MaterialApp.
      ..registerLazySingleton(() {
        final cubit = AppearanceCubit(di());
        unawaited(cubit.load());
        return cubit;
      })
      // Lets onboarding switch the language without importing this
      // feature: looked up by name as a plain function type.
      ..registerLazySingleton<Future<void> Function(Locale?)>(
        () => di<AppearanceCubit>().setLocale,
        instanceName: localeSetterName,
      );
    if (config.dataMode.usesOutbox) {
      di.registerFactory(() => SyncStatusCubit(di()));
    }
  }

  @override
  ShellDestination get destination => ShellDestination(
    path: path,
    icon: Icons.more_horiz,
    selectedIcon: Icons.menu_open,
    label: (context) => context.l10n.navMore,
  );

  @override
  List<RouteBase> shellRoutes(GetIt di) => [
    GoRoute(
      path: path,
      builder: (context, state) {
        final mode = di<AppConfig>().dataMode;
        final page = SettingsPage(
          dataMode: mode,
          sections: di<SettingsSections>().all,
        );
        return mode.usesOutbox
            ? BlocProvider(create: (_) => di<SyncStatusCubit>(), child: page)
            : page;
      },
    ),
  ];
}

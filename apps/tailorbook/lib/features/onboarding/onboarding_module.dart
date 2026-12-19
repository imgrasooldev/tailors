import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';

import 'data/onboarding_repository.dart';
import 'presentation/onboarding_page.dart';
import 'presentation/shop_setup_cubit.dart';

/// Welcome pages and shop setup, shown once before anything else.
///
/// Put it *first* (after the core module) in `appModules`: route guards run
/// in module order. Onboarding counts as done only once the shop is set up.
class OnboardingModule extends FeatureModule {
  const new();

  static const path = '/welcome';

  /// GetIt instance name of the app-language setter (a [LocaleSetter])
  /// registered by the settings module. Optional.
  static const localeSetterName = 'app.setLocale';

  @override
  String get name => 'onboarding';

  @override
  void register(GetIt di, AppConfig config) => di
    ..registerLazySingleton(
      () => OnboardingRepository(di()),
      dispose: (repo) => repo.dispose(),
    )
    ..registerFactory(
      () => ShopSetupCubit(
        di(),
        onCompleted: di<OnboardingRepository>().complete,
      ),
    );

  @override
  Future<void> initialize(GetIt di) => di<OnboardingRepository>().load();

  @override
  List<RouteBase> routes(GetIt di) => [
    GoRoute(
      path: path,
      name: 'onboarding',
      builder: (context, state) => BlocProvider(
        create: (_) => di<ShopSetupCubit>()..start().ignore(),
        child: OnboardingPage(
          onLanguageChanged:
              di.isRegistered<LocaleSetter>(instanceName: localeSetterName)
              ? di<LocaleSetter>(instanceName: localeSetterName)
              : null,
        ),
      ),
    ),
  ];

  @override
  ModuleRedirect redirect(GetIt di) => (context, state) {
    final done = di<OnboardingRepository>().isCompleted;
    // Not done: always answer, even on the page itself — answering with the
    // current page means "stay", so later guards wait their turn.
    if (!done) return path;
    if (state.matchedLocation == path) return '/';
    return null;
  };

  @override
  Stream<Object?> routerRefresh(GetIt di) => di<OnboardingRepository>().watch();
}

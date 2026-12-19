import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';

import '../../core/presentation/routes.dart';
import '../../l10n/l10n.dart';
import 'data/register_files.dart';
import 'domain/import/register_importer.dart';
import 'presentation/expenses/expenses_cubit.dart';
import 'presentation/expenses/expenses_page.dart';
import 'presentation/garments/garment_editor_cubit.dart';
import 'presentation/garments/garment_editor_page.dart';
import 'presentation/garments/garment_library_cubit.dart';
import 'presentation/garments/garment_library_page.dart';
import 'presentation/import/import_register_cubit.dart';
import 'presentation/import/import_register_page.dart';
import 'presentation/profile/business_profile_cubit.dart';
import 'presentation/profile/business_profile_page.dart';
import 'presentation/reports/reports_cubit.dart';
import 'presentation/reports/reports_page.dart';
import 'presentation/widgets/business_section.dart';

/// Shop profile, garment library & prices, expenses and reports.
class BusinessModule extends FeatureModule {
  const new();

  @override
  String get name => 'business';

  @override
  void register(GetIt di, AppConfig config) => di
    ..registerFactory(() => BusinessProfileCubit(di()))
    ..registerFactory(() => GarmentLibraryCubit(di()))
    ..registerFactory(() => GarmentEditorCubit(di()))
    ..registerFactory(() => ExpensesCubit(di(), di()))
    ..registerFactory(
      () => ReportsCubit(orders: di(), expenses: di(), clock: di()),
    )
    ..registerLazySingleton<RegisterFiles>(PlatformRegisterFiles.new)
    ..registerFactory(
      () => ImportRegisterCubit(
        di(),
        RegisterImporter(customers: di(), measurements: di()),
      ),
    );

  @override
  List<RouteBase> routes(GetIt di) => [
    GoRoute(
      path: AppRoutes.businessProfile,
      builder: (context, state) => BlocProvider(
        create: (_) => di<BusinessProfileCubit>()..load().ignore(),
        child: const BusinessProfilePage(),
      ),
    ),
    GoRoute(
      path: AppRoutes.garmentLibrary,
      builder: (context, state) => BlocProvider(
        create: (_) => di<GarmentLibraryCubit>(),
        child: const GarmentLibraryPage(),
      ),
    ),
    // Before the `:key` pattern, so "new" is not read as a key.
    GoRoute(
      path: AppRoutes.garmentNew,
      builder: (context, state) => BlocProvider(
        create: (_) => di<GarmentEditorCubit>()..start(null).ignore(),
        child: const GarmentEditorPage(),
      ),
    ),
    GoRoute(
      path: AppRoutes.garmentEditPattern,
      builder: (context, state) => BlocProvider(
        create: (_) =>
            di<GarmentEditorCubit>()
              ..start(state.pathParameters['key']).ignore(),
        child: const GarmentEditorPage(),
      ),
    ),
    GoRoute(
      path: AppRoutes.expenses,
      builder: (context, state) => BlocProvider(
        create: (_) => di<ExpensesCubit>()..start(),
        child: const ExpensesPage(),
      ),
    ),
    GoRoute(
      path: AppRoutes.importRegister,
      builder: (context, state) => BlocProvider(
        create: (_) => di<ImportRegisterCubit>(),
        child: const ImportRegisterPage(),
      ),
    ),
    GoRoute(
      path: AppRoutes.reports,
      builder: (context, state) => BlocProvider(
        create: (_) => di<ReportsCubit>()..start(),
        child: const ReportsPage(),
      ),
    ),
  ];

  @override
  List<SettingsSection> settingsSections(GetIt di) => [
    SettingsSection(
      title: (context) => context.l10n.businessSectionTitle,
      order: 1,
      builder: (_) => const BusinessSection(),
    ),
  ];
}

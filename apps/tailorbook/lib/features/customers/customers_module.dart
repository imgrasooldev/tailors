import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/presentation/routes.dart';
import '../../l10n/l10n.dart';
import 'presentation/detail/customer_detail_cubit.dart';
import 'presentation/editor/customer_editor_cubit.dart';
import 'presentation/list/customers_cubit.dart';
import 'presentation/pages/customer_detail_page.dart';
import 'presentation/pages/customer_editor_page.dart';
import 'presentation/pages/customers_page.dart';

/// Customers: the list, profiles with family members, and the editor.
/// Data comes from the core repositories registered by `CoreModule`.
class CustomersModule extends FeatureModule {
  const new();

  @override
  String get name => 'customers';

  @override
  void register(GetIt di, AppConfig config) => di
    ..registerFactory(() => CustomersCubit(di(), di()))
    ..registerFactory(() => CustomerEditorCubit(di()))
    ..registerFactory(
      () => CustomerDetailCubit(
        customers: di(),
        measurements: di(),
        orders: di(),
      ),
    );

  @override
  ShellDestination get destination => ShellDestination(
    path: AppRoutes.customers,
    icon: Icons.people_alt_outlined,
    selectedIcon: Icons.people_alt,
    label: (context) => context.l10n.navCustomers,
  );

  @override
  List<RouteBase> shellRoutes(GetIt di) => [
    GoRoute(
      path: AppRoutes.customers,
      builder: (context, state) => BlocProvider(
        create: (_) => di<CustomersCubit>()..start(),
        child: const CustomersPage(),
      ),
    ),
  ];

  @override
  List<RouteBase> routes(GetIt di) => [
    // `/customer/new` must come before `/customer/:id`.
    GoRoute(
      path: AppRoutes.customerNew,
      builder: (context, state) => BlocProvider(
        create: (_) {
          final cubit = di<CustomerEditorCubit>();
          unawaited(
            cubit.start(familyOf: state.uri.queryParameters['familyOf']),
          );
          return cubit;
        },
        child: CustomerEditorPage(clock: di()),
      ),
    ),
    GoRoute(
      path: AppRoutes.customerEditPattern,
      builder: (context, state) => BlocProvider(
        create: (_) {
          final cubit = di<CustomerEditorCubit>();
          unawaited(cubit.start(id: state.pathParameters['id']));
          return cubit;
        },
        child: CustomerEditorPage(clock: di()),
      ),
    ),
    GoRoute(
      path: AppRoutes.customerPattern,
      builder: (context, state) => BlocProvider(
        create: (_) =>
            di<CustomerDetailCubit>()..start(state.pathParameters['id']!),
        child: CustomerDetailPage(clock: di()),
      ),
    ),
  ];
}

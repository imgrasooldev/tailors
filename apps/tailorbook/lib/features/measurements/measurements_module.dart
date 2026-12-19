import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';

import '../../core/presentation/routes.dart';
import 'presentation/editor/measurement_editor_bloc.dart';
import 'presentation/history/measurement_history_cubit.dart';
import 'presentation/pages/measurement_editor_page.dart';
import 'presentation/pages/measurement_history_page.dart';

/// Taking, comparing, sharing and printing measurements. No tab of its own:
/// it opens from a customer, an order or the dashboard.
class MeasurementsModule extends FeatureModule {
  const new();

  @override
  String get name => 'measurements';

  @override
  void register(GetIt di, AppConfig config) => di
    ..registerFactory(
      () => MeasurementEditorBloc(
        customers: di(),
        measurements: di(),
        garments: di(),
        // Optional: only when the review module is in the app.
        onSaved: di.isRegistered<AppReview>()
            ? di<AppReview>().significantEvent
            : null,
      ),
    )
    ..registerFactoryParam<MeasurementHistoryCubit, String, void>(
      (garmentKey, _) =>
          MeasurementHistoryCubit(di(), di(), garmentKey: garmentKey),
    );

  @override
  List<RouteBase> routes(GetIt di) => [
    // History first: `/measure/:customerId/history` is more specific.
    GoRoute(
      path: AppRoutes.measurementHistoryPattern,
      builder: (context, state) => BlocProvider(
        create: (_) {
          final cubit = di<MeasurementHistoryCubit>(
            param1: state.uri.queryParameters['garment'] ?? '',
          );
          unawaited(cubit.start(state.pathParameters['customerId']!));
          return cubit;
        },
        child: const MeasurementHistoryPage(),
      ),
    ),
    GoRoute(
      path: AppRoutes.measurementNewPattern,
      builder: (context, state) => BlocProvider(
        create: (_) => di<MeasurementEditorBloc>()
          ..add(
            MeasurementEditorStarted(
              state.pathParameters['customerId']!,
              garmentKey: state.uri.queryParameters['garment'],
              fromId: state.uri.queryParameters['from'],
            ),
          ),
        child: const MeasurementEditorPage(),
      ),
    ),
  ];
}

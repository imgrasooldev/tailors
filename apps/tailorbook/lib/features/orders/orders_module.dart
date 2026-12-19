import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/presentation/routes.dart';
import '../../l10n/l10n.dart';
import 'data/order_reminders.dart';
import 'presentation/calendar/delivery_calendar_cubit.dart';
import 'presentation/detail/order_detail_cubit.dart';
import 'presentation/editor/order_editor_bloc.dart';
import 'presentation/list/orders_cubit.dart';
import 'presentation/list/orders_state.dart';
import 'presentation/pages/delivery_calendar_page.dart';
import 'presentation/pages/order_detail_page.dart';
import 'presentation/pages/order_editor_page.dart';
import 'presentation/pages/orders_page.dart';

/// Orders: booking, pieces, payments, invoices, WhatsApp messages and
/// delivery reminders. Everything works offline.
class OrdersModule extends FeatureModule {
  const new();

  @override
  String get name => 'orders';

  @override
  void register(GetIt di, AppConfig config) {
    di
      ..registerLazySingleton(
        () => OrderReminders(notifier: di(), clock: di(), prefs: di()),
      )
      ..registerFactoryParam<OrdersCubit, OrdersFilter, void>(
        (filter, _) => OrdersCubit(di(), di(), filter: filter),
      )
      ..registerFactory(() => DeliveryCalendarCubit(di(), di()))
      ..registerFactory(() => OrderDetailCubit(di(), di(), di(), workers: di()))
      ..registerFactory(
        () => OrderEditorBloc(
          orders: di(),
          customers: di(),
          measurements: di(),
          business: di(),
          clock: di(),
          // Optional: only when the review module is in the app.
          onSaved: di.isRegistered<AppReview>()
              ? di<AppReview>().significantEvent
              : null,
        ),
      );
  }

  @override
  ShellDestination get destination => ShellDestination(
    path: AppRoutes.orders,
    icon: Icons.receipt_long_outlined,
    selectedIcon: Icons.receipt_long,
    label: (context) => context.l10n.navOrders,
  );

  @override
  List<RouteBase> shellRoutes(GetIt di) => [
    GoRoute(
      path: AppRoutes.orders,
      builder: (context, state) {
        // `?filter=dueToday` (from the dashboard) opens on that chip; a new
        // filter in the address makes a fresh list.
        final filter = OrdersFilter.parse(state.uri.queryParameters['filter']);
        return BlocProvider(
          key: ValueKey(filter),
          create: (_) => di<OrdersCubit>(param1: filter)..start(),
          child: const OrdersPage(),
        );
      },
    ),
  ];

  @override
  List<RouteBase> routes(GetIt di) => [
    GoRoute(
      path: AppRoutes.deliveryCalendar,
      builder: (context, state) => BlocProvider(
        create: (_) => di<DeliveryCalendarCubit>()..start(),
        child: const DeliveryCalendarPage(),
      ),
    ),
    // Before `/order/:id`, so "new" is not read as an id.
    GoRoute(
      path: AppRoutes.orderNewPath,
      builder: (context, state) => BlocProvider(
        create: (_) => di<OrderEditorBloc>()
          ..add(
            OrderEditorStarted(
              customerId: state.uri.queryParameters['customer'],
              duplicateOf: state.uri.queryParameters['duplicate'],
            ),
          ),
        child: OrderEditorPage(customers: di(), reminders: di()),
      ),
    ),
    GoRoute(
      path: AppRoutes.orderEditPattern,
      builder: (context, state) => BlocProvider(
        create: (_) =>
            di<OrderEditorBloc>()
              ..add(OrderEditorStarted(orderId: state.pathParameters['id'])),
        child: OrderEditorPage(customers: di(), reminders: di()),
      ),
    ),
    GoRoute(
      path: AppRoutes.orderPattern,
      builder: (context, state) => BlocProvider(
        create: (_) =>
            di<OrderDetailCubit>()..start(state.pathParameters['id']!),
        child: const OrderDetailPage(),
      ),
    ),
  ];
}

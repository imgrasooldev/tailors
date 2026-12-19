import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_core/kit_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tailorbook/core/domain/entities/business_profile.dart';
import 'package:tailorbook/core/domain/entities/garment_settings.dart';
import 'package:tailorbook/core/domain/entities/order.dart';
import 'package:tailorbook/core/domain/repositories/business_repository.dart';
import 'package:tailorbook/core/domain/repositories/garment_repository.dart';
import 'package:tailorbook/core/domain/repositories/order_repository.dart';
import 'package:tailorbook/core/presentation/shop/shop_cubit.dart';
import 'package:tailorbook/features/orders/presentation/calendar/delivery_calendar_cubit.dart';
import 'package:tailorbook/features/orders/presentation/list/orders_cubit.dart';
import 'package:tailorbook/features/orders/presentation/list/orders_state.dart';
import 'package:tailorbook/features/orders/presentation/pages/delivery_calendar_page.dart';
import 'package:tailorbook/features/orders/presentation/pages/orders_page.dart';
import 'package:tailorbook/l10n/l10n.dart';

import '../../helpers/pump_app.dart';
import 'orders_test_harness.dart';

class _MockOrders extends Mock implements OrderRepository;

class _MockBusiness extends Mock implements BusinessRepository;

class _MockGarments extends Mock implements GarmentRepository;

ShopCubit _shop() {
  final business = _MockBusiness();
  final garments = _MockGarments();
  when(business.watchProfile).thenAnswer(
    (_) => Stream.value(const BusinessProfile(name: 'Royal Tailors')),
  );
  when(garments.watchCatalog)
      .thenAnswer((_) => Stream.value(const GarmentCatalog()));
  return ShopCubit(business, garments);
}

void main() {
  testWidgets('no orders yet shows the welcome and a book action', (
    tester,
  ) async {
    final orders = _MockOrders();
    when(
      () => orders.watchOrders(
        statuses: any(named: 'statuses'),
        customerId: any(named: 'customerId'),
        query: any(named: 'query'),
      ),
    ).thenAnswer((_) => Stream.value(const <Order>[]));

    await tester.pumpApp(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => _shop()),
          BlocProvider(
            create: (_) =>
                OrdersCubit(orders, FixedClock(DateTime.utc(2026, 12, 19)))
                  ..start(),
          ),
        ],
        child: const OrdersPage(),
      ),
    );
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(tester.element(find.byType(OrdersPage)));

    expect(find.text(l10n.ordersEmptyTitle), findsOneWidget);
    expect(find.text(l10n.orderNew), findsWidgets);
    expect(find.text(l10n.ordersSummary(0)), findsOneWidget);
  });

  testWidgets('header sums what is owed and chips show counts', (tester) async {
    final h = OrdersHarness();
    late OrdersCubit cubit;
    await tester.runAsync(() async {
      await h.orderDue(const Duration(hours: 3));
      await h.orderDue(const Duration(days: 4));
      cubit = OrdersCubit(h.orders, h.clock, filter: OrdersFilter.dueToday)
        ..start();
      await cubit.stream.firstWhere((s) => s.status == OrdersStatus.ready);
    });

    await tester.pumpApp(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => _shop()),
          BlocProvider.value(value: cubit),
        ],
        child: const OrdersPage(),
      ),
    );
    await tester.pump();
    await tester.pump();
    final l10n = AppLocalizations.of(tester.element(find.byType(OrdersPage)));

    expect(find.text('${l10n.ordersFilterDueToday}  1'), findsOneWidget);
    expect(find.text('${l10n.ordersFilterActive}  2'), findsOneWidget);
    expect(find.textContaining('500,000'), findsOneWidget);
    expect(find.byKey(const Key('orders-calendar')), findsOneWidget);
    // Only the order due today is listed, with its WhatsApp shortcut.
    expect(find.byTooltip(l10n.orderQuickWhatsApp), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await cubit.close();
      await h.close();
    });
  });

  testWidgets('calendar marks today and lists what is due', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final h = OrdersHarness();
    late DeliveryCalendarCubit cubit;
    await tester.runAsync(() async {
      await h.orderDue(const Duration(hours: 3), quantity: 5);
      cubit = DeliveryCalendarCubit(h.orders, h.clock)..start();
      await cubit.stream.firstWhere((s) => s.isLoaded);
    });

    await tester.pumpApp(
      MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => _shop()),
          BlocProvider.value(value: cubit),
        ],
        child: const DeliveryCalendarPage(),
      ),
    );
    await tester.pump();
    await tester.pump();
    final l10n = AppLocalizations.of(
      tester.element(find.byType(DeliveryCalendarPage)),
    );

    final today = cubit.state.today.day;
    expect(find.byKey(Key('calendar-day-$today')), findsOneWidget);
    expect(find.text(l10n.calendarBusyDay(5)), findsOneWidget);
    expect(find.text('Ali Raza'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(Key('calendar-day-${today == 1 ? 2 : 1}')));
    await tester.pump();
    expect(find.text(l10n.calendarNothingDue), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await cubit.close();
      await h.close();
    });
  });
}

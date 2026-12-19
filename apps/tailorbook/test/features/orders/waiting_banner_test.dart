import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tailorbook/core/domain/entities/business_profile.dart';
import 'package:tailorbook/core/domain/entities/garment_settings.dart';
import 'package:tailorbook/core/domain/entities/order.dart';
import 'package:tailorbook/core/domain/repositories/business_repository.dart';
import 'package:tailorbook/core/domain/repositories/garment_repository.dart';
import 'package:tailorbook/core/presentation/shop/shop_cubit.dart';
import 'package:tailorbook/features/orders/presentation/list/orders_cubit.dart';
import 'package:tailorbook/features/orders/presentation/list/orders_state.dart';
import 'package:tailorbook/features/orders/presentation/pages/orders_page.dart';
import 'package:tailorbook/l10n/l10n.dart';

import '../../helpers/pump_app.dart';
import 'orders_test_harness.dart';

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
  testWidgets('Ready list: waiting chips, rack and a reminders sheet', (
    tester,
  ) async {
    final h = OrdersHarness();
    late OrdersCubit cubit;
    await tester.runAsync(() async {
      final old = await h.orderDue(const Duration(days: 1), name: 'Old One');
      for (final item in old.items) {
        await h.orders.setItemStage(item.id, ProductionStage.ready);
      }
      await h.orders.setRack(old.id, 'B-12');
      h.clock.advance(const Duration(days: 16));
      cubit = OrdersCubit(h.orders, h.clock, filter: OrdersFilter.ready)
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

    expect(find.byKey(const Key('orders-waiting-banner')), findsOneWidget);
    expect(find.text(l10n.ordersWaitingBanner(1)), findsOneWidget);
    expect(find.text(l10n.orderWaitingDays(16)), findsOneWidget);
    expect(find.text(l10n.orderRackLabel('B-12')), findsOneWidget);

    await tester.tap(find.text(l10n.ordersWaitingBannerAction));
    await tester.pumpAndSettle();
    expect(find.text(l10n.ordersWaitingSheetTitle), findsOneWidget);
    expect(find.text(l10n.orderRemind), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(() async {
      await cubit.close();
      await h.close();
    });
  });
}

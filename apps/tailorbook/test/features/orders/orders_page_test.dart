import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_core/kit_core.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tailorbook/core/domain/entities/order.dart';
import 'package:tailorbook/core/domain/repositories/order_repository.dart';
import 'package:tailorbook/features/orders/presentation/list/orders_cubit.dart';
import 'package:tailorbook/features/orders/presentation/pages/orders_page.dart';
import 'package:tailorbook/l10n/l10n.dart';

import '../../helpers/pump_app.dart';

class _MockOrders extends Mock implements OrderRepository;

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
      BlocProvider(
        create: (_) =>
            OrdersCubit(orders, FixedClock(DateTime.utc(2026, 12, 19)))
              ..start(),
        child: const OrdersPage(),
      ),
    );
    await tester.pumpAndSettle();
    final l10n = AppLocalizations.of(tester.element(find.byType(OrdersPage)));

    expect(find.text(l10n.ordersEmptyTitle), findsOneWidget);
    expect(find.text(l10n.orderNew), findsWidgets);
  });
}

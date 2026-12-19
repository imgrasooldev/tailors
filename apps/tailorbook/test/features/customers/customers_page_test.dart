import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tailorbook/core/domain/entities/customer.dart';
import 'package:tailorbook/core/domain/entities/order.dart';
import 'package:tailorbook/core/domain/repositories/customer_repository.dart';
import 'package:tailorbook/core/domain/repositories/order_repository.dart';
import 'package:tailorbook/features/customers/presentation/list/customers_cubit.dart';
import 'package:tailorbook/features/customers/presentation/pages/customers_page.dart';
import 'package:tailorbook/l10n/l10n.dart';

import '../../helpers/pump_app.dart';

class _MockCustomers extends Mock implements CustomerRepository;

class _MockOrders extends Mock implements OrderRepository;

void main() {
  late _MockCustomers customers;
  late _MockOrders orders;

  setUp(() {
    customers = _MockCustomers();
    orders = _MockOrders();
    when(() => customers.watchCustomers(query: any(named: 'query')))
        .thenAnswer((_) => Stream.value(const <Customer>[]));
    when(
      () => orders.watchOrders(
        statuses: any(named: 'statuses'),
        customerId: any(named: 'customerId'),
        query: any(named: 'query'),
      ),
    ).thenAnswer((_) => Stream.value(const <Order>[]));
  });

  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpApp(
      BlocProvider(
        create: (_) => CustomersCubit(customers, orders)..start(),
        child: const CustomersPage(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('empty diary shows the welcome and an add action', (
    tester,
  ) async {
    await pumpPage(tester);
    final l10n = AppLocalizations.of(
      tester.element(find.byType(CustomersPage)),
    );

    expect(find.text(l10n.customersEmptyTitle), findsOneWidget);
    expect(find.text(l10n.customersEmptyMessage), findsOneWidget);
    // Header count + the FAB / empty-state action to add the first customer.
    expect(find.text(l10n.customersCount(0)), findsOneWidget);
    expect(find.text(l10n.customerNew), findsWidgets);
  });

  testWidgets('a search with no match shows "no results", not the welcome', (
    tester,
  ) async {
    await pumpPage(tester);
    final l10n = AppLocalizations.of(
      tester.element(find.byType(CustomersPage)),
    );

    await tester.enterText(find.byType(SearchBar), 'zzz');
    await tester.pumpAndSettle();

    expect(find.text(l10n.customersNoResults), findsOneWidget);
    expect(find.text(l10n.customersEmptyTitle), findsNothing);
  });
}

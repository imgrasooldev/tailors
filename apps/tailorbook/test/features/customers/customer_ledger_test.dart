import 'package:flutter_test/flutter_test.dart';
import 'package:tailorbook/core/domain/entities/order.dart';
import 'package:tailorbook/core/domain/entities/payment.dart';
import 'package:tailorbook/features/customers/presentation/detail/customer_ledger.dart';
import 'package:tailorbook/features/customers/presentation/pages/customer_detail_page.dart';
import 'package:tailorbook/l10n/gen/app_localizations_en.dart';
import 'package:tailorbook/l10n/gen/app_localizations_ur.dart';

void main() {
  final day = DateTime.utc(2026, 12);

  Order order(
    String id,
    String number,
    int price, {
    int daysIn = 0,
    OrderStatus status = OrderStatus.booked,
  }) => Order(
    id: id,
    number: number,
    customerId: 'c1',
    customerName: 'Ali',
    status: status,
    bookedAt: day.add(Duration(days: daysIn)),
    dueAt: day.add(Duration(days: daysIn + 7)),
    createdAt: day,
    updatedAt: day,
    items: [
      OrderItem(
        id: '$id-i',
        garmentKey: 'shalwar_kameez',
        garmentName: 'Shalwar Kameez',
        quantity: 1,
        unitPrice: price,
      ),
    ],
  );

  Payment pay(
    String id,
    int amount, {
    String? orderId,
    int daysIn = 0,
    PaymentKind kind = PaymentKind.payment,
  }) => Payment(
    id: id,
    customerId: 'c1',
    orderId: orderId,
    amount: amount,
    paidAt: day.add(Duration(days: daysIn)),
    kind: kind,
  );

  test('running balance, newest first; advance follows its order', () {
    final ledger = buildLedger(
      [order('o1', 'ORD-1', 5000), order('o2', 'ORD-2', 3000, daysIn: 3)],
      [
        pay('p1', 2000, orderId: 'o1', kind: PaymentKind.advance),
        pay('p2', 1000, orderId: 'o1', daysIn: 5),
        pay('p3', 500, orderId: 'o1', daysIn: 6, kind: PaymentKind.refund),
      ],
    );

    expect(ledger.map((e) => e.kind), [
      LedgerKind.refund,
      LedgerKind.payment,
      LedgerKind.order,
      LedgerKind.payment,
      LedgerKind.order,
    ]);
    expect(ledger.map((e) => e.balanceAfter), [5500, 5000, 6000, 3000, 5000]);
    expect(ledger.last.orderNumber, 'ORD-1');
    expect(ledger[1].orderNumber, 'ORD-1');
  });

  test('cancelled orders and their payments are left out', () {
    final cancelled = order('o1', 'ORD-1', 5000, status: OrderStatus.cancelled);
    final ledger = buildLedger(
      [cancelled, order('o2', 'ORD-2', 3000)],
      [pay('p1', 2000, orderId: 'o1')],
    );
    expect(ledger, hasLength(1));
    expect(ledger.single.balanceAfter, 3000);
  });

  test('reminder message names the customer, amount and shop', () {
    final en = AccountCard.reminder(
      AppLocalizationsEn(),
      name: 'Ali',
      amount: 'Rs 2,500',
      shop: 'Royal Tailors',
    );
    expect(en, contains('Ali'));
    expect(en, contains('Rs 2,500'));
    expect(en, contains('Royal Tailors'));
    final ur = AccountCard.reminder(
      AppLocalizationsUr(),
      name: 'علی',
      amount: 'Rs 2,500',
      shop: 'Royal Tailors',
    );
    expect(ur, contains('علی'));
    expect(ur, contains('Rs 2,500'));
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:tailorbook/core/domain/entities/order.dart';
import 'package:tailorbook/core/domain/entities/payment.dart';
import 'package:tailorbook/features/business/presentation/reports/report_summary.dart';

void main() {
  final now = DateTime.utc(2026, 12, 15, 9);
  final range = ReportRange.of(ReportPeriod.thisMonth, now);

  Order order(
    String id, {
    required DateTime bookedAt,
    int price = 100000,
    int quantity = 1,
    int paid = 0,
    String garment = 'shalwar_kameez',
    OrderStatus status = OrderStatus.inProgress,
    DateTime? deliveredAt,
  }) => Order(
    id: id,
    number: id,
    customerId: 'c',
    customerName: 'Ali',
    status: status,
    bookedAt: bookedAt,
    dueAt: bookedAt.add(const Duration(days: 7)),
    deliveredAt: deliveredAt,
    paid: paid,
    items: [
      OrderItem(
        id: '$id-1',
        garmentKey: garment,
        garmentName: garment,
        quantity: quantity,
        unitPrice: price,
      ),
    ],
    createdAt: bookedAt,
    updatedAt: bookedAt,
  );

  Payment payment(int amount, PaymentMethod method, {PaymentKind? kind}) =>
      Payment(
        id: '$amount$method',
        customerId: 'c',
        amount: amount,
        method: method,
        kind: kind ?? PaymentKind.payment,
        paidAt: now,
      );

  test('ranges are local calendar periods', () {
    expect(range.start, DateTime(2026, 12));
    expect(range.end, DateTime(2027));
    final last = ReportRange.of(ReportPeriod.lastMonth, now);
    expect(last.start, DateTime(2026, 11));
    expect(last.end, DateTime(2026, 12));
  });

  test('computes revenue, profit, orders and best sellers', () {
    final summary = ReportSummary.compute(
      range: range,
      orders: [
        order('A', bookedAt: now, quantity: 2, paid: 50000),
        order('B', bookedAt: now, garment: 'kurta', price: 80000),
        // Booked last month, still owes money and delivered this month.
        order(
          'C',
          bookedAt: DateTime.utc(2026, 11, 10),
          status: OrderStatus.delivered,
          deliveredAt: now,
        ),
        order('D', bookedAt: now, status: OrderStatus.cancelled),
      ],
      payments: [
        payment(50000, PaymentMethod.cash),
        payment(30000, PaymentMethod.mobileWallet),
        payment(10000, PaymentMethod.cash, kind: PaymentKind.refund),
      ],
      expenses: [
        Expense(
          id: 'e',
          category: ExpenseCategory.rent,
          amount: 20000,
          spentAt: now,
        ),
      ],
    );

    expect(summary.collected, 80000);
    expect(summary.refunded, 10000);
    expect(summary.revenue, 70000);
    expect(summary.expenses, 20000);
    expect(summary.profit, 50000);
    expect(summary.ordersBooked, 2);
    expect(summary.ordersDelivered, 1);
    expect(summary.piecesBooked, 3);
    expect(summary.bookedValue, 280000);
    expect(summary.outstanding, 150000 + 80000 + 100000);
    expect(summary.topGarments.first.key, 'shalwar_kameez');
    expect(summary.topGarments.first.pieces, 2);
    expect(summary.byMethod.first, (PaymentMethod.cash, 40000));
  });
}

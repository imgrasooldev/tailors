import 'package:kit_core/kit_core.dart';

import '../entities/order.dart';
import '../entities/payment.dart';

abstract interface class OrderRepository {
  /// Orders, newest booking first. Filters combine.
  Stream<List<Order>> watchOrders({
    Set<OrderStatus>? statuses,
    String? customerId,
    String query = '',
  });

  Stream<Order?> watchOrder(String id);

  Future<Result<Order>> getOrder(String id);

  /// Creates (with the next order number and the advance payment) or
  /// updates. Production stages of kept pieces are preserved.
  Future<Result<Order>> saveOrder(OrderDraft draft);

  /// Moves one piece; the order status follows its pieces.
  Future<Result<void>> setItemStage(String itemId, ProductionStage stage);

  /// Marks every piece delivered.
  Future<Result<void>> markDelivered(String orderId);

  /// Where the finished order is kept (rack / shelf); empty clears it.
  Future<Result<void>> setRack(String orderId, String rack);

  Future<Result<void>> cancelOrder(String orderId);

  Future<Result<void>> deleteOrder(String orderId);

  /// Pieces still in the workshop, earliest due first.
  Stream<List<ProductionCard>> watchProduction();

  Stream<List<Payment>> watchPayments({
    String? orderId,
    String? customerId,
    DateTime? from,
    DateTime? to,
  });

  Future<Result<Payment>> addPayment(PaymentDraft draft);

  Future<Result<void>> deletePayment(String id);
}

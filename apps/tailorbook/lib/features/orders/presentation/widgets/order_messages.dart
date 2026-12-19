import '../../../../core/domain/entities/order.dart';
import '../../../../core/presentation/labels.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../l10n/l10n.dart';

/// Ready-to-send WhatsApp texts for an order. The tailor sees the message
/// in WhatsApp and taps send — nothing goes out on its own.
enum OrderMessage {
  confirmation,
  ready,
  paymentReminder,
  thanks,
  status,

  /// Ready for days and not collected yet.
  pickupReminder,
}

/// The one message that fits the order right now: ready → pickup note,
/// money owed → reminder, otherwise a progress update.
OrderMessage quickMessageFor(Order order) => switch (order) {
  Order(status: OrderStatus.ready) => OrderMessage.ready,
  Order(status: OrderStatus.delivered) => OrderMessage.thanks,
  Order(balance: > 0) => OrderMessage.paymentReminder,
  _ => OrderMessage.status,
};

String orderMessageText(
  OrderMessage kind,
  Order order,
  AppLocalizations l10n,
  ShopView shop, {
  DateTime? now,
}) {
  final name = order.customerName;
  final shopName = shop.profile.name;
  final balance = shop.money(order.balance.clamp(0, 1 << 52));
  return switch (kind) {
    OrderMessage.confirmation => l10n.orderMsgConfirm(
      name,
      order.number,
      shopName,
      l10n.commonPieces(order.pieces),
      shop.money(order.totals.total),
      shop.money(order.paid),
      balance,
      shop.date(order.dueAt),
    ),
    OrderMessage.ready =>
      l10n.orderMsgReady(name, order.number, shopName) +
          (order.balance > 0 ? '\n${l10n.orderMsgBalanceLine(balance)}' : ''),
    OrderMessage.paymentReminder => l10n.orderMsgPayment(
      name,
      balance,
      order.number,
      shopName,
    ),
    OrderMessage.pickupReminder =>
      l10n.orderMsgPickup(
            name,
            order.number,
            shopName,
            order.daysWaiting(now ?? DateTime.now().toUtc()),
          ) +
          (order.balance > 0 ? '\n${l10n.orderMsgBalanceLine(balance)}' : ''),
    OrderMessage.thanks => l10n.orderMsgThanks(name, shopName, order.number),
    OrderMessage.status => l10n.orderMsgStatus(
      name,
      order.number,
      shopName,
      l10n.status(order.status),
      shop.date(order.dueAt),
    ),
  };
}

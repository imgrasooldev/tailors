import '../../../../core/domain/entities/order.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../l10n/l10n.dart';

/// Ready-to-send WhatsApp texts for an order. The tailor sees the message
/// in WhatsApp and taps send — nothing goes out on its own.
enum OrderMessage { confirmation, ready, paymentReminder, thanks }

String orderMessageText(
  OrderMessage kind,
  Order order,
  AppLocalizations l10n,
  ShopView shop,
) {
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
    OrderMessage.thanks => l10n.orderMsgThanks(name, shopName, order.number),
  };
}

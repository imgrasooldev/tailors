import 'package:flutter/services.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/entities/business_profile.dart';
import '../../../../core/domain/entities/order.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../core/presentation/theme/tailor_theme.dart';
import '../../../../core/presentation/util/contact_launcher.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/presentation/failure_message.dart';
import 'order_card.dart';
import 'order_messages.dart';

/// Opens WhatsApp with the message that fits [order] right now
/// ([quickMessageFor]). The tailor still taps send in WhatsApp.
Future<void> sendQuickWhatsApp(BuildContext context, Order order) async {
  final l10n = context.l10n;
  if (order.customerPhone.isEmpty) {
    context.showMessage(l10n.whatsAppMissing, isError: true);
    return;
  }
  final shop = context.shopNow;
  final text = orderMessageText(quickMessageFor(order), order, l10n, shop);
  final opened = await ContactLauncher.whatsApp(
    order.customerPhone,
    text,
    dialCode: CountryPreset.byCode(shop.profile.countryCode)?.dialCode ?? '',
  );
  if (!opened && context.mounted) {
    context.showMessage(l10n.openFailed, isError: true);
  }
}

/// Moves an order on: the stages before the change, empty if it was
/// handed over.
typedef AdvanceOrder = Future<Result<Map<String, ProductionStage>>> Function(
  Order order,
);

/// An [OrderCard] with swipe shortcuts and a WhatsApp button.
///
/// Swipe towards the end: next workshop stage (or hand over when every
/// piece is ready). Swipe towards the start: WhatsApp. The card never
/// leaves the list; the live stream redraws it.
class SwipeableOrderCard extends StatelessWidget {
  const new({
    required this.order,
    required this.now,
    required this.onTap,
    required this.onAdvance,
    required this.onUndo,
    super.key,
  });

  final Order order;
  final DateTime now;
  final VoidCallback onTap;
  final AdvanceOrder onAdvance;
  final Future<void> Function(Map<String, ProductionStage> before) onUndo;

  bool get _allReady =>
      order.items.every((i) => i.stage.index >= ProductionStage.ready.index);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final card = OrderCard(
      order: order,
      now: now,
      onTap: onTap,
      onWhatsApp: () => sendQuickWhatsApp(context, order),
    );
    if (!order.status.isOpen) return card;
    return Dismissible(
      key: ValueKey('swipe-${order.id}'),
      background: _SwipeBackground(
        alignment: AlignmentDirectional.centerStart,
        color: context.palette.success,
        icon: _allReady ? Icons.local_shipping_outlined : Icons.fast_forward,
        label: _allReady ? l10n.orderSwipeDeliver : l10n.orderSwipeAdvance,
      ),
      secondaryBackground: _SwipeBackground(
        alignment: AlignmentDirectional.centerEnd,
        color: context.palette.info,
        icon: Icons.chat_outlined,
        label: l10n.orderSwipeWhatsApp,
      ),
      confirmDismiss: (direction) async {
        await HapticFeedback.mediumImpact();
        if (!context.mounted) return false;
        if (direction == DismissDirection.startToEnd) {
          await _advance(context);
        } else {
          await sendQuickWhatsApp(context, order);
        }
        return false;
      },
      child: card,
    );
  }

  Future<void> _advance(BuildContext context) async {
    final l10n = context.l10n;
    final result = await onAdvance(order);
    if (!context.mounted) return;
    switch (result) {
      case Ok(value: final before) when before.isEmpty:
        context.showMessage(l10n.orderDeliveredMessage(order.number));
      case Ok(value: final before):
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(l10n.orderAdvancedMessage(order.number)),
              action: SnackBarAction(
                label: l10n.actionUndo,
                onPressed: () => onUndo(before),
              ),
            ),
          );
      case Err(:final failure):
        context.showMessage(failure.localized(l10n), isError: true);
    }
  }
}

class _SwipeBackground extends StatelessWidget {
  const new({
    required this.alignment,
    required this.color,
    required this.icon,
    required this.label,
  });

  final AlignmentGeometry alignment;
  final Color color;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    alignment: alignment,
    padding: const EdgeInsets.symmetric(horizontal: Space.lg),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.16),
      borderRadius: Corners.lgBorder,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color),
        Space.gapSm,
        Text(label, style: context.text.labelLarge?.copyWith(color: color)),
      ],
    ),
  );
}

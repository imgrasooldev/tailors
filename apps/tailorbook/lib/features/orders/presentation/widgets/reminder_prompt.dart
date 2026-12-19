import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/entities/order.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../l10n/l10n.dart';
import '../../data/order_reminders.dart';

/// After an order is saved: explain reminders and ask for notification
/// permission once, then schedule the delivery reminder. Never blocks.
Future<void> scheduleDeliveryReminder(
  BuildContext context,
  OrderReminders reminders,
  Order order,
) async {
  final l10n = context.l10n;
  final shop = context.shopNow;
  final title = l10n.orderReminderTitle(order.number);
  final body = l10n.orderReminderBody(
    order.customerName,
    l10n.commonPieces(order.pieces),
  );
  final hour = shop.profile.reminderHour;

  if (order.status.isOpen && await reminders.shouldAskPermission()) {
    if (!context.mounted) return;
    final yes = await confirm(
      context,
      title: l10n.orderReminderAskTitle,
      message: l10n.orderReminderAskMessage,
      confirmLabel: l10n.permissionContinue,
      cancelLabel: l10n.permissionNotNow,
    );
    if (yes) {
      await reminders.requestPermission();
    } else {
      await reminders.markAsked();
    }
  }
  await reminders.sync(order, reminderHour: hour, title: title, body: body);
}

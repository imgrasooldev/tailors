import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/entities/business_profile.dart';
import '../../../../core/domain/entities/order.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../core/presentation/shop/shop_cubit.dart';
import '../../../../core/presentation/theme/tailor_theme.dart';
import '../../../../core/presentation/util/contact_launcher.dart';
import '../../../../core/presentation/widgets/form_widgets.dart';
import '../../../../core/presentation/widgets/tailor_widgets.dart';
import '../../../../l10n/l10n.dart';
import 'order_card.dart';
import 'order_messages.dart';

/// Orders reminded while the app is open, so the sheet shows them ticked
/// when it is opened again. Deliberately not saved: tomorrow they may need
/// another nudge.
final Set<String> _remindedThisSession = {};

/// Card above the "Ready" list when clothes have waited too long.
class WaitingBanner extends StatelessWidget {
  const new({
    required this.waiting,
    required this.now,
    required this.minDays,
    super.key,
  });

  final List<Order> waiting;
  final DateTime now;
  final int minDays;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    return Card(
      key: const Key('orders-waiting-banner'),
      color: palette.warning.withValues(alpha: 0.10),
      child: InkWell(
        onTap: () => showPickupReminders(context, waiting, now),
        child: Padding(
          padding: const EdgeInsets.all(Space.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FormIconBadge(Icons.hourglass_bottom, color: palette.warning),
                  Space.gapMd,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.ordersWaitingBanner(waiting.length),
                          style: context.text.titleSmall,
                        ),
                        Text(
                          l10n.ordersWaitingBannerHint(minDays),
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              Space.gapMd,
              FilledButton.tonalIcon(
                onPressed: () => showPickupReminders(context, waiting, now),
                icon: const Icon(Icons.send_outlined, size: 18),
                label: Text(l10n.ordersWaitingBannerAction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> showPickupReminders(
  BuildContext context,
  List<Order> waiting,
  DateTime now,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  // The sheet is a new route: carry the shop (name, currency) into it.
  builder: (_) => BlocProvider.value(
    value: context.read<ShopCubit>(),
    child: PickupRemindersSheet(waiting: waiting, now: now),
  ),
);

/// One WhatsApp "Remind" button per waiting order.
class PickupRemindersSheet extends StatefulWidget {
  const new({required this.waiting, required this.now, super.key});

  final List<Order> waiting;
  final DateTime now;

  @override
  State<PickupRemindersSheet> createState() => _PickupRemindersSheetState();
}

class _PickupRemindersSheetState extends State<PickupRemindersSheet> {
  Future<void> _remind(Order order) async {
    final l10n = context.l10n;
    if (order.customerPhone.isEmpty) {
      context.showMessage(l10n.whatsAppMissing, isError: true);
      return;
    }
    final shop = context.shopNow;
    final opened = await ContactLauncher.whatsApp(
      order.customerPhone,
      orderMessageText(
        OrderMessage.pickupReminder,
        order,
        l10n,
        shop,
        now: widget.now,
      ),
      dialCode: CountryPreset.byCode(shop.profile.countryCode)?.dialCode ?? '',
    );
    if (!mounted) return;
    if (opened) {
      setState(() => _remindedThisSession.add(order.id));
    } else {
      context.showMessage(l10n.openFailed, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.92,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.xl),
        children: [
          Text(l10n.ordersWaitingSheetTitle, style: context.text.titleLarge),
          Space.gapXs,
          Text(
            l10n.ordersWaitingSheetHint,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
          ),
          Space.gapMd,
          for (final order in widget.waiting)
            _ReminderTile(
              order: order,
              days: order.daysWaiting(widget.now),
              balance: order.balance > 0 ? shop.money(order.balance) : null,
              sent: _remindedThisSession.contains(order.id),
              onRemind: () => _remind(order),
            ),
        ],
      ),
    );
  }
}

class _ReminderTile extends StatelessWidget {
  const new({
    required this.order,
    required this.days,
    required this.balance,
    required this.sent,
    required this.onRemind,
  });

  final Order order;
  final int days;
  final String? balance;
  final bool sent;
  final VoidCallback onRemind;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (bg, fg) = waitingColors(context, days);
    final details = [
      order.number,
      if (order.rack.isNotEmpty) l10n.orderRackLabel(order.rack),
      if (balance case final b?) '${l10n.commonBalance} $b',
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.sm),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(Space.sm + Space.xs),
          child: Row(
            children: [
              CustomerAvatar(name: order.customerName, radius: 20),
              Space.gapSm,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order.customerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall,
                    ),
                    Text(
                      details,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    Space.gapXs,
                    Pill(
                      label: l10n.orderWaitingDays(days),
                      icon: Icons.hourglass_bottom,
                      background: bg,
                      foreground: fg,
                    ),
                  ],
                ),
              ),
              Space.gapSm,
              if (sent)
                TextButton.icon(
                  onPressed: onRemind,
                  icon: Icon(
                    Icons.check_circle,
                    color: context.palette.success,
                  ),
                  label: Text(l10n.orderReminded),
                )
              else
                FilledButton.icon(
                  key: Key('remind-${order.id}'),
                  onPressed: onRemind,
                  icon: const Icon(Icons.chat_outlined, size: 18),
                  label: Text(l10n.orderRemind),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/entities/order.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../core/presentation/theme/tailor_theme.dart';
import '../../../../core/presentation/widgets/tailor_widgets.dart';
import '../../../../l10n/l10n.dart';

/// One order in a list: who, what, when, how far along and what is owed.
class OrderCard extends StatelessWidget {
  const new({
    required this.order,
    required this.now,
    required this.onTap,
    this.onWhatsApp,
    super.key,
  });

  final Order order;
  final DateTime now;
  final VoidCallback onTap;

  /// Shows a WhatsApp shortcut at the end of the bottom row.
  final VoidCallback? onWhatsApp;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final colors = context.colors;
    final (statusBg, statusFg) = statusColors(context, order.status);
    final garments = order.items.map((i) => i.garmentName).toSet().join(', ');

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.md,
            Space.md,
            Space.md,
            Space.sm + Space.xs,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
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
                          style: context.text.titleMedium,
                        ),
                        Text(
                          '${order.number} · ${l10n.commonPieces(order.pieces)}',
                          style: context.text.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (order.isExpress) ...[
                    Tooltip(
                      message: l10n.orderExpress,
                      child: Icon(
                        Icons.bolt,
                        color: context.palette.warning,
                        size: 20,
                      ),
                    ),
                    Space.gapXs,
                  ],
                  StatusPill(order.status),
                ],
              ),
              if (garments.isNotEmpty) ...[
                Space.gapSm,
                Text(
                  garments,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodyMedium,
                ),
              ],
              if (_waitingChips(context) case final chips?) ...[
                Space.gapSm,
                chips,
              ],
              if (order.status.isOpen) ...[
                Space.gapSm,
                ClipRRect(
                  borderRadius: Corners.smBorder,
                  child: LinearProgressIndicator(
                    value: order.progress,
                    minHeight: 6,
                    color: statusFg,
                    backgroundColor: statusBg.withValues(alpha: 0.6),
                  ),
                ),
              ],
              Space.gapSm,
              Row(
                children: [
                  DueLabel(
                    dueAt: order.dueAt,
                    now: now,
                    done: !order.status.isOpen,
                  ),
                  const SizedBox(width: Space.sm),
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: order.balance > 0
                          ? Text(
                              '${l10n.commonBalance} ${shop.money(order.balance)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.labelLarge?.copyWith(
                                color: colors.error,
                              ),
                            )
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  size: 16,
                                  color: context.palette.success,
                                ),
                                const SizedBox(width: Space.xs),
                                Flexible(
                                  child: Text(
                                    l10n.orderPaidInFull,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.text.labelLarge?.copyWith(
                                      color: context.palette.success,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                  if (onWhatsApp case final send?) ...[
                    Space.gapXs,
                    IconButton.filledTonal(
                      tooltip: l10n.orderQuickWhatsApp,
                      visualDensity: VisualDensity.compact,
                      iconSize: 18,
                      onPressed: send,
                      icon: const Icon(Icons.chat_outlined),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// "Waiting N days" and the rack, for orders ready to collect.
  Widget? _waitingChips(BuildContext context) {
    final ready = order.status == OrderStatus.ready;
    if (!ready && order.rack.isEmpty) return null;
    final l10n = context.l10n;
    final days = order.daysWaiting(now);
    final (bg, fg) = waitingColors(context, days);
    return Wrap(
      spacing: Space.xs,
      runSpacing: Space.xs,
      children: [
        if (ready && order.readyAt != null)
          Pill(
            label: l10n.orderWaitingDays(days),
            icon: Icons.hourglass_bottom,
            background: bg,
            foreground: fg,
          ),
        if (order.rack.isNotEmpty)
          Pill(
            label: l10n.orderRackLabel(order.rack),
            icon: Icons.shelves,
            background: context.colors.secondaryContainer,
            foreground: context.colors.onSecondaryContainer,
          ),
      ],
    );
  }
}

/// Calm for a few days, amber from a week, red from 15 days.
(Color, Color) waitingColors(BuildContext context, int days) {
  final colors = context.colors;
  final palette = context.palette;
  return switch (days) {
    >= 15 => (colors.errorContainer, colors.onErrorContainer),
    >= 7 => (palette.warning.withValues(alpha: 0.16), palette.warning),
    _ => (palette.success.withValues(alpha: 0.14), palette.success),
  };
}

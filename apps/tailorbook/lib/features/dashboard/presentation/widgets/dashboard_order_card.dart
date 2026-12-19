import 'package:go_router/go_router.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/entities/order.dart';
import '../../../../core/presentation/routes.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../core/presentation/theme/tailor_theme.dart';
import '../../../../core/presentation/widgets/tailor_widgets.dart';
import '../../../../l10n/l10n.dart';

/// Compact order row for the Home tab: who, what, when, how much is left.
class DashboardOrderCard extends StatelessWidget {
  const new({required this.order, required this.now, super.key});

  final Order order;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final garments = order.items.map((i) => i.garmentName).toSet().join(', ');

    return Card(
      child: InkWell(
        onTap: () => context.push(AppRoutes.order(order.id)),
        child: Padding(
          padding: const EdgeInsets.all(Space.sm + Space.xs),
          child: Row(
            children: [
              CustomerAvatar(name: order.customerName, radius: 20),
              const SizedBox(width: Space.sm + Space.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            order.customerName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (order.isExpress) ...[
                          const SizedBox(width: Space.xs),
                          Icon(
                            Icons.bolt,
                            size: 16,
                            color: context.palette.warning,
                          ),
                        ],
                      ],
                    ),
                    Text(
                      '${order.number} · ${l10n.commonPieces(order.pieces)}'
                      '${garments.isEmpty ? '' : ' · $garments'}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    Space.gapXs,
                    DueLabel(dueAt: order.dueAt, now: now),
                  ],
                ),
              ),
              const SizedBox(width: Space.sm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  StatusPill(order.status),
                  if (order.balance > 0) ...[
                    Space.gapSm,
                    Text(
                      shop.money(order.balance),
                      style: context.text.labelMedium?.copyWith(
                        color: context.colors.error,
                        fontWeight: FontWeight.w700,
                      ),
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
}

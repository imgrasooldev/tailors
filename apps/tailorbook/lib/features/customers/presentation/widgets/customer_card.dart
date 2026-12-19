import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../core/presentation/theme/tailor_theme.dart';
import '../../../../core/presentation/widgets/tailor_widgets.dart';
import '../../../../l10n/l10n.dart';
import '../list/customers_cubit.dart';

/// One customer in the list: avatar, name, code and phone, with what they
/// still owe and how many orders are open.
class CustomerCard extends StatelessWidget {
  const new({required this.item, required this.onTap, super.key});

  final CustomerListItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = item.customer;
    final shop = context.shop;
    final subtitle = [
      c.code,
      if (c.contactNumber.isNotEmpty) c.contactNumber,
      if (c.relation.isNotEmpty) c.relation,
    ].join('  ·  ');

    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            Space.md,
            Space.sm + Space.xs,
            Space.sm,
            Space.sm + Space.xs,
          ),
          child: Row(
            children: [
              Hero(
                tag: 'customer-avatar-${c.id}',
                child: CustomerAvatar(name: c.name, isVip: c.isVip),
              ),
              Space.gapMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleMedium,
                    ),
                    const SizedBox(height: Space.xxs),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.ltr,
                      style: context.text.bodySmall?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (item.balance > 0)
                    Pill(
                      label: shop.money(item.balance),
                      background: context.palette.warningContainer,
                      foreground: context.palette.warning,
                    ),
                  if (item.openOrders > 0) ...[
                    const SizedBox(height: Space.xs),
                    Text(
                      l10n.customerOpenOrders(item.openOrders),
                      style: context.text.labelSmall?.copyWith(
                        color: context.colors.primary,
                      ),
                    ),
                  ],
                ],
              ),
              Icon(Icons.chevron_right, color: context.colors.outline),
            ],
          ),
        ),
      ),
    );
  }
}

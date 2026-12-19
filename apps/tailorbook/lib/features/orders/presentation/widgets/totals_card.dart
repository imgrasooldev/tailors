import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/entities/order.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../core/presentation/theme/tailor_theme.dart';
import '../../../../l10n/l10n.dart';

/// Subtotal → total → paid → balance, with the total emphasised.
class TotalsCard extends StatelessWidget {
  const new({required this.totals, this.paid, super.key});

  final OrderTotals totals;

  /// When set, paid and balance lines are shown.
  final int? paid;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final colors = context.colors;
    final balance = paid == null ? null : totals.total - paid!;

    Widget line(String label, String value, {TextStyle? style, Color? color}) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: Space.xxs + 1),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: (style ?? context.text.bodyMedium)?.copyWith(
                    color: color ?? colors.onSurfaceVariant,
                  ),
                ),
              ),
              Text(
                value,
                style: (style ?? context.text.bodyMedium)?.copyWith(
                  color: color,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        );

    return Card(
      color: colors.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.all(Space.md),
        child: Column(
          children: [
            line(l10n.orderSubtotal, shop.money(totals.subtotal)),
            if (totals.discount > 0)
              line(l10n.orderDiscount, '− ${shop.money(totals.discount)}'),
            if (totals.surcharge > 0)
              line(l10n.orderSurcharge, shop.money(totals.surcharge)),
            if (totals.tax > 0)
              line(
                l10n.orderTaxLine(totals.taxPercent.toStringAsFixed(1)),
                shop.money(totals.tax),
              ),
            const Divider(height: Space.lg),
            line(
              l10n.commonTotal,
              shop.money(totals.total),
              style: context.text.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
              color: colors.onSurface,
            ),
            if (paid != null) ...[
              line(
                l10n.commonPaid,
                shop.money(paid!),
                color: context.palette.success,
              ),
              line(
                l10n.commonBalance,
                shop.money(balance!.clamp(0, 1 << 52)),
                style: context.text.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                color: balance > 0 ? colors.error : context.palette.success,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

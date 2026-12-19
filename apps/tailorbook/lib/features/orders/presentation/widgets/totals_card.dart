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

    final light = Theme.of(context).brightness == Brightness.light;
    return Container(
      decoration: BoxDecoration(
        color: light ? colors.surfaceContainerLowest : colors.surfaceContainer,
        borderRadius: Corners.lgBorder,
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.7)),
        boxShadow: [
          if (light)
            BoxShadow(
              color: colors.shadow.withValues(alpha: 0.05),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.md,
              Space.md,
              Space.md,
              Space.xs,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.receipt_long_outlined,
                  size: 20,
                  color: colors.primary,
                ),
                const SizedBox(width: Space.sm),
                Text(
                  l10n.orderBillSummary,
                  style: context.text.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.md),
            child: Column(
              children: [
                line(l10n.orderSubtotal, shop.money(totals.subtotal)),
                if (totals.discount > 0)
                  line(
                    l10n.orderDiscount,
                    '− ${shop.money(totals.discount)}',
                    color: context.palette.success,
                  ),
                if (totals.surcharge > 0)
                  line(
                    l10n.orderSurcharge,
                    '+ ${shop.money(totals.surcharge)}',
                  ),
                if (totals.tax > 0)
                  line(
                    l10n.orderTaxLine(totals.taxPercent.toStringAsFixed(1)),
                    '+ ${shop.money(totals.tax)}',
                  ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: Space.sm),
                  child: _DashedLine(),
                ),
                line(
                  l10n.commonTotal,
                  shop.money(totals.total),
                  style: context.text.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                  color: colors.onSurface,
                ),
                const SizedBox(height: Space.sm),
              ],
            ),
          ),
          if (paid != null)
            Container(
              color: (balance! > 0 ? colors.error : context.palette.success)
                  .withValues(alpha: 0.07),
              padding: const EdgeInsets.fromLTRB(
                Space.md,
                Space.sm,
                Space.md,
                Space.sm + Space.xxs,
              ),
              child: Column(
                children: [
                  line(
                    l10n.commonPaid,
                    shop.money(paid!),
                    color: context.palette.success,
                  ),
                  line(
                    l10n.commonBalance,
                    shop.money(balance.clamp(0, 1 << 52)),
                    style: context.text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                    color: balance > 0 ? colors.error : context.palette.success,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The tear line of a paper receipt.
class _DashedLine extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(double.infinity, 1),
    painter: _DashPainter(context.colors.outlineVariant),
  );
}

class _DashPainter extends CustomPainter {
  const new(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var x = 0.0; x < size.width; x += 9) {
      canvas.drawLine(Offset(x, 0), Offset(x + 5, 0), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}

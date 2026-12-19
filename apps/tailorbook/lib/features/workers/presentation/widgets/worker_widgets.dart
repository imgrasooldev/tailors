import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../core/presentation/widgets/tailor_widgets.dart';
import '../../../../l10n/l10n.dart';
import 'worker_labels.dart';

/// "Rs 4,200 to pay" / "Advance Rs 500" / "Settled", coloured.
class BalancePill extends StatelessWidget {
  const new(this.balance, {super.key});

  final int balance;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final color = balanceColor(context, balance);
    final label = balance > 0
        ? l10n.workerToPay(shop.money(balance))
        : balance < 0
        ? l10n.workerAdvanceBalance(shop.money(-balance))
        : l10n.workerSettled;
    return Pill(
      label: label,
      icon: balance == 0 ? Icons.check_circle_outline : null,
      background: color.withValues(alpha: 0.14),
      foreground: color,
    );
  }
}

/// A card section with a title row, used on the karigar sheet and editor.
class WorkerSection extends StatelessWidget {
  const new({
    required this.title,
    required this.children,
    this.icon,
    this.trailing,
    super.key,
  });

  final String title;
  final IconData? icon;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Space.md),
    child: Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Space.md,
          Space.sm + Space.xs,
          Space.md,
          Space.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20, color: context.colors.primary),
                  Space.gapSm,
                ],
                Expanded(
                  child: Text(
                    title,
                    style: context.text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
            Space.gapSm,
            ...children,
          ],
        ),
      ),
    ),
  );
}

/// Muted one-line message inside an empty section.
class SectionEmpty extends StatelessWidget {
  const new(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Space.sm),
    child: Text(
      message,
      style: context.text.bodyMedium?.copyWith(
        color: context.colors.onSurfaceVariant,
      ),
    ),
  );
}

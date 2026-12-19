import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/entities/order.dart';
import '../../../../core/presentation/labels.dart';
import '../../../../core/presentation/theme/tailor_theme.dart';
import '../../../../core/presentation/widgets/tailor_widgets.dart';
import '../../../../l10n/l10n.dart';

/// One piece on the board. Tap: next stage. Hold: drag to another column.
/// Menu: any stage, or open the order.
class ProductionTile extends StatelessWidget {
  const new({
    required this.card,
    required this.now,
    required this.onAdvance,
    required this.onMoveTo,
    required this.onOpenOrder,
    super.key,
  });

  final ProductionCard card;
  final DateTime now;
  final VoidCallback? onAdvance;
  final ValueChanged<ProductionStage> onMoveTo;
  final VoidCallback onOpenOrder;

  @override
  Widget build(BuildContext context) {
    final tile = _TileBody(
      card: card,
      now: now,
      onAdvance: onAdvance,
      onMoveTo: onMoveTo,
      onOpenOrder: onOpenOrder,
    );
    return LongPressDraggable<ProductionCard>(
      data: card,
      feedback: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 260),
        child: Material(
          elevation: 8,
          borderRadius: Corners.lgBorder,
          child: _TileBody(card: card, now: now, onMoveTo: (_) {}),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: tile),
      child: tile,
    );
  }
}

class _TileBody extends StatelessWidget {
  const new({
    required this.card,
    required this.now,
    required this.onMoveTo,
    this.onAdvance,
    this.onOpenOrder,
  });

  final ProductionCard card;
  final DateTime now;
  final VoidCallback? onAdvance;
  final ValueChanged<ProductionStage> onMoveTo;
  final VoidCallback? onOpenOrder;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final item = card.item;
    final next = item.stage.next;
    return Card(
      color: context.colors.surface,
      child: InkWell(
        onTap: onAdvance,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            Space.sm + Space.xs,
            Space.sm,
            Space.xs,
            Space.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      item.quantity > 1
                          ? '${item.garmentName}  ×${item.quantity}'
                          : item.garmentName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (card.isExpress)
                    Tooltip(
                      message: l10n.orderExpress,
                      child: Icon(
                        Icons.bolt,
                        size: 18,
                        color: context.palette.warning,
                      ),
                    ),
                  if (onOpenOrder != null)
                    PopupMenuButton<ProductionStage?>(
                      tooltip: l10n.workshopMoveTo,
                      icon: const Icon(Icons.more_vert, size: 20),
                      onSelected: (stage) =>
                          stage == null ? onOpenOrder!() : onMoveTo(stage),
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          child: ListTile(
                            leading: const Icon(Icons.open_in_new),
                            title: Text(l10n.workshopOpenOrder),
                          ),
                        ),
                        const PopupMenuDivider(),
                        for (final stage in ProductionStage.values)
                          if (stage != item.stage)
                            PopupMenuItem(
                              value: stage,
                              child: ListTile(
                                leading: Icon(
                                  TailorIcons.stage(stage),
                                  color: stageColor(context, stage),
                                ),
                                title: Text(l10n.stage(stage)),
                              ),
                            ),
                      ],
                    ),
                ],
              ),
              Text(
                '${card.orderNumber} · ${card.customerName}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              Space.gapSm,
              Row(
                children: [
                  Expanded(
                    child: DueLabel(
                      dueAt: card.dueAt,
                      now: now,
                      done: item.stage == ProductionStage.ready,
                    ),
                  ),
                  if (next != null && onAdvance != null)
                    Tooltip(
                      message: l10n.workshopMoveNext(l10n.stage(next)),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                        color: stageColor(context, next),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

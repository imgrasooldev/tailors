import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/entities/order.dart';
import '../../../../core/domain/entities/worker.dart';
import '../../../../core/presentation/labels.dart';
import '../../../../core/presentation/theme/tailor_theme.dart';
import '../../../../core/presentation/widgets/tailor_widgets.dart';
import '../../../../l10n/l10n.dart';
import 'assign_worker_sheet.dart';

/// One piece on the board. Tap: next stage. Hold: drag to another column.
/// Menu: any stage, assign a karigar, or open the order.
class ProductionTile extends StatelessWidget {
  const new({
    required this.card,
    required this.now,
    required this.onAdvance,
    required this.onMoveTo,
    required this.onOpenOrder,
    this.worker,
    this.onAssign,
    super.key,
  });

  final ProductionCard card;
  final DateTime now;
  final VoidCallback? onAdvance;
  final ValueChanged<ProductionStage> onMoveTo;
  final VoidCallback onOpenOrder;

  /// The karigar stitching this piece, if any.
  final Worker? worker;
  final VoidCallback? onAssign;

  @override
  Widget build(BuildContext context) {
    final tile = _TileBody(
      card: card,
      now: now,
      onAdvance: onAdvance,
      onMoveTo: onMoveTo,
      onOpenOrder: onOpenOrder,
      worker: worker,
      onAssign: onAssign,
    );
    return LongPressDraggable<ProductionCard>(
      data: card,
      feedback: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 260),
        child: Material(
          elevation: 8,
          borderRadius: Corners.lgBorder,
          child: _TileBody(
            card: card,
            now: now,
            worker: worker,
            onMoveTo: (_) {},
          ),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: tile),
      child: tile,
    );
  }
}

enum _TileAction { openOrder, assign }

class _TileBody extends StatelessWidget {
  const new({
    required this.card,
    required this.now,
    required this.onMoveTo,
    this.onAdvance,
    this.onOpenOrder,
    this.worker,
    this.onAssign,
  });

  final ProductionCard card;
  final DateTime now;
  final VoidCallback? onAdvance;
  final ValueChanged<ProductionStage> onMoveTo;
  final VoidCallback? onOpenOrder;
  final Worker? worker;
  final VoidCallback? onAssign;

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
                    PopupMenuButton<Object>(
                      tooltip: l10n.workshopMoveTo,
                      icon: const Icon(Icons.more_vert, size: 20),
                      onSelected: (value) => switch (value) {
                        ProductionStage stage => onMoveTo(stage),
                        _TileAction.assign => onAssign?.call(),
                        _ => onOpenOrder!(),
                      },
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: _TileAction.openOrder,
                          child: ListTile(
                            leading: const Icon(Icons.open_in_new),
                            title: Text(l10n.workshopOpenOrder),
                          ),
                        ),
                        if (onAssign != null)
                          PopupMenuItem(
                            value: _TileAction.assign,
                            child: ListTile(
                              leading: const Icon(Icons.engineering_outlined),
                              title: Text(l10n.workshopAssign),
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
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: DueLabel(
                          dueAt: card.dueAt,
                          now: now,
                          done: item.stage == ProductionStage.ready,
                        ),
                      ),
                    ),
                  ),
                  if (worker case final worker?) ...[
                    Space.gapXs,
                    WorkerChip(worker: worker),
                  ],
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

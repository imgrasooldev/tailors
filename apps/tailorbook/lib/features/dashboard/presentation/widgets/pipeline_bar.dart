import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/entities/order.dart';
import '../../../../core/presentation/labels.dart';
import '../../../../core/presentation/widgets/tailor_widgets.dart';
import '../../../../l10n/l10n.dart';

/// One stacked bar: how many pieces sit at each workshop stage, with a
/// legend underneath.
class PipelineBar extends StatelessWidget {
  const new({required this.pipeline, super.key});

  final Map<ProductionStage, int> pipeline;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final total = pipeline.values.fold(0, (a, b) => a + b);
    final stages = [
      for (final s in ProductionStage.board)
        if ((pipeline[s] ?? 0) > 0) s,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: Corners.smBorder,
          child: SizedBox(
            height: 14,
            child: total == 0
                ? ColoredBox(color: context.colors.surfaceContainerHighest)
                : Row(
                    children: [
                      for (final s in stages)
                        Expanded(
                          flex: pipeline[s]!,
                          child: Tooltip(
                            message: '${l10n.stage(s)}: ${pipeline[s]}',
                            child: ColoredBox(color: stageColor(context, s)),
                          ),
                        ),
                    ],
                  ),
          ),
        ),
        Space.gapMd,
        Wrap(
          spacing: Space.md,
          runSpacing: Space.sm,
          children: [
            for (final s in ProductionStage.board)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: stageColor(context, s),
                      shape: BoxShape.circle,
                    ),
                    child: const SizedBox.square(dimension: 10),
                  ),
                  const SizedBox(width: Space.xs + Space.xxs),
                  Text(
                    '${l10n.stage(s)} · ${pipeline[s] ?? 0}',
                    style: context.text.labelMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

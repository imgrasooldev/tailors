import 'package:go_router/go_router.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/routes.dart';
import '../../domain/guide_content.dart';
import 'art_plate.dart';
import 'guide_widgets.dart';

/// Trends and designs as a two-column lookbook: the garment drawing on a
/// white plate, its palette, then the name.
class LookbookGrid extends StatelessWidget {
  const new({
    required this.trends,
    required this.flatFor,
    required this.saved,
    super.key,
  });

  final List<GuideTrend> trends;
  final String? Function(String id) flatFor;
  final Set<String> saved;

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, constraints) {
      const gap = Space.sm + Space.xxs;
      final cell = (constraints.crossAxisExtent - gap) / 2;
      final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
      // Plate (4:5) + palette strip + two title lines + meta row.
      final extent = cell * 5 / 4 + 6 + 78 * scale.clamp(1.0, 1.6);
      return SliverGrid.builder(
        itemCount: trends.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: gap,
          crossAxisSpacing: gap,
          mainAxisExtent: extent,
        ),
        itemBuilder: (context, i) => LookbookCard(
          trend: trends[i],
          flat: flatFor(trends[i].id),
          saved: saved.contains(trends[i].id),
        ),
      );
    },
  );
}

class LookbookCard extends StatelessWidget {
  const new({required this.trend, this.flat, this.saved = false, super.key});

  final GuideTrend trend;

  /// Asset path of the garment drawing, if there is one.
  final String? flat;
  final bool saved;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Card(
      key: Key('lookbook-${trend.id}'),
      child: InkWell(
        onTap: () => context.push(AppRoutes.guideTrend(trend.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 4 / 5,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (flat case final path?)
                    ColoredBox(
                      color: plateColor,
                      child: Padding(
                        padding: const EdgeInsets.all(Space.sm),
                        child: ArtSvg(path),
                      ),
                    )
                  else
                    _NoArt(trend: trend),
                  PositionedDirectional(
                    start: Space.xs,
                    top: Space.xs,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(Corners.lg),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Space.xs,
                          vertical: 2,
                        ),
                        child: HeatFlames(
                          trend.heat,
                          classic: trend.isClassic,
                          showLabel: false,
                        ),
                      ),
                    ),
                  ),
                  if (saved)
                    PositionedDirectional(
                      end: Space.xs,
                      top: Space.xs,
                      child: Icon(Icons.bookmark, size: 20, color: c.primary),
                    ),
                ],
              ),
            ),
            SwatchStrip(trend.colors, height: 6),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  Space.sm + Space.xxs,
                  Space.sm,
                  Space.sm + Space.xxs,
                  Space.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trend.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Icon(
                          audienceIcon(trend.audience),
                          size: 16,
                          color: c.onSurfaceVariant,
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            audienceLabel(context, trend.audience),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.labelSmall?.copyWith(
                              color: c.onSurfaceVariant,
                            ),
                          ),
                        ),
                        for (final color in trend.colors.take(4))
                          Container(
                            width: 10,
                            height: 10,
                            margin: const EdgeInsetsDirectional.only(start: 3),
                            decoration: BoxDecoration(
                              color: Color(color.value),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: c.outlineVariant,
                                width: 0.5,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Until a drawing exists: the palette as a soft gradient with a hanger.
class _NoArt extends StatelessWidget {
  const new({required this.trend});

  final GuideTrend trend;

  @override
  Widget build(BuildContext context) {
    final colors = [for (final c in trend.colors.take(3)) Color(c.value)];
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: switch (colors.length) {
            0 => [c.primaryContainer, c.secondaryContainer],
            1 => [colors.first, colors.first.withValues(alpha: 0.6)],
            _ => colors,
          },
        ),
      ),
      child: Center(
        child: Icon(
          Icons.checkroom_outlined,
          size: 48,
          color: Colors.white.withValues(alpha: 0.85),
        ),
      ),
    );
  }
}

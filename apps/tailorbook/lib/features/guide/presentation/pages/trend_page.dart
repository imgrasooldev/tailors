import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/presentation/routes.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../core/presentation/theme/tailor_theme.dart';
import '../../../../core/presentation/widgets/form_widgets.dart';
import '../../../../core/presentation/widgets/tailor_widgets.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/guide_content.dart';
import '../guide_cubit.dart';
import '../widgets/art_plate.dart';
import '../widgets/guide_widgets.dart';

/// One season trend: palette, the look, which measurements matter, how to
/// stitch it step by step, fabrics and how to sell it.
class TrendPage extends StatelessWidget {
  const new({required this.trendId, super.key});

  final String trendId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GuideCubit>().state;
    if (state.status == GuideStatus.loading) {
      return const Scaffold(body: LoadingView());
    }
    final trend = state.content.trend(trendId);
    if (trend == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyView(
          icon: Icons.local_fire_department_outlined,
          title: context.l10n.guideNotFound,
        ),
      );
    }
    final cubit = context.read<GuideCubit>();
    final saved = state.saved.contains(trend.id);
    final related = state.content.lessonsFor(trend);
    final c = context.colors;
    final p = context.palette;

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: context.l10n.guideShare,
            onPressed: () => _share(context, trend),
            icon: const Icon(Icons.share_outlined),
          ),
          IconButton(
            tooltip: saved ? context.l10n.guideUnsave : context.l10n.guideSave,
            onPressed: () => cubit.toggleSaved(trend.id),
            icon: Icon(saved ? Icons.bookmark : Icons.bookmark_outline),
            color: saved ? c.primary : null,
          ),
        ],
      ),
      body: ListView(
        // A new trend opened over the same route starts at the top.
        key: ValueKey(trend.id),
        padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.xxl),
        children: [
          if (state.flatFor(trend.id) case final flat?) ...[
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: ArtPlate(
                  key: const Key('trend-flat'),
                  image: ArtImage(flat, title: trend.title),
                  padding: Space.md,
                  radius: Corners.lg,
                ),
              ),
            ),
            Space.gapMd,
          ],
          _Hero(trend: trend),
          if (trend.details.isNotEmpty) ...[
            Space.gapMd,
            BulletCard(
              title: context.l10n.guideTrendLook,
              icon: Icons.auto_awesome_outlined,
              items: trend.details,
            ),
          ],
          if (trend.measurements.isNotEmpty) ...[
            Space.gapMd,
            BulletCard(
              title: context.l10n.guideTrendMeasurements,
              icon: Icons.straighten,
              tone: p.info,
              items: trend.measurements,
            ),
          ],
          if (trend.stitching.isNotEmpty) ...[
            Space.gapMd,
            GuideSectionCard(
              title: context.l10n.guideTrendStitching,
              subtitle: context.l10n.guideStepCount(trend.stitching.length),
              icon: Icons.content_cut,
              child: StepTimeline(trend.stitching),
            ),
          ],
          if (trend.fabrics.isNotEmpty) ...[
            Space.gapMd,
            GuideSectionCard(
              title: context.l10n.guideTrendFabrics,
              icon: Icons.texture,
              child: Wrap(
                spacing: Space.sm,
                runSpacing: Space.sm,
                children: [for (final f in trend.fabrics) Chip(label: Text(f))],
              ),
            ),
          ],
          if (trend.businessTip.isNotEmpty) ...[
            Space.gapMd,
            GuideCallout(
              title: context.l10n.guideTrendBusiness,
              text: trend.businessTip,
              icon: Icons.storefront_outlined,
              background: p.successContainer.withValues(alpha: 0.7),
              foreground: p.success,
            ),
          ],
          if (related.isNotEmpty) ...[
            Space.gapLg,
            Text(
              context.l10n.guideRelatedLessons,
              style: context.text.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              context.l10n.guideRelatedHint,
              style: context.text.bodySmall?.copyWith(
                color: c.onSurfaceVariant,
              ),
            ),
            Space.gapSm,
            for (final lesson in related) ...[
              Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: Space.md,
                    vertical: Space.xs,
                  ),
                  leading: switch (state.coverFor(lesson.id)) {
                    final cover? => Container(
                      width: 52,
                      height: 40,
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: plateColor,
                        borderRadius: BorderRadius.circular(Corners.sm),
                      ),
                      child: ArtSvg(cover),
                    ),
                    null => FormIconBadge(guideCategoryIcon(lesson.category)),
                  },
                  title: Text(
                    lesson.title,
                    style: context.text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(levelLabel(context, lesson.level)),
                  trailing: state.done.contains(lesson.id)
                      ? Icon(Icons.check_circle, color: p.success)
                      : const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppRoutes.guideLesson(lesson.id)),
                ),
              ),
              Space.gapSm,
            ],
          ],
        ],
      ),
    );
  }

  Future<void> _share(BuildContext context, GuideTrend trend) async {
    final l10n = context.l10n;
    final shopName = context.shop.profile.name;
    final b = StringBuffer()..writeln('✨ ${trend.title}');
    if (trend.when.isNotEmpty) b.writeln(trend.when);
    if (trend.summary.isNotEmpty) {
      b
        ..writeln()
        ..writeln(trend.summary);
    }
    if (trend.details.isNotEmpty) {
      b.writeln();
      for (final d in trend.details) {
        b.writeln('• $d');
      }
    }
    if (trend.fabrics.isNotEmpty) {
      b
        ..writeln()
        ..writeln('${l10n.guideTrendFabrics}: ${trend.fabrics.join(', ')}');
    }
    if (trend.colors.isNotEmpty) {
      b.writeln(
        '${l10n.guideTrendColors}: '
        '${trend.colors.map((c) => c.name).where((n) => n.isNotEmpty).join(', ')}',
      );
    }
    if (shopName.trim().isNotEmpty) {
      b
        ..writeln()
        ..writeln(l10n.guideShareFooter(shopName.trim()));
    }
    await SharePlus.instance.share(
      ShareParams(text: b.toString().trim(), subject: trend.title),
    );
  }
}

class _Hero extends StatelessWidget {
  const new({required this.trend});

  final GuideTrend trend;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final garments = garmentNames(context, trend.garments);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (trend.colors.isNotEmpty) _Palette(colors: trend.colors),
        const SizedBox(height: Space.md),
        Wrap(
          spacing: Space.sm + Space.xxs,
          runSpacing: Space.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            HeatFlames(trend.heat, classic: trend.isClassic),
            if (trend.when.isNotEmpty)
              MetaItem(Icons.event_outlined, trend.when),
          ],
        ),
        const SizedBox(height: Space.sm),
        Text(
          trend.title,
          style: context.text.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.25,
          ),
        ),
        if (trend.summary.isNotEmpty) ...[
          const SizedBox(height: Space.sm),
          Text(
            trend.summary,
            style: context.text.bodyLarge?.copyWith(
              color: c.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ],
        const SizedBox(height: Space.md),
        Wrap(
          spacing: Space.sm,
          runSpacing: Space.sm,
          children: [
            Pill(
              label: audienceLabel(context, trend.audience),
              icon: audienceIcon(trend.audience),
              background: c.secondaryContainer,
              foreground: c.onSecondaryContainer,
            ),
            for (final g in garments)
              Pill(
                label: g,
                icon: Icons.checkroom_outlined,
                background: c.surfaceContainerHighest,
                foreground: c.onSurfaceVariant,
              ),
          ],
        ),
      ],
    );
  }
}

/// Big colour swatches with their names.
class _Palette extends StatelessWidget {
  const new({required this.colors});

  final List<TrendColor> colors;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surfaceContainerLow,
        borderRadius: Corners.lgBorder,
        border: Border.all(color: c.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Space.sm + Space.xxs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < colors.length; i++) ...[
              if (i > 0) const SizedBox(width: Space.sm),
              Expanded(
                child: Column(
                  children: [
                    Container(
                      height: 72,
                      decoration: BoxDecoration(
                        color: Color(colors[i].value),
                        borderRadius: Corners.mdBorder,
                        border: Border.all(
                          color: c.outlineVariant.withValues(alpha: 0.4),
                        ),
                      ),
                    ),
                    if (colors[i].name.isNotEmpty) ...[
                      const SizedBox(height: Space.xs),
                      Text(
                        colors[i].name,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.labelSmall?.copyWith(
                          color: c.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

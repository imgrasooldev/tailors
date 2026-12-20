import 'package:go_router/go_router.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/routes.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../core/presentation/theme/tailor_theme.dart';
import '../../../../core/presentation/widgets/form_widgets.dart';
import '../../../../core/presentation/widgets/tailor_widgets.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/guide_content.dart';
import 'art_plate.dart';

/// Icon for a lesson category id (content-defined, so unknown ids get a book).
IconData guideCategoryIcon(String id) {
  final key = id.toLowerCase();
  bool has(String s) => key.contains(s);
  if (has('basic') || has('measure')) return Icons.straighten;
  if (has('cut')) return Icons.content_cut;
  if (has('women') || has('ladies')) return Icons.woman_outlined;
  if (has('men') || has('gents')) return Icons.man_outlined;
  if (has('kid') || has('child')) return Icons.child_care_outlined;
  if (has('formal') || has('office') || has('western') || has('suit')) {
    return Icons.business_center_outlined;
  }
  if (has('finish') || has('embroid') || has('detail')) {
    return Icons.auto_awesome_outlined;
  }
  if (has('fabric') || has('cloth')) return Icons.texture;
  if (has('alter') || has('fit')) return Icons.design_services_outlined;
  if (has('business') || has('shop')) return Icons.storefront_outlined;
  if (has('bridal') || has('wedding') || has('festive')) {
    return Icons.celebration_outlined;
  }
  return Icons.menu_book_outlined;
}

String levelLabel(BuildContext context, LessonLevel level) => switch (level) {
  LessonLevel.beginner => context.l10n.guideLevelBeginner,
  LessonLevel.intermediate => context.l10n.guideLevelIntermediate,
  LessonLevel.advanced => context.l10n.guideLevelAdvanced,
};

String audienceLabel(BuildContext context, TrendAudience a) => switch (a) {
  TrendAudience.all => context.l10n.guideAudienceAll,
  TrendAudience.men => context.l10n.guideAudienceMen,
  TrendAudience.women => context.l10n.guideAudienceWomen,
  TrendAudience.kids => context.l10n.guideAudienceKids,
};

IconData audienceIcon(TrendAudience a) => switch (a) {
  TrendAudience.all => Icons.groups_outlined,
  TrendAudience.men => Icons.man_outlined,
  TrendAudience.women => Icons.woman_outlined,
  TrendAudience.kids => Icons.child_care_outlined,
};

String heatLabel(BuildContext context, int heat, {bool classic = false}) =>
    classic
    ? switch (heat) {
        >= 3 => context.l10n.guideClassic3,
        2 => context.l10n.guideClassic2,
        _ => context.l10n.guideClassic1,
      }
    : switch (heat) {
        >= 3 => context.l10n.guideHeat3,
        2 => context.l10n.guideHeat2,
        _ => context.l10n.guideHeat1,
      };

/// Garment keys → names from the shop catalog (unknown keys are skipped).
List<String> garmentNames(BuildContext context, List<String> keys) {
  final shop = context.shop;
  return [
    for (final key in keys)
      if (shop.catalog.garment(key) case final g?)
        g.name.resolve(shop.language),
  ];
}

class LevelPill extends StatelessWidget {
  const new(this.level, {super.key});

  final LessonLevel level;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (bg, fg) = switch (level) {
      LessonLevel.beginner => (p.successContainer, p.success),
      LessonLevel.intermediate => (p.infoContainer, p.info),
      LessonLevel.advanced => (p.warningContainer, p.warning),
    };
    return Pill(
      label: levelLabel(context, level),
      background: bg,
      foreground: fg,
      icon: Icons.signal_cellular_alt,
    );
  }
}

/// 1–3 flames with a label: how hot a trend is.
class HeatFlames extends StatelessWidget {
  const new(
    this.heat, {
    this.showLabel = true,
    this.color,
    this.classic = false,
    super.key,
  });

  final int heat;
  final bool showLabel;
  final Color? color;

  /// Classic designs show popularity as stars, not flames.
  final bool classic;

  @override
  Widget build(BuildContext context) {
    final on =
        color ?? (classic ? const Color(0xFFB7791F) : const Color(0xFFE8590C));
    final off = (color ?? context.colors.onSurfaceVariant).withValues(
      alpha: 0.25,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 3; i++)
          Icon(
            classic ? Icons.star_rounded : Icons.local_fire_department,
            size: 16,
            color: i <= heat ? on : off,
          ),
        if (showLabel) ...[
          const SizedBox(width: Space.xs),
          Text(
            heatLabel(context, heat, classic: classic),
            style: context.text.labelMedium?.copyWith(
              color: color ?? on,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ],
    );
  }
}

/// A row of colour blocks — the trend's palette at a glance.
class SwatchStrip extends StatelessWidget {
  const new(this.colors, {this.height = 10, this.radius = 0, super.key});

  final List<TrendColor> colors;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    if (colors.isEmpty) {
      return SizedBox(
        height: height,
        child: ColoredBox(color: context.colors.primaryContainer),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        height: height,
        child: Row(
          children: [
            for (final c in colors)
              Expanded(child: ColoredBox(color: Color(c.value))),
          ],
        ),
      ),
    );
  }
}

/// Tinted note with an icon (tips, business advice).
class GuideCallout extends StatelessWidget {
  const new({
    required this.text,
    this.icon = Icons.lightbulb_outline,
    this.title,
    this.background,
    this.foreground,
    super.key,
  });

  final String text;
  final String? title;
  final IconData icon;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fg = foreground ?? p.warning;
    final bg = background ?? p.warningContainer.withValues(alpha: 0.6);
    return DecoratedBox(
      decoration: BoxDecoration(color: bg, borderRadius: Corners.mdBorder),
      child: Padding(
        padding: const EdgeInsets.all(Space.sm + Space.xxs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: fg),
            const SizedBox(width: Space.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        title!,
                        style: context.text.labelLarge?.copyWith(color: fg),
                      ),
                    ),
                  Text(
                    text,
                    style: context.text.bodyMedium?.copyWith(
                      height: 1.5,
                      color: context.colors.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Numbered vertical timeline of steps: circle, connecting line, title,
/// body and an optional tip.
class StepTimeline extends StatelessWidget {
  const new(this.steps, {this.images = const [], this.title = '', super.key});

  final List<GuideStep> steps;

  /// Drawing per step (same order; null or missing = none).
  final List<String?> images;

  /// Lesson title, shown in the zoom viewer.
  final String title;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // One gallery per lesson, so the viewer can swipe through its steps.
    final gallery = <ArtImage>[];
    final galleryIndex = <int, int>{};
    for (var i = 0; i < steps.length && i < images.length; i++) {
      final path = images[i];
      if (path == null) continue;
      galleryIndex[i] = gallery.length;
      gallery.add(
        ArtImage(
          path,
          title: steps[i].title.isNotEmpty
              ? '${i + 1}. ${steps[i].title}'
              : title,
          caption: steps[i].imageCaption,
        ),
      );
    }
    return Column(
      children: [
        for (var i = 0; i < steps.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 36,
                  child: Column(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: c.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${i + 1}',
                          style: context.text.labelLarge?.copyWith(
                            color: c.onPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (i < steps.length - 1)
                        Expanded(
                          child: Container(
                            width: 2,
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            color: c.primary.withValues(alpha: 0.2),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: Space.sm + Space.xxs),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: 4,
                      bottom: i < steps.length - 1 ? Space.lg : 0,
                    ),
                    child: _StepBody(
                      step: steps[i],
                      art: galleryIndex[i] == null
                          ? null
                          : ArtPlate(
                              key: Key('step-art-${i + 1}'),
                              image: gallery[galleryIndex[i]!],
                              gallery: gallery,
                              index: galleryIndex[i]!,
                              aspectRatio: 4 / 3,
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _StepBody extends StatelessWidget {
  const new({required this.step, this.art});

  final GuideStep step;
  final Widget? art;

  @override
  Widget build(BuildContext context) {
    // A step with only a body reads as one sentence next to its number.
    final bodyOnly = step.title.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!bodyOnly) ...[
          Text(
            step.title,
            style: context.text.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: Space.xs),
        ],
        if (step.body.isNotEmpty)
          Text(
            step.body,
            style: (bodyOnly ? context.text.bodyLarge : context.text.bodyMedium)
                ?.copyWith(
                  height: 1.55,
                  color: context.colors.onSurface.withValues(
                    alpha: bodyOnly ? 0.92 : 0.85,
                  ),
                ),
          ),
        if (art != null) ...[const SizedBox(height: Space.sm), art!],
        if (step.tip.isNotEmpty) ...[
          const SizedBox(height: Space.sm),
          GuideCallout(text: step.tip),
        ],
      ],
    );
  }
}

/// A FormSection-style card with a bulleted list.
class BulletCard extends StatelessWidget {
  const new({
    required this.title,
    required this.icon,
    required this.items,
    this.tone,
    this.numbered = false,
    super.key,
  });

  final String title;
  final IconData icon;
  final List<String> items;
  final Color? tone;
  final bool numbered;

  @override
  Widget build(BuildContext context) {
    final color = tone ?? context.colors.primary;
    return _GuideCard(
      title: title,
      icon: icon,
      tone: color,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i < items.length - 1 ? Space.sm + Space.xxs : 0,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 22,
                    child: numbered
                        ? Text(
                            '${i + 1}.',
                            style: context.text.bodyMedium?.copyWith(
                              color: color,
                              fontWeight: FontWeight.w800,
                            ),
                          )
                        : Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Align(
                              alignment: AlignmentDirectional.topStart,
                              child: Container(
                                width: 7,
                                height: 7,
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ),
                  ),
                  Expanded(
                    child: Text(
                      items[i],
                      style: context.text.bodyMedium?.copyWith(height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Card with a tinted icon badge header — the guide's section card.
class GuideSectionCard extends StatelessWidget {
  const new({
    required this.title,
    required this.icon,
    required this.child,
    this.subtitle,
    this.tone,
    super.key,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final Widget child;
  final Color? tone;

  @override
  Widget build(BuildContext context) => _GuideCard(
    title: title,
    subtitle: subtitle,
    icon: icon,
    tone: tone ?? context.colors.primary,
    child: child,
  );
}

class _GuideCard extends StatelessWidget {
  const new({
    required this.title,
    required this.icon,
    required this.tone,
    required this.child,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final Color tone;
  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.surfaceContainerLow,
      borderRadius: Corners.lgBorder,
      border: Border.all(
        color: context.colors.outlineVariant.withValues(alpha: 0.5),
      ),
    ),
    child: Padding(
      padding: const EdgeInsets.all(Space.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              FormIconBadge(icon, color: tone, size: 34),
              const SizedBox(width: Space.sm + Space.xxs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: context.text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        style: context.text.bodySmall?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.md),
          child,
        ],
      ),
    ),
  );
}

/// Small grey meta line item: icon + text.
class MetaItem extends StatelessWidget {
  const new(this.icon, this.text, {this.color, super.key});

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final fg = color ?? context.colors.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: fg),
        const SizedBox(width: 4),
        Text(text, style: context.text.labelMedium?.copyWith(color: fg)),
      ],
    );
  }
}

/// Lesson card in lists.
class LessonCard extends StatelessWidget {
  const new({
    required this.lesson,
    required this.done,
    this.saved = false,
    this.cover,
    super.key,
  });

  final GuideLesson lesson;
  final bool done;
  final bool saved;

  /// Asset path of the lesson's cover drawing, if there is one.
  final String? cover;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final p = context.palette;
    return Card(
      child: InkWell(
        onTap: () => context.push(AppRoutes.guideLesson(lesson.id)),
        child: Padding(
          padding: const EdgeInsets.all(Space.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  if (cover case final path?)
                    Container(
                      width: 76,
                      height: 60,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: plateColor,
                        borderRadius: BorderRadius.circular(Corners.sm),
                        border: Border.all(
                          color: c.outlineVariant.withValues(alpha: 0.6),
                        ),
                      ),
                      child: ArtSvg(path),
                    )
                  else
                    FormIconBadge(
                      guideCategoryIcon(lesson.category),
                      size: 46,
                      color: done ? p.success : c.primary,
                    ),
                  if (done)
                    PositionedDirectional(
                      end: -4,
                      bottom: -4,
                      child: Container(
                        decoration: BoxDecoration(
                          color: c.surfaceContainerLow,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check_circle,
                          size: 20,
                          color: p.success,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            lesson.title,
                            style: context.text.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (saved)
                          Padding(
                            padding: const EdgeInsetsDirectional.only(
                              start: Space.xs,
                            ),
                            child: Icon(
                              Icons.bookmark,
                              size: 18,
                              color: c.primary,
                            ),
                          ),
                      ],
                    ),
                    if (lesson.summary.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        lesson.summary,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodyMedium?.copyWith(
                          color: c.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ],
                    const SizedBox(height: Space.sm),
                    Wrap(
                      spacing: Space.sm,
                      runSpacing: Space.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        LevelPill(lesson.level),
                        if (lesson.minutes > 0)
                          MetaItem(
                            Icons.schedule,
                            context.l10n.guideMinutes(lesson.minutes),
                          ),
                        if (lesson.steps.isNotEmpty)
                          MetaItem(
                            Icons.format_list_numbered,
                            context.l10n.guideStepCount(lesson.steps.length),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Trend card in lists: palette strip on top, then the story.
class TrendCard extends StatelessWidget {
  const new({required this.trend, this.saved = false, super.key});

  final GuideTrend trend;
  final bool saved;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final garments = garmentNames(context, trend.garments);
    return Card(
      child: InkWell(
        onTap: () => context.push(AppRoutes.guideTrend(trend.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SwatchStrip(trend.colors, height: 14),
            Padding(
              padding: const EdgeInsets.all(Space.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Wrap(
                          spacing: Space.sm,
                          runSpacing: Space.xs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            HeatFlames(trend.heat, classic: trend.isClassic),
                            if (trend.when.isNotEmpty)
                              MetaItem(Icons.event_outlined, trend.when),
                          ],
                        ),
                      ),
                      if (saved)
                        Icon(Icons.bookmark, size: 18, color: c.primary),
                    ],
                  ),
                  const SizedBox(height: Space.sm),
                  Text(
                    trend.title,
                    style: context.text.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (trend.summary.isNotEmpty) ...[
                    const SizedBox(height: Space.xs),
                    Text(
                      trend.summary,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodyMedium?.copyWith(
                        color: c.onSurfaceVariant,
                        height: 1.45,
                      ),
                    ),
                  ],
                  const SizedBox(height: Space.sm + Space.xxs),
                  Wrap(
                    spacing: Space.sm,
                    runSpacing: Space.xs,
                    children: [
                      Pill(
                        label: audienceLabel(context, trend.audience),
                        icon: audienceIcon(trend.audience),
                        background: c.secondaryContainer,
                        foreground: c.onSecondaryContainer,
                      ),
                      for (final g in garments.take(3))
                        Pill(
                          label: g,
                          background: c.surfaceContainerHighest,
                          foreground: c.onSurfaceVariant,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

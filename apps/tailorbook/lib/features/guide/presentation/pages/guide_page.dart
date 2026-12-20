import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/theme/tailor_theme.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/guide_content.dart';
import '../guide_cubit.dart';
import '../widgets/guide_widgets.dart';
import '../widgets/lookbook.dart';
import 'dictionary_pages.dart';

/// "Learn": stitching lessons, season trends and saved items.
class GuidePage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GuideCubit>().state;
    return Scaffold(
      body: switch (state.status) {
        GuideStatus.loading => const LoadingView(),
        GuideStatus.ready when state.content.isEmpty => Scaffold(
          appBar: AppBar(title: Text(context.l10n.guideTitle)),
          body: EmptyView(
            icon: Icons.menu_book_outlined,
            title: context.l10n.guideUnavailable,
          ),
        ),
        GuideStatus.ready => _Body(state: state),
      },
    );
  }
}

class _Body extends StatelessWidget {
  const new({required this.state});

  final GuideState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<GuideCubit>();
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light,
            child: _Hero(content: state.content),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(Space.md, Space.md, Space.md, 0),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  onChanged: cubit.search,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: context.l10n.guideSearchHint,
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
                Space.gapMd,
                SegmentedButton<GuideTab>(
                  showSelectedIcon: false,
                  style: const ButtonStyle(
                    visualDensity: VisualDensity.compact,
                    padding: WidgetStatePropertyAll(
                      EdgeInsets.symmetric(horizontal: Space.xs),
                    ),
                  ),
                  segments: [
                    for (final (tab, label) in [
                      (GuideTab.lessons, context.l10n.guideTabLessons),
                      (GuideTab.trends, context.l10n.guideTabTrends),
                      (GuideTab.designs, context.l10n.guideTabDesigns),
                      (GuideTab.saved, context.l10n.guideTabSaved),
                    ])
                      ButtonSegment(
                        value: tab,
                        label: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(label, maxLines: 1),
                        ),
                      ),
                  ],
                  selected: {state.tab},
                  onSelectionChanged: (s) => cubit.selectTab(s.first),
                ),
                Space.gapMd,
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.xxl),
          sliver: switch (state.tab) {
            GuideTab.lessons => _LessonsTab(state: state),
            GuideTab.trends => _TrendsTab(state: state),
            GuideTab.designs => _DesignsTab(state: state),
            GuideTab.saved => _SavedTab(state: state),
          },
        ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const new({required this.content});

  final GuideContent content;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l10n = context.l10n;
    final updated = content.updatedAt;
    const onHero = Colors.white;
    final dim = Colors.white.withValues(alpha: 0.78);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [p.heroStart, p.heroEnd],
        ),
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(Corners.lg + Space.sm),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.xs,
            Space.xs,
            Space.md,
            Space.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const BackButton(color: onHero),
                  Text(
                    l10n.guideTitle,
                    style: context.text.titleLarge?.copyWith(
                      color: onHero,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: Space.md - Space.xs,
                  top: Space.sm,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (content.season.title.isNotEmpty)
                      Text(
                        content.season.title,
                        style: context.text.headlineSmall?.copyWith(
                          color: onHero,
                          fontWeight: FontWeight.w800,
                          height: 1.2,
                        ),
                      ),
                    if (content.season.subtitle.isNotEmpty) ...[
                      const SizedBox(height: Space.xs),
                      Text(
                        content.season.subtitle,
                        style: context.text.bodyMedium?.copyWith(
                          color: dim,
                          height: 1.45,
                        ),
                      ),
                    ],
                    const SizedBox(height: Space.md),
                    Wrap(
                      spacing: Space.sm,
                      runSpacing: Space.xs,
                      children: [
                        _HeroChip(
                          icon: Icons.school_outlined,
                          text: l10n.guideLessonsCount(content.lessons.length),
                        ),
                        _HeroChip(
                          icon: Icons.local_fire_department_outlined,
                          text: l10n.guideTrendsCount(
                            content.seasonTrends.length,
                          ),
                        ),
                        if (content.designs.isNotEmpty)
                          _HeroChip(
                            icon: Icons.checkroom_outlined,
                            text: l10n.guideDesignsCount(
                              content.designs.length,
                            ),
                          ),
                        if (updated != null)
                          _HeroChip(
                            icon: Icons.update,
                            text: l10n.guideUpdated(
                              DateFormat.yMMM(
                                Localizations.localeOf(context).toLanguageTag(),
                              ).format(updated),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: Space.sm),
                    Row(
                      children: [
                        Icon(Icons.cloud_off_outlined, size: 14, color: dim),
                        const SizedBox(width: Space.xs),
                        Expanded(
                          child: Text(
                            l10n.guideOffline,
                            style: context.text.bodySmall?.copyWith(color: dim),
                          ),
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

class _HeroChip extends StatelessWidget {
  const new({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(Corners.lg),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.sm + Space.xxs,
        vertical: Space.xs,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: Colors.white),
          const SizedBox(width: Space.xs),
          Text(
            text,
            style: context.text.labelMedium?.copyWith(color: Colors.white),
          ),
        ],
      ),
    ),
  );
}

class _LessonsTab extends StatelessWidget {
  const new({required this.state});

  final GuideState state;

  @override
  Widget build(BuildContext context) {
    final lessons = state.visibleLessons;
    final searching = state.query.trim().isNotEmpty;
    return SliverList.list(
      children: [
        if (searching)
          DictionaryMatches(state: state)
        else
          DictionaryShelf(state: state),
        _ProgressCard(
          done: state.doneCount,
          total: state.content.lessons.length,
        ),
        Space.gapMd,
        _CategoryChips(state: state),
        Space.gapMd,
        if (lessons.isEmpty &&
            !(searching && state.dictionaryMatches.isNotEmpty))
          _NoMatch(
            title: context.l10n.guideEmpty,
            hint: context.l10n.guideEmptyHint,
          )
        else
          for (final lesson in lessons) ...[
            LessonCard(
              lesson: lesson,
              done: state.done.contains(lesson.id),
              saved: state.saved.contains(lesson.id),
              cover: state.coverFor(lesson.id),
            ),
            Space.gapSm,
          ],
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const new({required this.done, required this.total});

  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final p = context.palette;
    final value = total == 0 ? 0.0 : done / total;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Space.md),
        child: Row(
          children: [
            SizedBox(
              width: 56,
              height: 56,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CircularProgressIndicator(
                    value: value,
                    strokeWidth: 6,
                    strokeCap: StrokeCap.round,
                    backgroundColor: c.primary.withValues(alpha: 0.12),
                    color: done == total && total > 0 ? p.success : c.primary,
                  ),
                  Center(
                    child: Text(
                      '${(value * 100).round()}%',
                      style: context.text.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.l10n.guideProgress(done, total),
                    style: context.text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    context.l10n.guideProgressHint,
                    style: context.text.bodySmall?.copyWith(
                      color: c.onSurfaceVariant,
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

class _CategoryChips extends StatelessWidget {
  const new({required this.state});

  final GuideState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<GuideCubit>();
    final categories = state.content.categories;
    if (categories.isEmpty) return const SizedBox.shrink();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ChoiceChip(
            label: Text(context.l10n.guideAllCategories),
            selected: state.category == null,
            onSelected: (_) => cubit.selectCategory(null),
          ),
          for (final cat in categories) ...[
            const SizedBox(width: Space.sm),
            ChoiceChip(
              avatar: Icon(guideCategoryIcon(cat.id), size: 18),
              label: Text(cat.title),
              selected: state.category == cat.id,
              showCheckmark: false,
              onSelected: (_) => cubit.selectCategory(cat.id),
            ),
          ],
        ],
      ),
    );
  }
}

class _TrendsTab extends StatelessWidget {
  const new({required this.state});

  final GuideState state;

  @override
  Widget build(BuildContext context) {
    final trends = state.visibleTrends;
    if (trends.isEmpty) {
      return SliverToBoxAdapter(
        child: _NoMatch(
          title: context.l10n.guideEmpty,
          hint: context.l10n.guideEmptyHint,
        ),
      );
    }
    return LookbookGrid(
      trends: trends,
      flatFor: state.flatFor,
      saved: state.saved,
    );
  }
}

class _DesignsTab extends StatelessWidget {
  const new({required this.state});

  final GuideState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<GuideCubit>();
    final designs = state.visibleDesigns;
    return SliverMainAxisGroup(
      slivers: [
        SliverList.list(
          children: [
            Text(
              context.l10n.guideDesignsHint,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            Space.gapSm,
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: Text(context.l10n.guideAllCategories),
                    selected: state.audience == null,
                    onSelected: (_) => cubit.selectAudience(null),
                  ),
                  for (final a in [
                    TrendAudience.men,
                    TrendAudience.women,
                    TrendAudience.kids,
                  ]) ...[
                    const SizedBox(width: Space.sm),
                    ChoiceChip(
                      avatar: Icon(audienceIcon(a), size: 18),
                      showCheckmark: false,
                      label: Text(audienceLabel(context, a)),
                      selected: state.audience == a,
                      onSelected: (_) => cubit.selectAudience(a),
                    ),
                  ],
                ],
              ),
            ),
            Space.gapMd,
            if (designs.isEmpty)
              _NoMatch(
                title: context.l10n.guideEmpty,
                hint: context.l10n.guideEmptyHint,
              ),
          ],
        ),
        LookbookGrid(
          trends: designs,
          flatFor: state.flatFor,
          saved: state.saved,
        ),
      ],
    );
  }
}

class _SavedTab extends StatelessWidget {
  const new({required this.state});

  final GuideState state;

  @override
  Widget build(BuildContext context) {
    final lessons = state.savedLessons;
    final trends = state.savedTrends;
    if (lessons.isEmpty && trends.isEmpty) {
      return SliverToBoxAdapter(
        child: _NoMatch(
          icon: Icons.bookmark_outline,
          title: context.l10n.guideSavedEmpty,
          hint: context.l10n.guideSavedEmptyHint,
        ),
      );
    }
    return SliverMainAxisGroup(
      slivers: [
        LookbookGrid(
          trends: trends,
          flatFor: state.flatFor,
          saved: state.saved,
        ),
        if (trends.isNotEmpty && lessons.isNotEmpty)
          const SliverToBoxAdapter(child: SizedBox(height: Space.md)),
        SliverList.list(
          children: [
            for (final lesson in lessons) ...[
              LessonCard(
                lesson: lesson,
                done: state.done.contains(lesson.id),
                saved: true,
                cover: state.coverFor(lesson.id),
              ),
              Space.gapSm,
            ],
          ],
        ),
      ],
    );
  }
}

class _NoMatch extends StatelessWidget {
  const new({
    required this.title,
    required this.hint,
    this.icon = Icons.search_off,
  });

  final String title;
  final String hint;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Space.xl),
    child: Column(
      children: [
        Icon(icon, size: 48, color: context.colors.onSurfaceVariant),
        Space.gapSm,
        Text(title, style: context.text.titleMedium),
        const SizedBox(height: Space.xs),
        Text(
          hint,
          textAlign: TextAlign.center,
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}

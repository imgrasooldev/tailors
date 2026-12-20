import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/theme/tailor_theme.dart';
import '../../../../core/presentation/widgets/form_widgets.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/guide_content.dart';
import '../guide_cubit.dart';
import '../widgets/art_plate.dart';

/// Opens a page that reads the same [GuideCubit] as the caller.
void _push(BuildContext context, Widget page) {
  final cubit = context.read<GuideCubit>();
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => BlocProvider.value(value: cubit, child: page),
    ),
  );
}

void openDictionaryGroup(BuildContext context, String groupId) =>
    _push(context, DictionaryGroupPage(groupId: groupId));

void openMeasureChart(BuildContext context, String chartId) =>
    _push(context, MeasureChartPage(chartId: chartId));

/// The group's drawings as a swipeable gallery.
List<ArtImage> groupGallery(GuideState state, DictionaryGroup group) => [
  for (final item in group.items)
    if (state.artFile(item.image) case final path?)
      ArtImage(path, title: item.name, caption: item.note),
];

/// Item sheet: big drawing, name and note, with zoom and "show to customer".
Future<void> showDictionaryItem(
  BuildContext context,
  DictionaryGroup group,
  DictionaryItem item,
) {
  final state = context.read<GuideCubit>().state;
  final gallery = groupGallery(state, group);
  final path = state.artFile(item.image);
  final index = gallery.indexWhere((a) => a.asset == path);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheet) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (path != null)
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 280),
                  child: ArtPlate(
                    image: ArtImage(path, title: item.name),
                    gallery: gallery,
                    index: index < 0 ? 0 : index,
                    aspectRatio: 1,
                    padding: Space.md,
                  ),
                ),
              ),
            Space.gapMd,
            Text(
              item.name,
              style: sheet.text.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              group.title,
              style: sheet.text.labelLarge?.copyWith(
                color: sheet.colors.primary,
              ),
            ),
            if (item.note.isNotEmpty) ...[
              Space.gapSm,
              Text(
                item.note,
                style: sheet.text.bodyLarge?.copyWith(height: 1.55),
              ),
            ],
            Space.gapMd,
            if (gallery.isNotEmpty)
              FilledButton.icon(
                key: const Key('dictionary-present'),
                onPressed: () {
                  Navigator.of(sheet).pop();
                  unawaited(
                    ArtViewer.open(
                      context,
                      gallery,
                      initial: index < 0 ? 0 : index,
                      present: true,
                    ),
                  );
                },
                icon: const Icon(Icons.slideshow_outlined),
                label: Text(context.l10n.guideShowCustomer),
              ),
          ],
        ),
      ),
    ),
  );
}

/// One dictionary group (e.g. necklines) as a grid of named plates.
class DictionaryGroupPage extends StatelessWidget {
  const new({required this.groupId, super.key});

  final String groupId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GuideCubit>().state;
    final group = state.dictionary.group(groupId);
    if (group == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyView(
          icon: Icons.menu_book_outlined,
          title: context.l10n.guideUnavailable,
        ),
      );
    }
    final gallery = groupGallery(state, group);
    return Scaffold(
      appBar: AppBar(
        title: Text(group.title),
        actions: [
          if (gallery.isNotEmpty)
            IconButton(
              tooltip: context.l10n.guideShowCustomer,
              icon: const Icon(Icons.slideshow_outlined),
              onPressed: () => ArtViewer.open(context, gallery, present: true),
            ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          if (group.summary.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                Space.md,
                Space.xs,
                Space.md,
                Space.md,
              ),
              sliver: SliverToBoxAdapter(
                child: Text(
                  group.summary,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              Space.md,
              0,
              Space.md,
              Space.xxl,
            ),
            sliver: SliverGrid.builder(
              itemCount: group.items.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: Space.md,
                crossAxisSpacing: Space.sm + Space.xxs,
                childAspectRatio: 0.82,
              ),
              itemBuilder: (context, i) {
                final item = group.items[i];
                final path = state.artFile(item.image);
                return InkWell(
                  key: Key('dictionary-item-${item.id}'),
                  borderRadius: BorderRadius.circular(Corners.md),
                  onTap: () => showDictionaryItem(context, group, item),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: plateColor,
                            borderRadius: BorderRadius.circular(Corners.md),
                            border: Border.all(
                              color: context.colors.outlineVariant.withValues(
                                alpha: 0.6,
                              ),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(Space.sm),
                            child: path == null
                                ? const Center(child: Icon(Icons.draw_outlined))
                                : ArtSvg(path),
                          ),
                        ),
                      ),
                      const SizedBox(height: Space.xs),
                      Text(
                        item.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: context.text.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// A body figure with numbered tape positions and how to take each one.
class MeasureChartPage extends StatefulWidget {
  const new({required this.chartId, super.key});

  final String chartId;

  @override
  State<MeasureChartPage> createState() => _MeasureChartPageState();
}

class _MeasureChartPageState extends State<MeasureChartPage> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GuideCubit>().state;
    final chart = state.dictionary.chart(widget.chartId);
    final path = chart == null ? null : state.artFile(chart.image);
    if (chart == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyView(
          icon: Icons.straighten,
          title: context.l10n.guideUnavailable,
        ),
      );
    }
    final c = context.colors;
    final p = context.palette;
    return Scaffold(
      appBar: AppBar(title: Text(chart.title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          Space.md,
          Space.xs,
          Space.md,
          Space.xxl,
        ),
        children: [
          if (chart.summary.isNotEmpty) ...[
            Text(
              chart.summary,
              style: context.text.bodyMedium?.copyWith(
                color: c.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            Space.gapMd,
          ],
          if (path != null)
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: ArtPlate(
                  image: ArtImage(
                    path,
                    title: chart.title,
                    caption: [
                      for (final pt in chart.points) '${pt.n}. ${pt.name}',
                    ].join('   '),
                  ),
                  showCaption: false,
                  padding: Space.md,
                ),
              ),
            ),
          Space.gapMd,
          Text(
            context.l10n.guideChartPoints,
            style: context.text.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          Space.gapSm,
          for (final pt in chart.points) ...[
            Material(
              color: _selected == pt.n
                  ? p.warning.withValues(alpha: 0.12)
                  : c.surfaceContainerLow,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Corners.md),
                side: BorderSide(
                  color: _selected == pt.n
                      ? const Color(0xFFB8873B)
                      : c.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
              child: InkWell(
                key: Key('chart-point-${pt.n}'),
                borderRadius: BorderRadius.circular(Corners.md),
                onTap: () =>
                    setState(() => _selected = _selected == pt.n ? null : pt.n),
                child: Padding(
                  padding: const EdgeInsets.all(Space.sm + Space.xxs),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: Color(0xFFB8873B),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${pt.n}',
                          style: context.text.labelLarge?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: Space.sm + Space.xxs),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              pt.name,
                              style: context.text.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            if (pt.how.isNotEmpty &&
                                (_selected == null || _selected == pt.n)) ...[
                              const SizedBox(height: 2),
                              Text(
                                pt.how,
                                maxLines: _selected == pt.n ? null : 2,
                                overflow: _selected == pt.n
                                    ? null
                                    : TextOverflow.ellipsis,
                                style: context.text.bodyMedium?.copyWith(
                                  color: c.onSurfaceVariant,
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Space.gapSm,
          ],
        ],
      ),
    );
  }
}

/// Top of the Lessons tab: dictionary groups and measuring charts.
class DictionaryShelf extends StatelessWidget {
  const new({required this.state, super.key});

  final GuideState state;

  @override
  Widget build(BuildContext context) {
    final dictionary = state.dictionary;
    if (dictionary.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (dictionary.charts.isNotEmpty) ...[
          _ShelfTitle(
            icon: Icons.straighten,
            title: l10n.guideChartsTitle,
            hint: l10n.guideChartsHint,
          ),
          Space.gapSm,
          for (var row = 0; row < dictionary.charts.length; row += 2) ...[
            if (row > 0) const SizedBox(height: Space.sm + Space.xxs),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, chart)
                      in dictionary.charts.skip(row).take(2).indexed) ...[
                    if (i > 0) const SizedBox(width: Space.sm + Space.xxs),
                    Expanded(
                      child: Card(
                        key: Key('chart-${chart.id}'),
                        child: InkWell(
                          onTap: () => openMeasureChart(context, chart.id),
                          child: Padding(
                            padding: const EdgeInsets.all(Space.sm),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 56,
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: plateColor,
                                    borderRadius: BorderRadius.circular(
                                      Corners.sm,
                                    ),
                                  ),
                                  child: switch (state.artFile(chart.image)) {
                                    final path? => ArtSvg(path),
                                    null => const Icon(Icons.accessibility_new),
                                  },
                                ),
                                const SizedBox(width: Space.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        chart.title,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: context.text.titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      Text(
                                        l10n.guidePointsCount(
                                          chart.points.length,
                                        ),
                                        style: context.text.labelSmall
                                            ?.copyWith(
                                              color: c.onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (dictionary.charts.length - row == 1) ...[
                    const SizedBox(width: Space.sm + Space.xxs),
                    const Expanded(child: SizedBox.shrink()),
                  ],
                ],
              ),
            ),
          ],
          Space.gapLg,
        ],
        if (dictionary.groups.isNotEmpty) ...[
          _ShelfTitle(
            icon: Icons.auto_stories_outlined,
            title: l10n.guideDictionaryTitle,
            hint: l10n.guideDictionaryHint,
          ),
          Space.gapSm,
          SizedBox(
            height: 156,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: dictionary.groups.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(width: Space.sm + Space.xxs),
              itemBuilder: (context, i) {
                final group = dictionary.groups[i];
                final preview = state.artFile(group.items.first.image);
                return SizedBox(
                  width: 116,
                  child: Card(
                    key: Key('dictionary-group-${group.id}'),
                    child: InkWell(
                      onTap: () => openDictionaryGroup(context, group.id),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: ColoredBox(
                              color: plateColor,
                              child: Padding(
                                padding: const EdgeInsets.all(Space.sm),
                                child: preview == null
                                    ? const Icon(Icons.draw_outlined)
                                    : ArtSvg(preview),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(
                              Space.sm,
                              Space.xs,
                              Space.sm,
                              Space.sm,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  group.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: context.text.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  l10n.guideItemsCount(group.items.length),
                                  style: context.text.labelSmall?.copyWith(
                                    color: c.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Space.gapLg,
        ],
      ],
    );
  }
}

class _ShelfTitle extends StatelessWidget {
  const new({required this.icon, required this.title, required this.hint});

  final IconData icon;
  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      FormIconBadge(icon, size: 32),
      const SizedBox(width: Space.sm),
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
            Text(
              hint,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

/// Search hits in the dictionary, shown above lesson results.
class DictionaryMatches extends StatelessWidget {
  const new({required this.state, super.key});

  final GuideState state;

  @override
  Widget build(BuildContext context) {
    final matches = state.dictionaryMatches;
    if (matches.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ShelfTitle(
          icon: Icons.auto_stories_outlined,
          title: context.l10n.guideDictionaryTitle,
          hint: context.l10n.guideDictionaryMatches(matches.length),
        ),
        Space.gapSm,
        for (final (group, item) in matches.take(8))
          Card(
            margin: const EdgeInsets.only(bottom: Space.sm),
            child: ListTile(
              key: Key('dictionary-hit-${group.id}-${item.id}'),
              leading: Container(
                width: 48,
                height: 48,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: plateColor,
                  borderRadius: BorderRadius.circular(Corners.sm),
                ),
                child: switch (state.artFile(item.image)) {
                  final path? => ArtSvg(path),
                  null => const Icon(Icons.draw_outlined),
                },
              ),
              title: Text(item.name),
              subtitle: Text(group.title),
              onTap: () => showDictionaryItem(context, group, item),
            ),
          ),
        Space.gapMd,
      ],
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/routes.dart';
import '../../../../core/presentation/theme/tailor_theme.dart';
import '../../../../core/presentation/widgets/form_widgets.dart';
import '../../../../core/presentation/widgets/tailor_widgets.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/guide_content.dart';
import '../guide_cubit.dart';
import '../widgets/art_plate.dart';
import '../widgets/guide_widgets.dart';

/// One stitching lesson: tools, numbered steps, mistakes and pro tips.
class LessonPage extends StatelessWidget {
  const new({required this.lessonId, super.key});

  final String lessonId;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<GuideCubit>().state;
    if (state.status == GuideStatus.loading) {
      return const Scaffold(body: LoadingView());
    }
    final lesson = state.content.lesson(lessonId);
    if (lesson == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyView(
          icon: Icons.menu_book_outlined,
          title: context.l10n.guideNotFound,
        ),
      );
    }
    final cubit = context.read<GuideCubit>();
    final saved = state.saved.contains(lesson.id);
    final done = state.done.contains(lesson.id);
    final next = state.content.nextLesson(lesson.id);
    final p = context.palette;
    final c = context.colors;

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: saved ? context.l10n.guideUnsave : context.l10n.guideSave,
            onPressed: () => cubit.toggleSaved(lesson.id),
            icon: Icon(saved ? Icons.bookmark : Icons.bookmark_outline),
            color: saved ? c.primary : null,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.xl),
        children: [
          _Header(
            lesson: lesson,
            category: state.content.category(lesson.category),
          ),
          if (state.coverFor(lesson.id) case final cover?) ...[
            Space.gapMd,
            ArtPlate(
              key: const Key('lesson-cover'),
              image: ArtImage(
                cover,
                title: lesson.title,
                caption: lesson.coverCaption,
              ),
              aspectRatio: 4 / 3,
              padding: Space.md,
            ),
          ],
          if (lesson.tools.isNotEmpty) ...[
            Space.gapMd,
            GuideSectionCard(
              title: context.l10n.guideTools,
              icon: Icons.handyman_outlined,
              child: Wrap(
                spacing: Space.sm,
                runSpacing: Space.sm,
                children: [
                  for (final tool in lesson.tools)
                    Chip(
                      avatar: Icon(
                        Icons.check_circle_outline,
                        size: 18,
                        color: c.primary,
                      ),
                      label: Text(tool),
                    ),
                ],
              ),
            ),
          ],
          if (lesson.steps.isNotEmpty) ...[
            Space.gapMd,
            GuideSectionCard(
              title: context.l10n.guideStepsTitle,
              subtitle: context.l10n.guideStepCount(lesson.steps.length),
              icon: Icons.format_list_numbered,
              child: StepTimeline(
                lesson.steps,
                title: lesson.title,
                images: [
                  for (var i = 1; i <= lesson.steps.length; i++)
                    state.stepFor(lesson.id, i),
                ],
              ),
            ),
          ],
          if (lesson.mistakes.isNotEmpty) ...[
            Space.gapMd,
            BulletCard(
              title: context.l10n.guideMistakes,
              icon: Icons.report_problem_outlined,
              tone: c.error,
              items: lesson.mistakes,
            ),
          ],
          if (lesson.proTips.isNotEmpty) ...[
            Space.gapMd,
            BulletCard(
              title: context.l10n.guideProTips,
              icon: Icons.workspace_premium_outlined,
              tone: p.success,
              items: lesson.proTips,
            ),
          ],
          if (next != null) ...[
            Space.gapLg,
            Text(
              context.l10n.guideNextLesson,
              style: context.text.titleSmall?.copyWith(
                color: c.onSurfaceVariant,
              ),
            ),
            Space.gapSm,
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: Space.md,
                  vertical: Space.xs,
                ),
                leading: FormIconBadge(guideCategoryIcon(next.category)),
                title: Text(
                  next.title,
                  style: context.text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(levelLabel(context, next.level)),
                trailing: const Icon(Icons.arrow_forward),
                onTap: () =>
                    context.pushReplacement(AppRoutes.guideLesson(next.id)),
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.md,
            Space.sm,
            Space.md,
            Space.md,
          ),
          child: done
              ? FilledButton.tonalIcon(
                  key: const Key('lesson-done'),
                  onPressed: () => cubit.toggleDone(lesson.id),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    backgroundColor: p.successContainer,
                    foregroundColor: p.success,
                  ),
                  icon: const Icon(Icons.check_circle),
                  label: Text(context.l10n.guideDoneUndo),
                )
              : FilledButton.icon(
                  key: const Key('lesson-done'),
                  onPressed: () => cubit.toggleDone(lesson.id),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                  ),
                  icon: const Icon(Icons.check),
                  label: Text(context.l10n.guideMarkDone),
                ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const new({required this.lesson, this.category});

  final GuideLesson lesson;
  final GuideCategory? category;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final garments = garmentNames(context, lesson.garments);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            FormIconBadge(guideCategoryIcon(lesson.category), size: 40),
            const SizedBox(width: Space.sm + Space.xxs),
            if (category != null)
              Expanded(
                child: Text(
                  category!.title,
                  style: context.text.labelLarge?.copyWith(color: c.primary),
                ),
              ),
          ],
        ),
        const SizedBox(height: Space.sm + Space.xxs),
        Text(
          lesson.title,
          style: context.text.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            height: 1.25,
          ),
        ),
        if (lesson.summary.isNotEmpty) ...[
          const SizedBox(height: Space.sm),
          Text(
            lesson.summary,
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
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            LevelPill(lesson.level),
            if (lesson.minutes > 0)
              Pill(
                label: context.l10n.guideMinutes(lesson.minutes),
                icon: Icons.schedule,
                background: c.surfaceContainerHighest,
                foreground: c.onSurfaceVariant,
              ),
            for (final g in garments)
              Pill(
                label: g,
                icon: Icons.checkroom_outlined,
                background: c.secondaryContainer,
                foreground: c.onSecondaryContainer,
              ),
          ],
        ),
      ],
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/entities/order.dart';
import '../../../../core/presentation/labels.dart';
import '../../../../core/presentation/routes.dart';
import '../../../../core/presentation/theme/tailor_theme.dart';
import '../../../../core/presentation/widgets/tab_header.dart';
import '../../../../core/presentation/widgets/tailor_widgets.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/presentation/failure_message.dart';
import '../board/workshop_cubit.dart';
import '../widgets/assign_worker_sheet.dart';
import '../widgets/production_tile.dart';

/// The workshop floor as a board: one column per stage. Tap a piece to move
/// it on, hold and drag it to any column, or use its menu.
class WorkshopPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return MultiBlocListener(
      listeners: [
        BlocListener<WorkshopCubit, WorkshopState>(
          listenWhen: (p, c) => p.moveId != c.moveId && c.lastMove != null,
          listener: (context, state) {
            final move = state.lastMove!;
            final cubit = context.read<WorkshopCubit>();
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(
                    l10n.workshopMoved(
                      move.card.item.garmentName,
                      l10n.stage(move.to),
                    ),
                  ),
                  action: SnackBarAction(
                    label: l10n.actionUndo,
                    onPressed: () => cubit.undo(move),
                  ),
                ),
              );
          },
        ),
        BlocListener<WorkshopCubit, WorkshopState>(
          listenWhen: (p, c) => c.failure != null && p.failure != c.failure,
          listener: (context, state) => context.showMessage(
            state.failure!.localized(l10n),
            isError: true,
          ),
        ),
      ],
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: BlocBuilder<WorkshopCubit, WorkshopState>(
            builder: (context, state) => Column(
              children: [
                TabHeader(
                  title: l10n.workshopTitle,
                  subtitle: state.status == WorkshopStatus.ready
                      ? l10n.workshopSubtitle(state.pieces)
                      : null,
                  actions: [
                    IconButton(
                      tooltip: l10n.workshopKarigars,
                      icon: const Icon(Icons.engineering_outlined),
                      onPressed: () => context.push(AppRoutes.workers),
                    ),
                  ],
                ),
                Expanded(child: _content(context, state)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, WorkshopState state) {
    final l10n = context.l10n;
    return switch (state.status) {
      WorkshopStatus.loading => const LoadingView(),
      WorkshopStatus.failure => ErrorView(
        title: l10n.errorStorage,
        retryLabel: l10n.actionRetry,
        onRetry: context.read<WorkshopCubit>().start,
      ),
      WorkshopStatus.ready when state.cards.isEmpty => EmptyView(
        icon: Icons.view_kanban_outlined,
        title: l10n.workshopEmptyTitle,
        message: l10n.workshopEmptyMessage,
        actionLabel: l10n.workshopNewOrder,
        onAction: () => context.push(AppRoutes.orderNew()),
      ),
      WorkshopStatus.ready => Column(
        children: [
          _Summary(state: state),
          if (state.workers.isNotEmpty) _WorkerFilter(state: state),
          Expanded(child: _Board(state: state)),
        ],
      ),
    };
  }
}

/// "All · Unassigned · Rashid · Bilal…" — one karigar's pieces at a time.
class _WorkerFilter extends StatelessWidget {
  const new({required this.state});

  final WorkshopState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<WorkshopCubit>();
    Widget chip(String label, String? value, {Widget? avatar}) => Padding(
      padding: const EdgeInsetsDirectional.only(end: Space.sm),
      child: ChoiceChip(
        label: Text(label),
        avatar: avatar,
        visualDensity: VisualDensity.compact,
        selected: state.filter == value,
        onSelected: (_) => cubit.selectFilter(value),
      ),
    );
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Space.md),
        children: [
          chip(l10n.workshopFilterAll, null),
          chip(l10n.workshopFilterUnassigned, WorkshopState.unassigned),
          for (final worker in state.activeWorkers)
            chip(
              worker.name.trim().split(RegExp(r'\s+')).first,
              worker.id,
              avatar: CircleAvatar(
                child: Text(
                  worker.initials,
                  style: const TextStyle(fontSize: 9),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Opens the karigar picker for [card] and saves the choice.
Future<void> _assign(BuildContext context, ProductionCard card) async {
  final l10n = context.l10n;
  final cubit = context.read<WorkshopCubit>();
  final state = cubit.state;
  final workers = [
    for (final w in state.workers)
      if (w.isActive || w.id == card.item.workerId) w,
  ];
  final choice = await showAssignWorkerSheet(
    context,
    card: card,
    workers: workers,
    onAddWorker: () => context.push(AppRoutes.workerNew),
  );
  if (choice == null || !context.mounted) return;
  final ok = await cubit.assign(card, choice.workerId, rate: choice.rate);
  if (!ok || !context.mounted) return;
  final piece = card.item.garmentName;
  final name = [
    for (final w in workers)
      if (w.id == choice.workerId) w.name,
  ].firstOrNull;
  context.showMessage(
    name == null
        ? l10n.workshopUnassigned(piece)
        : l10n.workshopAssigned(piece, name),
  );
}

class _Summary extends StatelessWidget {
  const new({required this.state});

  final WorkshopState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    Widget stat(IconData icon, String label, int value, Color color) =>
        Expanded(
          child: Semantics(
            label: '$label: $value',
            excludeSemantics: true,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.sm + Space.xs,
                vertical: Space.sm,
              ),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: Corners.mdBorder,
              ),
              child: Row(
                children: [
                  Icon(icon, color: color, size: 20),
                  Space.gapSm,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$value',
                          style: context.text.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: color,
                          ),
                        ),
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.md,
        Space.xs,
        Space.md,
        Space.sm,
      ),
      child: Row(
        children: [
          stat(
            Icons.checkroom,
            l10n.workshopInWorkshop,
            state.pieces,
            context.colors.primary,
          ),
          Space.gapSm,
          stat(
            Icons.today,
            l10n.workshopDueToday,
            state.dueToday,
            palette.warning,
          ),
          Space.gapSm,
          stat(
            Icons.warning_amber_rounded,
            l10n.workshopOverdue,
            state.overdue,
            context.colors.error,
          ),
        ],
      ),
    );
  }
}

class _Board extends StatefulWidget {
  const new({required this.state});

  final WorkshopState state;

  @override
  State<_Board> createState() => _BoardState();
}

class _BoardState extends State<_Board> {
  PageController? _pages;
  double? _fraction;

  @override
  void dispose() {
    _pages?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      const stages = ProductionStage.board;
      const minColumn = 230.0;
      final columns = [
        for (final stage in stages)
          _StageColumn(stage: stage, state: widget.state),
      ];

      // Wide screens: every column side by side.
      if (constraints.maxWidth >= minColumn * stages.length) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final column in columns)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Space.xs),
                    child: column,
                  ),
                ),
            ],
          ),
        );
      }

      // Phones: one column at a time, snapping, next one peeking in.
      final fraction = (300 / constraints.maxWidth).clamp(0.5, 0.88);
      if (_fraction != fraction) {
        _pages?.dispose();
        _pages = PageController(viewportFraction: fraction);
        _fraction = fraction;
      }
      return PageView(
        controller: _pages,
        padEnds: false,
        children: [
          for (final column in columns)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: Space.md,
                end: Space.xs,
              ),
              child: column,
            ),
        ],
      );
    },
  );
}

class _StageColumn extends StatelessWidget {
  const new({required this.stage, required this.state});

  final ProductionStage stage;
  final WorkshopState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<WorkshopCubit>();
    final cards = state.inStage(stage);
    final accent = stageColor(context, stage);

    return DragTarget<ProductionCard>(
      onWillAcceptWithDetails: (details) => details.data.item.stage != stage,
      onAcceptWithDetails: (details) => cubit.moveTo(details.data, stage),
      builder: (context, candidates, _) {
        final hovering = candidates.isNotEmpty;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          margin: const EdgeInsets.only(bottom: Space.sm),
          decoration: BoxDecoration(
            color: hovering
                ? accent.withValues(alpha: 0.12)
                : context.colors.surfaceContainerLow,
            borderRadius: Corners.lgBorder,
            border: Border.all(
              color: hovering ? accent : context.colors.outlineVariant,
              width: hovering ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Space.md,
                  Space.sm + Space.xs,
                  Space.sm,
                  Space.sm,
                ),
                child: Row(
                  children: [
                    Icon(TailorIcons.stage(stage), size: 18, color: accent),
                    Space.gapSm,
                    Expanded(
                      child: Text(
                        l10n.stage(stage),
                        style: context.text.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Pill(
                      label: '${cards.length}',
                      background: accent.withValues(alpha: 0.14),
                      foreground: accent,
                    ),
                  ],
                ),
              ),
              Container(height: 3, color: accent.withValues(alpha: 0.6)),
              Expanded(
                child: cards.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(Space.lg),
                          child: Text(
                            l10n.workshopColumnEmpty,
                            textAlign: TextAlign.center,
                            style: context.text.bodySmall?.copyWith(
                              color: context.colors.outline,
                            ),
                          ),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(Space.sm),
                        itemCount: cards.length,
                        separatorBuilder: (_, _) => Space.gapSm,
                        itemBuilder: (context, index) {
                          final card = cards[index];
                          return ProductionTile(
                            key: ValueKey(card.item.id),
                            card: card,
                            now: state.now ?? card.dueAt,
                            onAdvance: card.item.stage.next == null
                                ? null
                                : () => cubit.advance(card),
                            onMoveTo: (s) => cubit.moveTo(card, s),
                            onOpenOrder: () =>
                                context.push(AppRoutes.order(card.orderId)),
                            worker: state.workerOf(card),
                            onAssign: () => _assign(context, card).ignore(),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

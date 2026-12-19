import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/entities/worker.dart';
import '../../../../core/presentation/routes.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../core/presentation/theme/tailor_theme.dart';
import '../../../../core/presentation/widgets/tailor_widgets.dart';
import '../../../../l10n/l10n.dart';
import '../widgets/worker_widgets.dart';
import 'workers_cubit.dart';

/// Every karigar, with what the shop owes them right now.
class WorkersPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<WorkersCubit>().state;
    final hasAny = state.accounts.isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.workersTitle)),
      floatingActionButton: hasAny
          ? FloatingActionButton.extended(
              heroTag: 'workers-add',
              onPressed: () => context.push(AppRoutes.workerNew),
              icon: const Icon(Icons.person_add_alt_1_outlined),
              label: Text(l10n.workersAdd),
            )
          : null,
      body: switch (state.status) {
        WorkersStatus.loading => const LoadingView(),
        WorkersStatus.failure => ErrorView(
          title: l10n.errorStorage,
          retryLabel: l10n.actionRetry,
          onRetry: context.read<WorkersCubit>().start,
        ),
        WorkersStatus.ready when !hasAny => EmptyView(
          icon: Icons.engineering_outlined,
          title: l10n.workersEmptyTitle,
          message: l10n.workersEmptyMessage,
          actionLabel: l10n.workersAdd,
          onAction: () => context.push(AppRoutes.workerNew),
        ),
        WorkersStatus.ready => ListView(
          padding: const EdgeInsets.fromLTRB(
            Space.md,
            Space.sm,
            Space.md,
            Space.xxl * 2,
          ),
          children: [
            _TotalCard(state: state),
            Space.gapMd,
            for (final account in state.accounts) ...[
              _WorkerCard(account: account),
              Space.gapSm,
            ],
          ],
        ),
      },
    );
  }
}

class _TotalCard extends StatelessWidget {
  const new({required this.state});

  final WorkersState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final palette = context.palette;
    final total = state.totalPayable;
    return Container(
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [palette.heroStart, palette.heroEnd],
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
        ),
        borderRadius: Corners.lgBorder,
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.workersTotalPayable,
                    style: context.text.labelLarge?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                  Space.gapXs,
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      shop.money(total),
                      style: context.text.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Space.gapXs,
                  Text(
                    [
                      l10n.workersCount(state.accounts.length),
                      if (state.totalAdvance > 0)
                        l10n.workersAdvanceOut(shop.money(state.totalAdvance)),
                    ].join(' · '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.account_balance_wallet_outlined,
              color: Colors.white54,
              size: 40,
            ),
          ],
        ),
      ),
    );
  }
}

class _WorkerCard extends StatelessWidget {
  const new({required this.account});

  final WorkerAccount account;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final worker = account.worker;
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Opacity(
      opacity: worker.isActive ? 1 : 0.6,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push(AppRoutes.worker(worker.id)),
          child: Padding(
            padding: const EdgeInsets.all(Space.sm + Space.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomerAvatar(name: worker.name),
                Space.gapSm,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              worker.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          if (!worker.isActive) ...[
                            Space.gapXs,
                            Text('· ${l10n.workerInactive}', style: muted),
                          ],
                        ],
                      ),
                      if (worker.skill.isNotEmpty)
                        Text(
                          worker.skill,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: muted,
                        ),
                      Space.gapSm,
                      Wrap(
                        spacing: Space.sm,
                        runSpacing: Space.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          BalancePill(account.balance),
                          _Count(
                            icon: Icons.content_cut,
                            label: l10n.workerInHandCount(account.piecesInHand),
                          ),
                          _Count(
                            icon: Icons.check,
                            label: l10n.workerDoneCount(account.piecesDone),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: context.colors.outline),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const new({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 14, color: context.colors.onSurfaceVariant),
      const SizedBox(width: Space.xxs),
      Text(
        label,
        style: context.text.labelMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
    ],
  );
}

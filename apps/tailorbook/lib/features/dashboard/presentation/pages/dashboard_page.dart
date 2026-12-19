import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/routes.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../core/presentation/theme/tailor_theme.dart';
import '../../../../core/presentation/widgets/tailor_widgets.dart';
import '../../../../l10n/l10n.dart';
import '../cubit/dashboard_cubit.dart';
import '../cubit/dashboard_summary.dart';
import '../widgets/dashboard_order_card.dart';
import '../widgets/pipeline_bar.dart';
import '../widgets/weekly_chart.dart';

/// Home tab: the day at a glance.
class DashboardPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<DashboardCubit>().state;

    return Scaffold(
      body: switch (state.status) {
        DashboardStatus.loading => const LoadingView(),
        DashboardStatus.failure => ErrorView(
          title: l10n.errorStorage,
          retryLabel: l10n.actionRetry,
          onRetry: context.read<DashboardCubit>().start,
        ),
        DashboardStatus.ready => _DashboardBody(state: state),
      },
      floatingActionButton: state.status == DashboardStatus.ready
          ? FloatingActionButton.extended(
              heroTag: 'dashboard-new-order',
              onPressed: () => context.push(AppRoutes.orderNew()),
              icon: const Icon(Icons.add),
              label: Text(l10n.dashboardNewOrder),
            )
          : null,
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const new({required this.state});

  final DashboardState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final summary = state.summary;
    final now = state.now ?? DateTime.now().toUtc();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _Hero(now: now)),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            Space.md,
            Space.md,
            Space.md,
            Space.xxl * 2,
          ),
          sliver: SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _QuickActions(),
                    if (state.isFirstRun) ...[
                      Space.gapMd,
                      const _FirstRunCard(),
                    ],
                    SectionHeader(l10n.dashboardAtAGlance),
                    _KpiGrid(summary: summary),
                    SectionHeader(
                      l10n.dashboardDueSoon,
                      action: l10n.actionSeeAll,
                      onAction: () => context.go(AppRoutes.orders),
                    ),
                    if (summary.dueSoon.isEmpty)
                      _CalmCard(text: l10n.dashboardNothingDue)
                    else
                      for (final order in summary.dueSoon.take(6)) ...[
                        DashboardOrderCard(order: order, now: now),
                        Space.gapSm,
                      ],
                    if (summary.overdueOrders.isNotEmpty) ...[
                      SectionHeader(l10n.dashboardOverdueTitle),
                      for (final order in summary.overdueOrders.take(6)) ...[
                        DashboardOrderCard(order: order, now: now),
                        Space.gapSm,
                      ],
                    ],
                    SectionHeader(
                      l10n.dashboardPipelineTitle,
                      action: l10n.navWorkshop,
                      onAction: () => context.go(AppRoutes.workshop),
                    ),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(Space.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.commonPieces(summary.piecesInWorkshop),
                              style: context.text.titleMedium,
                            ),
                            Space.gapMd,
                            PipelineBar(pipeline: summary.pipeline),
                          ],
                        ),
                      ),
                    ),
                    SectionHeader(l10n.dashboardWeekTitle),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(Space.md),
                        child: WeeklyChart(
                          values: summary.weeklyBookings,
                          start:
                              summary.weekStart ??
                              DateTime.now().subtract(const Duration(days: 6)),
                          semanticLabel: l10n.dashboardWeekSemantics(
                            summary.weeklyBookings.fold(0, (a, b) => a + b),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Gradient header: greeting, shop name and today's date.
class _Hero extends StatelessWidget {
  const new({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final palette = context.palette;
    final hour = now.toLocal().hour;
    final greeting = hour < 12
        ? l10n.dashboardGoodMorning
        : hour < 17
        ? l10n.dashboardGoodAfternoon
        : l10n.dashboardGoodEvening;
    final name = shop.profile.name.isEmpty ? l10n.appTitle : shop.profile.name;
    const onHero = Colors.white;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [palette.heroStart, palette.heroEnd],
        ),
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(Corners.lg + Space.sm),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            PositionedDirectional(
              end: -Space.xl,
              top: -Space.md,
              child: Icon(
                Icons.content_cut,
                size: 150,
                color: onHero.withValues(alpha: 0.06),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.lg,
                Space.lg,
                Space.lg,
                Space.lg + Space.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          greeting,
                          style: context.text.titleMedium?.copyWith(
                            color: onHero.withValues(alpha: 0.8),
                          ),
                        ),
                      ),
                      Pill(
                        icon: Icons.cloud_off_outlined,
                        label: l10n.dashboardOfflineBadge,
                        background: onHero.withValues(alpha: 0.14),
                        foreground: onHero,
                      ),
                    ],
                  ),
                  Space.gapXs,
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.headlineMedium?.copyWith(color: onHero),
                  ),
                  Space.gapSm,
                  Text(
                    DateFormat.yMMMMEEEEd(shop.language).format(now.toLocal()),
                    style: context.text.bodyMedium?.copyWith(
                      color: onHero.withValues(alpha: 0.75),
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

class _QuickActions extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final actions = [
      (
        Icons.post_add,
        l10n.dashboardNewOrder,
        () => context.push(AppRoutes.orderNew()),
      ),
      (
        Icons.person_add_alt_1_outlined,
        l10n.dashboardNewCustomer,
        () => context.push(AppRoutes.customerNew),
      ),
      (
        Icons.straighten,
        l10n.dashboardMeasure,
        () => context.go(AppRoutes.customers),
      ),
      (
        Icons.view_kanban_outlined,
        l10n.navWorkshop,
        () => context.go(AppRoutes.workshop),
      ),
    ];
    return Row(
      children: [
        for (final (icon, label, onTap) in actions)
          Expanded(
            child: _QuickAction(icon: icon, label: label, onTap: onTap),
          ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const new({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: Corners.mdBorder,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.sm),
        child: Column(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: context.colors.primaryContainer,
                borderRadius: Corners.lgBorder,
              ),
              child: Padding(
                padding: const EdgeInsets.all(Space.md - Space.xxs),
                child: Icon(icon, color: context.colors.onPrimaryContainer),
              ),
            ),
            Space.gapSm,
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelMedium,
            ),
          ],
        ),
      ),
    ),
  );
}

class _KpiGrid extends StatelessWidget {
  const new({required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final palette = context.palette;
    final colors = context.colors;
    void toOrders() => context.go(AppRoutes.orders);

    final tiles = [
      KpiTile(
        icon: Icons.receipt_long_outlined,
        label: l10n.dashboardActiveOrders,
        value: '${summary.activeOrders}',
        onTap: toOrders,
      ),
      KpiTile(
        icon: Icons.today_outlined,
        label: l10n.dashboardDueToday,
        value: '${summary.dueToday}',
        tone: palette.warning,
        onTap: toOrders,
      ),
      KpiTile(
        icon: Icons.warning_amber_rounded,
        label: l10n.dashboardOverdue,
        value: '${summary.overdue}',
        tone: colors.error,
        onTap: toOrders,
      ),
      KpiTile(
        icon: Icons.inventory_outlined,
        label: l10n.dashboardReady,
        value: '${summary.readyForPickup}',
        tone: palette.success,
        onTap: toOrders,
      ),
      KpiTile(
        icon: Icons.trending_up,
        label: l10n.dashboardMonthRevenue,
        value: shop.money(summary.monthRevenue),
        tone: palette.info,
        onTap: () => context.push(AppRoutes.reports),
      ),
      KpiTile(
        icon: Icons.account_balance_wallet_outlined,
        label: l10n.dashboardOutstanding,
        value: shop.money(summary.outstanding),
        tone: colors.tertiary,
        onTap: () => context.push(AppRoutes.reports),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 720
            ? 3
            : constraints.maxWidth >= 300
            ? 2
            : 1;
        final width =
            (constraints.maxWidth - Space.sm * (columns - 1)) / columns;
        return Wrap(
          spacing: Space.sm,
          runSpacing: Space.sm,
          children: [
            for (final tile in tiles) SizedBox(width: width, child: tile),
          ],
        );
      },
    );
  }
}

class _CalmCard extends StatelessWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(Space.md),
      child: Row(
        children: [
          Icon(Icons.wb_sunny_outlined, color: context.palette.success),
          const SizedBox(width: Space.sm + Space.xs),
          Expanded(child: Text(text, style: context.text.bodyMedium)),
        ],
      ),
    ),
  );
}

/// Shown until the first customer is added: three steps to get going.
class _FirstRunCard extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final steps = [
      (Icons.person_add_alt_1_outlined, l10n.dashboardStepCustomer),
      (Icons.straighten, l10n.dashboardStepMeasure),
      (Icons.receipt_long_outlined, l10n.dashboardStepOrder),
    ];
    return Card(
      color: colors.tertiaryContainer.withValues(alpha: 0.55),
      child: Padding(
        padding: const EdgeInsets.all(Space.md + Space.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.dashboardFirstRunTitle, style: context.text.titleLarge),
            Space.gapSm,
            Text(l10n.dashboardFirstRunBody, style: context.text.bodyMedium),
            Space.gapMd,
            for (final (index, (icon, label)) in steps.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: Space.sm),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: colors.tertiary,
                      foregroundColor: colors.onTertiary,
                      child: Text(
                        '${index + 1}',
                        style: context.text.labelMedium?.copyWith(
                          color: colors.onTertiary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: Space.sm + Space.xs),
                    Icon(icon, size: 20, color: colors.onTertiaryContainer),
                    const SizedBox(width: Space.sm),
                    Expanded(child: Text(label)),
                  ],
                ),
              ),
            Space.gapSm,
            AppButton(
              label: l10n.dashboardFirstRunAction,
              icon: Icons.person_add_alt_1,
              expand: true,
              onPressed: () => context.push(AppRoutes.customerNew),
            ),
          ],
        ),
      ),
    );
  }
}

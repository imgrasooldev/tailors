import 'package:flutter/services.dart';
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
import '../widgets/guide_teaser_card.dart';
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
        SliverToBoxAdapter(
          // The hero is dark navy in both themes: white status bar icons.
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light,
            child: _Hero(now: now),
          ),
        ),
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
                    if (state.showBackupReminder) ...[
                      Space.gapMd,
                      _BackupReminder(days: state.daysSinceBackup),
                    ],
                    SectionHeader(l10n.dashboardAtAGlance),
                    _StatusStrip(summary: summary),
                    Space.gapSm,
                    _MoneyCard(summary: summary),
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
                    Space.gapMd,
                    const GuideTeaserCard(),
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
        Icons.calendar_month_outlined,
        l10n.dashboardCalendar,
        () => context.push(AppRoutes.deliveryCalendar),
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

/// Four tappable counters; each opens the orders list on that chip.
class _StatusStrip extends StatelessWidget {
  const new({required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final colors = context.colors;
    final tiles = [
      (
        'dueToday',
        Icons.today_outlined,
        summary.dueToday,
        l10n.dashboardDueToday,
        palette.warning,
        null,
      ),
      (
        'overdue',
        Icons.warning_amber_rounded,
        summary.overdue,
        l10n.dashboardOverdue,
        colors.error,
        null,
      ),
      (
        'ready',
        Icons.inventory_2_outlined,
        summary.readyForPickup,
        l10n.dashboardReady,
        palette.success,
        summary.oldestWaitingDays > 0
            ? l10n.dashboardOldestWaiting(summary.oldestWaitingDays)
            : null,
      ),
      (
        'active',
        Icons.receipt_long_outlined,
        summary.activeOrders,
        l10n.dashboardActiveOrders,
        colors.primary,
        null,
      ),
    ];
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, (filter, icon, count, label, tone, note))
              in tiles.indexed) ...[
            if (index > 0) Space.gapSm,
            Expanded(
              child: StatusCounter(
                key: Key('status-$filter'),
                icon: icon,
                count: count,
                label: label,
                tone: tone,
                note: note,
                onTap: () => context.go(AppRoutes.ordersFiltered(filter)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A small counter tile: number in the accent colour, label below.
@visibleForTesting
class StatusCounter extends StatelessWidget {
  const new({
    required this.icon,
    required this.count,
    required this.label,
    required this.tone,
    required this.onTap,
    this.note,
    super.key,
  });

  final IconData icon;
  final int count;
  final String label;
  final Color tone;
  final VoidCallback onTap;

  /// A small extra line under the label, e.g. "oldest 9d".
  final String? note;

  @override
  Widget build(BuildContext context) {
    final active = count > 0;
    final accent = active ? tone : context.colors.onSurfaceVariant;
    return Semantics(
      button: true,
      label: [label, '$count', ?note].join(': '),
      excludeSemantics: true,
      child: Card(
        color: active
            ? tone.withValues(alpha: 0.1)
            : context.colors.surfaceContainerLow,
        child: InkWell(
          onTap: onTap,
          borderRadius: Corners.mdBorder,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.sm + Space.xs,
              Space.sm + Space.xs,
              Space.sm,
              Space.sm + Space.xs,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '$count',
                        style: context.text.headlineSmall?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Icon(icon, size: 18, color: accent),
                  ],
                ),
                Space.gapXs,
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.labelMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                    height: 1.2,
                  ),
                ),
                if (note case final note?)
                  Text(
                    note,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.labelSmall?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// This month's takings next to what customers still owe.
class _MoneyCard extends StatelessWidget {
  const new({required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final palette = context.palette;
    Widget half(IconData icon, String label, int amount, Color tone) =>
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 16, color: tone),
                  const SizedBox(width: Space.xs),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.labelMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              Space.gapXs,
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  shop.money(amount),
                  style: context.text.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        );
    return Card(
      child: InkWell(
        key: const Key('money-card'),
        onTap: () => context.push(AppRoutes.reports),
        borderRadius: Corners.mdBorder,
        child: Padding(
          padding: const EdgeInsets.all(Space.md),
          child: IntrinsicHeight(
            child: Row(
              children: [
                half(
                  Icons.trending_up,
                  l10n.dashboardMonthRevenue,
                  summary.monthRevenue,
                  palette.success,
                ),
                const VerticalDivider(width: Space.lg),
                half(
                  Icons.account_balance_wallet_outlined,
                  l10n.dashboardOutstanding,
                  summary.outstanding,
                  palette.warning,
                ),
                Icon(
                  Icons.chevron_right,
                  color: context.colors.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The phone is the only copy of the shop's data: nudge for a backup.
class _BackupReminder extends StatelessWidget {
  const new({required this.days});

  /// Days since the last backup; `null` = never.
  final int? days;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tone = context.palette.warning;
    return Card(
      key: const Key('backup-reminder'),
      color: tone.withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          Space.md,
          Space.sm + Space.xs,
          Space.xs,
          Space.sm,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: Space.xxs),
              child: Icon(Icons.backup_outlined, color: tone),
            ),
            const SizedBox(width: Space.sm + Space.xs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.dashboardBackupTitle,
                    style: context.text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Space.gapXs,
                  Text(
                    days == null
                        ? l10n.dashboardBackupNever
                        : l10n.dashboardBackupDays(days!),
                    style: context.text.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: () => context.go(AppRoutes.more),
                      icon: const Icon(Icons.arrow_forward, size: 18),
                      label: Text(l10n.dashboardBackupAction),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: l10n.actionClose,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.close, size: 20),
              onPressed: context.read<DashboardCubit>().dismissBackupReminder,
            ),
          ],
        ),
      ),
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

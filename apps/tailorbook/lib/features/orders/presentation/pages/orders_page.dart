import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/routes.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/presentation/failure_message.dart';
import '../list/orders_cubit.dart';
import '../list/orders_state.dart';
import '../widgets/order_actions.dart';
import '../widgets/pickup_reminders_sheet.dart';

/// The orders tab.
class OrdersPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<OrdersCubit, OrdersState>(
      listenWhen: (p, c) => c.failure != null && p.failure != c.failure,
      listener: (context, state) =>
          context.showMessage(state.failure!.localized(l10n), isError: true),
      child: Scaffold(
        floatingActionButton: FloatingActionButton.extended(
          heroTag: 'orders-fab',
          onPressed: () => context.push(AppRoutes.orderNew()),
          icon: const Icon(Icons.add),
          label: Text(l10n.orderNew),
        ),
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxContentWidth),
              child: Column(
                children: [
                  const _Header(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Space.md),
                    child: SearchBar(
                      hintText: l10n.ordersSearchHint,
                      leading: const Icon(Icons.search),
                      elevation: const WidgetStatePropertyAll(0),
                      onChanged: context.read<OrdersCubit>().search,
                    ),
                  ),
                  const _FilterChips(),
                  const Expanded(child: _OrdersBody()),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Big title like the Customers tab, with what is open and owed.
class _Header extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final (ready, open, owed) = context.select<OrdersCubit, (bool, int, int)>(
      (c) => (
        c.state.status == OrdersStatus.ready,
        c.state.openCount,
        c.state.toCollect,
      ),
    );
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        Space.md,
        Space.md,
        Space.xs,
        Space.md,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.ordersTitle, style: context.text.headlineMedium),
                if (ready)
                  Text(
                    owed > 0
                        ? l10n.ordersSummaryCollect(open, shop.money(owed))
                        : l10n.ordersSummary(open),
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          IconButton.filledTonal(
            key: const Key('orders-calendar'),
            tooltip: l10n.ordersCalendarTooltip,
            onPressed: () => context.push(AppRoutes.deliveryCalendar),
            icon: const Icon(Icons.calendar_month_outlined),
          ),
        ],
      ),
    );
  }
}

class _FilterChips extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selected = context.select<OrdersCubit, OrdersFilter>(
      (c) => c.state.filter,
    );
    final counts = context.select<OrdersCubit, Map<OrdersFilter, int>>(
      (c) => c.state.counts,
    );
    String label(OrdersFilter f) => switch (f) {
      OrdersFilter.active => l10n.ordersFilterActive,
      OrdersFilter.dueToday => l10n.ordersFilterDueToday,
      OrdersFilter.ready => l10n.ordersFilterReady,
      OrdersFilter.overdue => l10n.ordersFilterOverdue,
      OrdersFilter.delivered => l10n.ordersFilterDelivered,
      OrdersFilter.cancelled => l10n.ordersFilterCancelled,
      OrdersFilter.all => l10n.ordersFilterAll,
    };
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: Space.md,
          vertical: Space.sm,
        ),
        children: [
          for (final f in OrdersFilter.values) ...[
            ChoiceChip(
              key: Key('orders-chip-${f.name}'),
              label: Text(switch (counts[f]) {
                // "All" and closed lists grow forever: no count.
                final n? when f != OrdersFilter.all => '${label(f)}  $n',
                _ => label(f),
              }),
              selected: f == selected,
              onSelected: (_) => context.read<OrdersCubit>().filter(f),
            ),
            Space.gapSm,
          ],
        ],
      ),
    );
  }
}

class _OrdersBody extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<OrdersCubit>().state;
    final Widget child = switch (state) {
      OrdersState(status: OrdersStatus.loading) => const LoadingView(),
      OrdersState(status: OrdersStatus.failure) => ErrorView(
        title: l10n.errorStorage,
        retryLabel: l10n.actionRetry,
        onRetry: context.read<OrdersCubit>().start,
      ),
      OrdersState(isEmpty: true, isFiltered: true) => EmptyView(
        icon: Icons.filter_alt_off_outlined,
        title: l10n.ordersNoResults,
      ),
      OrdersState(isEmpty: true) => EmptyView(
        icon: Icons.receipt_long_outlined,
        title: l10n.ordersEmptyTitle,
        message: l10n.ordersEmptyMessage,
        actionLabel: l10n.orderNew,
        onAction: () => context.push(AppRoutes.orderNew()),
      ),
      OrdersState(:final orders, :final now, :final waiting, :final filter) =>
        ListView.separated(
          key: ValueKey(filter),
          padding: const EdgeInsets.fromLTRB(
            Space.md,
            Space.xs,
            Space.md,
            Space.xxl * 2,
          ),
          itemCount: orders.length + (_showBanner(state) ? 1 : 0),
          separatorBuilder: (_, _) => Space.gapSm,
          itemBuilder: (context, position) {
            var index = position;
            if (_showBanner(state)) {
              if (index == 0) {
                return WaitingBanner(
                  waiting: waiting,
                  now: now ?? waiting.first.bookedAt,
                  minDays: waitingReminderDays,
                );
              }
              index--;
            }
            final order = orders[index];
            return SwipeableOrderCard(
              key: ValueKey(order.id),
              order: order,
              now: now ?? order.bookedAt,
              onTap: () => context.push(AppRoutes.order(order.id)),
              onAdvance: context.read<OrdersCubit>().advance,
              onUndo: context.read<OrdersCubit>().undo,
            );
          },
        ),
    };
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: child,
    );
  }

  /// The reminder card sits above the "Ready" list when anything waits.
  static bool _showBanner(OrdersState s) =>
      s.filter == OrdersFilter.ready && s.waiting.isNotEmpty;
}

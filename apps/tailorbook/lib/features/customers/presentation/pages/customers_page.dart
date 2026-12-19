import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/routes.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/presentation/failure_message.dart';
import '../list/customers_cubit.dart';
import '../widgets/customer_card.dart';

/// Customers tab: the digital version of the tailor's diary index.
class CustomersPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<CustomersCubit, CustomersState>(
      listenWhen: (p, c) => c.failure != null && p.failure != c.failure,
      listener: (context, state) =>
          context.showMessage(state.failure!.localized(l10n), isError: true),
      child: Scaffold(
        floatingActionButton: FloatingActionButton.extended(
          heroTag: 'customers-fab',
          onPressed: () => context.push(AppRoutes.customerNew),
          icon: const Icon(Icons.person_add_alt_1),
          label: Text(l10n.customerNew),
        ),
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxContentWidth),
              child: const CustomScrollView(
                slivers: [_Header(), _Filters(), _Body()],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final count = context.select<CustomersCubit, int?>(
      (c) => c.state.status == CustomersStatus.ready && !c.state.isFiltering
          ? c.state.items.length
          : null,
    );
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          Space.md,
          Space.md,
          Space.md,
          Space.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.customersTitle, style: context.text.headlineMedium),
            if (count != null)
              Text(
                l10n.customersCount(count),
                style: context.text.bodyMedium?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            Space.gapMd,
            SearchBar(
              hintText: l10n.customersSearchHint,
              leading: const Icon(Icons.search),
              elevation: const WidgetStatePropertyAll(0),
              backgroundColor: WidgetStatePropertyAll(
                context.colors.surfaceContainerHigh,
              ),
              onChanged: context.read<CustomersCubit>().search,
            ),
          ],
        ),
      ),
    );
  }
}

class _Filters extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final filter = context.select<CustomersCubit, CustomerFilter>(
      (c) => c.state.filter,
    );
    final cubit = context.read<CustomersCubit>();
    Widget chip(CustomerFilter f, String label, IconData icon) => Padding(
      padding: const EdgeInsetsDirectional.only(end: Space.sm),
      child: FilterChip(
        avatar: Icon(icon, size: 18),
        label: Text(label),
        selected: filter == f,
        showCheckmark: false,
        onSelected: (_) => cubit.setFilter(f),
      ),
    );
    return SliverToBoxAdapter(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: Space.md,
          vertical: Space.xs,
        ),
        child: Row(
          children: [
            chip(
              CustomerFilter.all,
              l10n.customersFilterAll,
              Icons.people_outline,
            ),
            chip(
              CustomerFilter.vip,
              l10n.customersFilterVip,
              Icons.star_outline,
            ),
            chip(
              CustomerFilter.withBalance,
              l10n.customersFilterBalance,
              Icons.account_balance_wallet_outlined,
            ),
          ],
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<CustomersCubit>().state;
    return switch (state) {
      CustomersState(status: CustomersStatus.loading) =>
        const SliverFillRemaining(hasScrollBody: false, child: LoadingView()),
      CustomersState(status: CustomersStatus.failure) => SliverFillRemaining(
        hasScrollBody: false,
        child: ErrorView(
          title: l10n.errorStorage,
          retryLabel: l10n.actionRetry,
          onRetry: context.read<CustomersCubit>().start,
        ),
      ),
      CustomersState(isEmpty: true, isFiltering: true) => SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyView(
          icon: Icons.search_off,
          title: l10n.customersNoResults,
        ),
      ),
      CustomersState(isEmpty: true) => SliverFillRemaining(
        hasScrollBody: false,
        child: EmptyView(
          icon: Icons.people_alt_outlined,
          title: l10n.customersEmptyTitle,
          message: l10n.customersEmptyMessage,
          actionLabel: l10n.customerNew,
          onAction: () => context.push(AppRoutes.customerNew),
        ),
      ),
      CustomersState(:final items) => SliverPadding(
        padding: const EdgeInsets.fromLTRB(
          Space.md,
          Space.sm,
          Space.md,
          Space.xxl * 2,
        ),
        sliver: SliverList.separated(
          itemCount: items.length,
          separatorBuilder: (_, _) => Space.gapSm,
          itemBuilder: (context, index) {
            final item = items[index];
            return CustomerCard(
              key: ValueKey(item.customer.id),
              item: item,
              onTap: () => context.push(AppRoutes.customer(item.customer.id)),
            );
          },
        ),
      ),
    };
  }
}

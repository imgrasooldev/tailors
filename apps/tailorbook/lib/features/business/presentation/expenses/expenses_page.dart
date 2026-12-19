import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/entities/payment.dart';
import '../../../../core/presentation/labels.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/presentation/failure_message.dart';
import 'expense_sheet.dart';
import 'expenses_cubit.dart';

class ExpensesPage extends StatelessWidget {
  const new({super.key});

  Future<void> _edit(BuildContext context, {Expense? expense}) async {
    final cubit = context.read<ExpensesCubit>();
    final month = cubit.state.month;
    final now = DateTime.now();
    final defaultDate = month.year == now.year && month.month == now.month
        ? now
        : month;
    final draft = await showExpenseSheet(
      context,
      defaultDate: defaultDate,
      expense: expense,
    );
    if (draft != null) await cubit.save(draft);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<ExpensesCubit>().state;
    final cubit = context.read<ExpensesCubit>();
    final shop = context.shop;

    return BlocListener<ExpensesCubit, ExpensesState>(
      listenWhen: (a, b) =>
          (b.failure != null && a.failure != b.failure) ||
          a.lastSaved != b.lastSaved,
      listener: (context, s) => s.failure != null
          ? context.showMessage(s.failure!.localized(l10n), isError: true)
          : context.showMessage(l10n.expenseSaved),
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.expensesTitle)),
        floatingActionButton: FloatingActionButton.extended(
          heroTag: 'expense-new',
          onPressed: () => _edit(context),
          icon: const Icon(Icons.add),
          label: Text(l10n.expenseNew),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxContentWidth),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                Space.md,
                Space.sm,
                Space.md,
                Space.xxl * 2,
              ),
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: l10n.expensePreviousMonth,
                      onPressed: cubit.previousMonth,
                      icon: const Icon(Icons.chevron_left),
                    ),
                    Expanded(
                      child: Text(
                        DateFormat.yMMMM(shop.language).format(state.month),
                        textAlign: TextAlign.center,
                        style: context.text.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.expenseNextMonth,
                      onPressed: cubit.nextMonth,
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
                Space.gapSm,
                _TotalCard(state: state),
                Space.gapMd,
                if (state.status == ExpensesStatus.loading)
                  const Padding(
                    padding: EdgeInsets.all(Space.xl),
                    child: LoadingView(),
                  )
                else if (state.expenses.isEmpty)
                  EmptyView(
                    icon: Icons.receipt_long_outlined,
                    title: l10n.expensesEmpty,
                    message: l10n.expensesEmptyHint,
                  )
                else
                  for (final e in state.expenses) ...[
                    Dismissible(
                      key: ValueKey(e.id),
                      direction: DismissDirection.endToStart,
                      background: DecoratedBox(
                        decoration: BoxDecoration(
                          color: context.colors.errorContainer,
                          borderRadius: Corners.lgBorder,
                        ),
                        child: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: Padding(
                            padding: const EdgeInsets.all(Space.md),
                            child: Icon(
                              Icons.delete_outline,
                              color: context.colors.onErrorContainer,
                            ),
                          ),
                        ),
                      ),
                      confirmDismiss: (_) => confirm(
                        context,
                        title: l10n.expenseDeleteTitle,
                        confirmLabel: l10n.actionDelete,
                        cancelLabel: l10n.actionCancel,
                        isDestructive: true,
                      ),
                      onDismissed: (_) => cubit.delete(e),
                      child: Card(
                        child: ListTile(
                          onTap: () => _edit(context, expense: e),
                          leading: CircleAvatar(
                            backgroundColor: context.colors.secondaryContainer,
                            foregroundColor:
                                context.colors.onSecondaryContainer,
                            child: Icon(
                              TailorIcons.expense(e.category),
                              size: 20,
                            ),
                          ),
                          title: Text(l10n.expense(e.category)),
                          subtitle: Text(
                            [
                              shop.date(e.spentAt),
                              e.note,
                            ].where((s) => s.isNotEmpty).join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Text(
                            shop.money(e.amount),
                            style: context.text.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Space.gapSm,
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  const new({required this.state});

  final ExpensesState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final total = state.total;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Space.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.expensesMonthTotal,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            Text(shop.money(total), style: context.text.headlineMedium),
            if (state.byCategory.isNotEmpty) Space.gapMd,
            for (final (category, amount) in state.byCategory.take(5)) ...[
              Row(
                children: [
                  Icon(TailorIcons.expense(category), size: 16),
                  const SizedBox(width: Space.sm),
                  Expanded(child: Text(l10n.expense(category))),
                  Text(shop.money(amount), style: context.text.labelLarge),
                ],
              ),
              Space.gapXs,
              ClipRRect(
                borderRadius: Corners.smBorder,
                child: LinearProgressIndicator(
                  value: total == 0 ? 0 : amount / total,
                  minHeight: 6,
                ),
              ),
              Space.gapSm,
            ],
          ],
        ),
      ),
    );
  }
}

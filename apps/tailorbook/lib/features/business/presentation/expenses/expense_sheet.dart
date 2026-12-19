import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/entities/payment.dart';
import '../../../../core/presentation/labels.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../core/presentation/widgets/form_widgets.dart';
import '../../../../l10n/l10n.dart';

/// Add or edit one expense. Returns the draft, or null when dismissed.
Future<ExpenseDraft?> showExpenseSheet(
  BuildContext context, {
  required DateTime defaultDate,
  Expense? expense,
}) => showModalBottomSheet<ExpenseDraft>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: _ExpenseForm(expense: expense, defaultDate: defaultDate),
  ),
);

class _ExpenseForm extends StatefulWidget {
  const new({required this.defaultDate, this.expense});

  final Expense? expense;
  final DateTime defaultDate;

  @override
  State<_ExpenseForm> createState() => _ExpenseFormState();
}

class _ExpenseFormState extends State<_ExpenseForm> {
  late ExpenseCategory _category =
      widget.expense?.category ?? ExpenseCategory.materials;
  late DateTime _date = widget.expense?.spentAt.toLocal() ?? widget.defaultDate;
  final _amount = TextEditingController();
  late final _note = TextEditingController(text: widget.expense?.note ?? '');
  bool _ready = false;
  bool _showError = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_ready) {
      _amount.text = context.shopNow.moneyFormat.toInput(
        widget.expense?.amount ?? 0,
      );
      _ready = true;
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = context.shopNow.moneyFormat.parse(_amount.text) ?? 0;
    if (amount <= 0) {
      setState(() => _showError = true);
      return;
    }
    Navigator.pop(
      context,
      ExpenseDraft(
        id: widget.expense?.id,
        category: _category,
        amount: amount,
        spentAt: _date.toUtc(),
        note: _note.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.expense == null ? l10n.expenseNew : l10n.expenseEdit,
            style: context.text.titleLarge,
          ),
          Space.gapMd,
          TextField(
            controller: _amount,
            autofocus: widget.expense == null,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: context.text.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            textInputAction: TextInputAction.next,
            onChanged: (_) {
              if (_showError) setState(() => _showError = false);
            },
            decoration: InputDecoration(
              labelText: l10n.expenseAmount,
              prefixIcon: const Icon(Icons.payments_outlined),
              prefixText: '${shop.profile.currencySymbol} ',
              errorText: _showError ? l10n.expenseAmountRequired : null,
            ),
          ),
          Space.gapMd,
          Text(
            l10n.expenseCategory,
            style: context.text.bodyMedium?.copyWith(
              color: context.colors.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          Space.gapSm,
          Wrap(
            spacing: Space.sm,
            runSpacing: Space.sm,
            children: [
              for (final c in ExpenseCategory.values)
                ChoiceChip(
                  avatar: Icon(TailorIcons.expense(c), size: 18),
                  label: Text(l10n.expense(c)),
                  selected: _category == c,
                  onSelected: (_) => setState(() => _category = c),
                ),
            ],
          ),
          Space.gapMd,
          FormPickerRow(
            icon: Icons.event_outlined,
            label: l10n.expenseDate,
            value: shop.date(_date.toUtc()),
            trailing: Icon(
              Icons.edit_calendar_outlined,
              color: context.colors.onSurfaceVariant,
            ),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _date,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );
              if (picked != null) setState(() => _date = picked);
            },
          ),
          Space.gapMd,
          TextField(
            controller: _note,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: '${l10n.commonNotes} (${l10n.commonOptional})',
              prefixIcon: const Icon(Icons.notes),
            ),
          ),
          Space.gapLg,
          AppButton(
            label: l10n.actionSave,
            icon: Icons.check,
            expand: true,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}

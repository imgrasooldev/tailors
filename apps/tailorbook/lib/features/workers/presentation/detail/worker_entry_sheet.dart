import 'package:flutter/services.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/entities/worker.dart';
import '../../../../core/presentation/format/money_format.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../core/presentation/widgets/form_widgets.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/presentation/failure_message.dart';
import '../widgets/worker_labels.dart';

/// Saves the entry; returns the failure, or null when it was saved.
typedef SaveEntry = Future<Failure?> Function(WorkerEntryDraft draft);

/// Pay, advance, bonus or deduction for one karigar.
Future<void> showWorkerEntrySheet(
  BuildContext context, {
  required String workerId,
  required int balance,
  required DateTime now,
  required SaveEntry onSave,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => WorkerEntrySheet(
    workerId: workerId,
    balance: balance,
    now: now,
    onSave: onSave,
  ),
);

class WorkerEntrySheet extends StatefulWidget {
  const new({
    required this.workerId,
    required this.balance,
    required this.now,
    required this.onSave,
    super.key,
  });

  final String workerId;

  /// Current balance: a payout starts with it filled in.
  final int balance;
  final DateTime now;
  final SaveEntry onSave;

  @override
  State<WorkerEntrySheet> createState() => _WorkerEntrySheetState();
}

class _WorkerEntrySheetState extends State<WorkerEntrySheet> {
  late WorkerEntryKind _kind = widget.balance > 0
      ? WorkerEntryKind.payout
      : WorkerEntryKind.advance;
  late MoneyFormat _format;
  late final _amount = TextEditingController(text: _prefill(_kind));
  final _note = TextEditingController();
  late DateTime _at = widget.now;
  String? _amountError;
  bool _saving = false;

  String _prefill(WorkerEntryKind kind) =>
      kind == WorkerEntryKind.payout && widget.balance > 0
      ? _format.toInput(widget.balance)
      : '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _format = context.shop.moneyFormat;
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  void _selectKind(WorkerEntryKind kind) {
    // Swap the prefilled balance in or out, but never a typed amount.
    final untouched = _amount.text == _prefill(_kind);
    setState(() {
      _kind = kind;
      if (untouched) _amount.text = _prefill(kind);
      _amountError = null;
    });
  }

  Future<void> _pickDate() async {
    final local = _at.toLocal();
    final today = widget.now.toLocal();
    final picked = await showDatePicker(
      context: context,
      initialDate: local,
      firstDate: DateTime(today.year - 2),
      lastDate: DateTime(today.year, today.month, today.day),
    );
    if (picked == null || !mounted) return;
    final isToday =
        picked.year == today.year &&
        picked.month == today.month &&
        picked.day == today.day;
    setState(
      () => _at = isToday
          ? widget.now
          : DateTime(picked.year, picked.month, picked.day, 12).toUtc(),
    );
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    final amount = _format.parse(_amount.text) ?? 0;
    final draft = WorkerEntryDraft(
      workerId: widget.workerId,
      kind: _kind,
      amount: amount,
      at: _at,
      note: _note.text.trim(),
    );
    if (draft.validate() != null) {
      setState(() => _amountError = l10n.workerEntryAmountRequired);
      return;
    }
    setState(() => _saving = true);
    final failure = await widget.onSave(draft);
    if (!mounted) return;
    if (failure != null) {
      setState(() => _saving = false);
      context.showMessage(failure.localized(l10n), isError: true);
      return;
    }
    final shop = context.shopNow;
    Navigator.of(context).pop();
    context.showMessage(
      l10n.workerEntrySaved(l10n.entryKind(_kind), shop.money(amount)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final amountStyle = context.text.headlineSmall?.copyWith(
      fontWeight: FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Space.md,
        0,
        Space.md,
        Space.md + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                FormIconBadge(entryIcon(_kind), size: 44),
                Space.gapMd,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.workerPay,
                        style: context.text.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        l10n.workerEntryBalanceHint(shop.money(widget.balance)),
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Space.gapMd,
            SegmentedButton<WorkerEntryKind>(
              showSelectedIcon: false,
              style: const ButtonStyle(
                visualDensity: VisualDensity.compact,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: WidgetStatePropertyAll(
                  EdgeInsets.symmetric(horizontal: Space.xs),
                ),
              ),
              segments: [
                for (final kind in WorkerEntryKind.values)
                  ButtonSegment(
                    value: kind,
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(l10n.entryKind(kind), maxLines: 1),
                    ),
                  ),
              ],
              selected: {_kind},
              onSelectionChanged: (s) => _selectKind(s.single),
            ),
            Space.gapMd,
            TextField(
              key: const ValueKey('entry-amount'),
              controller: _amount,
              autofocus: true,
              textInputAction: TextInputAction.next,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
              ],
              onChanged: (_) {
                if (_amountError != null) setState(() => _amountError = null);
              },
              style: amountStyle,
              decoration: InputDecoration(
                labelText: l10n.workerEntryAmount,
                hintText: '0',
                hintStyle: amountStyle?.copyWith(
                  color: context.colors.onSurfaceVariant.withValues(
                    alpha: 0.45,
                  ),
                ),
                prefixIcon: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 16, end: 10),
                  child: Text(
                    shop.profile.currencySymbol,
                    style: context.text.titleMedium?.copyWith(
                      color: context.colors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                prefixIconConstraints: const BoxConstraints(),
                errorText: _amountError,
              ),
            ),
            if (_kind == WorkerEntryKind.payout && widget.balance > 0) ...[
              Space.gapSm,
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: ActionChip(
                  avatar: const Icon(Icons.done_all, size: 18),
                  label: Text(
                    '${l10n.workerEntryFullBalance} · '
                    '${shop.money(widget.balance)}',
                  ),
                  onPressed: () => setState(() {
                    _amount.text = _format.toInput(widget.balance);
                    _amountError = null;
                  }),
                ),
              ),
            ],
            Space.gapMd,
            FormPickerRow(
              icon: Icons.event_outlined,
              label: l10n.workerEntryDate,
              value: shop.weekdayDate(_at),
              trailing: Icon(
                Icons.edit_calendar_outlined,
                color: context.colors.onSurfaceVariant,
              ),
              onTap: _pickDate,
            ),
            Space.gapMd,
            TextField(
              controller: _note,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(
                labelText: l10n.workerEntryNote,
                hintText: l10n.commonOptional,
                prefixIcon: const Icon(Icons.sticky_note_2_outlined),
              ),
            ),
            Space.gapLg,
            AppButton(
              label: l10n.actionSave,
              icon: entryIcon(_kind),
              expand: true,
              isLoading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

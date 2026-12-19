import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/entities/payment.dart';
import '../../../../core/presentation/labels.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../core/presentation/theme/tailor_theme.dart';
import '../../../../core/presentation/widgets/form_widgets.dart';
import '../../../../l10n/l10n.dart';
import 'money_field.dart';

/// What the payment sheet returns.
class PaymentInput {
  const new({
    required this.amount,
    required this.method,
    required this.kind,
    required this.note,
  });

  final int amount;
  final PaymentMethod method;
  final PaymentKind kind;
  final String note;
}

/// Receive money (or give a refund) against an order. [balance] is offered
/// as the amount so "paid in full" is one tap.
Future<PaymentInput?> showPaymentSheet(
  BuildContext context, {
  required int balance,
  PaymentKind kind = PaymentKind.payment,
}) => showModalBottomSheet<PaymentInput>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: _PaymentSheet(balance: balance, kind: kind),
  ),
);

class _PaymentSheet extends StatefulWidget {
  const new({required this.balance, required this.kind});

  final int balance;
  final PaymentKind kind;

  @override
  State<_PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<_PaymentSheet> {
  late int _amount = widget.kind == PaymentKind.refund
      ? 0
      : widget.balance.clamp(0, 1 << 52);
  PaymentMethod _method = PaymentMethod.cash;
  late PaymentKind _kind = widget.kind;
  final _note = TextEditingController();
  bool _showError = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _submit() {
    if (_amount <= 0) {
      setState(() => _showError = true);
      return;
    }
    Navigator.pop(
      context,
      PaymentInput(
        amount: _amount,
        method: _method,
        kind: _kind,
        note: _note.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final isRefund = _kind == PaymentKind.refund;
    final c = context.colors;
    Widget label(String text) => Text(
      text,
      style: context.text.labelLarge?.copyWith(
        color: c.onSurfaceVariant,
        fontWeight: FontWeight.w600,
      ),
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              FormIconBadge(
                isRefund ? Icons.undo : Icons.payments_outlined,
                size: 44,
                color: isRefund ? c.error : context.palette.success,
              ),
              Space.gapMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isRefund
                          ? l10n.paymentRefundTitle
                          : l10n.paymentReceiveTitle,
                      style: context.text.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (widget.balance > 0 && !isRefund)
                      Text(
                        l10n.paymentBalanceHint(shop.money(widget.balance)),
                        style: context.text.bodyMedium?.copyWith(
                          color: c.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          Space.gapMd,
          SegmentedButton<PaymentKind>(
            segments: [
              for (final k in [PaymentKind.payment, PaymentKind.refund])
                ButtonSegment(
                  value: k,
                  label: Text(l10n.paymentKind(k)),
                  icon: Icon(
                    k == PaymentKind.refund ? Icons.undo : Icons.south_west,
                  ),
                ),
            ],
            selected: {
              if (_kind == PaymentKind.advance) PaymentKind.payment else _kind,
            },
            onSelectionChanged: (s) => setState(() => _kind = s.first),
          ),
          Space.gapMd,
          MoneyField(
            label: l10n.paymentAmount,
            value: _amount,
            autofocus: true,
            large: true,
            textInputAction: TextInputAction.next,
            errorText: _showError ? l10n.paymentAmountRequired : null,
            onChanged: (v) => setState(() {
              _amount = v;
              _showError = false;
            }),
          ),
          if (widget.balance > 0 && !isRefund) ...[
            Space.gapSm,
            Wrap(
              spacing: Space.sm,
              runSpacing: Space.xs,
              children: [
                ActionChip(
                  avatar: const Icon(Icons.done_all, size: 18),
                  label: Text(
                    '${l10n.paymentFull} · ${shop.money(widget.balance)}',
                  ),
                  onPressed: () => setState(() => _amount = widget.balance),
                ),
                ActionChip(
                  label: Text(l10n.paymentHalf),
                  onPressed: () =>
                      setState(() => _amount = (widget.balance / 2).round()),
                ),
              ],
            ),
          ],
          Space.gapMd,
          label(l10n.paymentMethod),
          Space.gapXs,
          Wrap(
            spacing: Space.sm,
            runSpacing: Space.xs,
            children: [
              for (final m in PaymentMethod.values)
                ChoiceChip(
                  avatar: Icon(TailorIcons.method(m), size: 18),
                  label: Text(l10n.method(m)),
                  selected: m == _method,
                  onSelected: (_) => setState(() => _method = m),
                ),
            ],
          ),
          Space.gapMd,
          TextField(
            controller: _note,
            textInputAction: TextInputAction.done,
            textCapitalization: TextCapitalization.sentences,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: l10n.paymentNote,
              hintText: l10n.commonOptional,
              prefixIcon: const Icon(Icons.sticky_note_2_outlined),
            ),
          ),
          Space.gapLg,
          AppButton(
            label: isRefund ? l10n.paymentRefundSave : l10n.paymentSave,
            icon: isRefund ? Icons.undo : Icons.check,
            expand: true,
            onPressed: _submit,
          ),
        ],
      ),
    );
  }
}

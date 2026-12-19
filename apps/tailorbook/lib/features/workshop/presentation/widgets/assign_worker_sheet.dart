import 'package:flutter/services.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/entities/order.dart';
import '../../../../core/domain/entities/worker.dart';
import '../../../../core/presentation/format/money_format.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../core/presentation/widgets/form_widgets.dart';
import '../../../../core/presentation/widgets/tailor_widgets.dart';
import '../../../../l10n/l10n.dart';

/// What the tailor picked: a karigar and rate, or nobody (unassign).
typedef WorkerChoice = ({String? workerId, int rate});

/// "Who will stitch this?" — pick a karigar, check the rate, assign.
/// Returns null when dismissed.
Future<WorkerChoice?> showAssignWorkerSheet(
  BuildContext context, {
  required ProductionCard card,
  required List<Worker> workers,
  required VoidCallback onAddWorker,
}) => showModalBottomSheet<WorkerChoice>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) =>
      AssignWorkerSheet(card: card, workers: workers, onAddWorker: onAddWorker),
);

class AssignWorkerSheet extends StatefulWidget {
  const new({
    required this.card,
    required this.workers,
    required this.onAddWorker,
    super.key,
  });

  final ProductionCard card;

  /// Active karigars (plus the current one, even if inactive).
  final List<Worker> workers;
  final VoidCallback onAddWorker;

  @override
  State<AssignWorkerSheet> createState() => _AssignWorkerSheetState();
}

class _AssignWorkerSheetState extends State<AssignWorkerSheet> {
  Worker? _selected;
  final _rate = TextEditingController();
  late MoneyFormat _format;

  OrderItem get _item => widget.card.item;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _format = context.shop.moneyFormat;
  }

  @override
  void dispose() {
    _rate.dispose();
    super.dispose();
  }

  void _pick(Worker worker) {
    // Keep the agreed rate when re-opening the same karigar's piece.
    final rate = worker.id == _item.workerId && _item.workerRate > 0
        ? _item.workerRate
        : worker.rateFor(_item.garmentKey);
    setState(() {
      _selected = worker;
      _rate.text = _format.toInput(rate);
    });
  }

  int get _rateValue => _format.parse(_rate.text) ?? 0;

  Widget _subtitle(BuildContext context) => Text(
    [
      if (_item.quantity > 1)
        '${_item.garmentName} ×${_item.quantity}'
      else
        _item.garmentName,
      widget.card.orderNumber,
      widget.card.customerName,
    ].join(' · '),
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: context.text.bodyMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selected = _selected;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const FormIconBadge(Icons.engineering_outlined, size: 44),
                      Space.gapMd,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.workshopAssignTitle,
                              style: context.text.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            _subtitle(context),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Space.gapSm,
            if (widget.workers.isEmpty)
              Padding(
                padding: const EdgeInsets.all(Space.md),
                child: Text(
                  l10n.workshopAssignEmpty,
                  style: context.text.bodyMedium,
                ),
              ),
            for (final worker in widget.workers)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Space.md,
                  Space.xs,
                  Space.md,
                  Space.xs,
                ),
                child: _WorkerTile(
                  worker: worker,
                  isCurrent: worker.id == _item.workerId,
                  isSelected: worker.id == selected?.id,
                  rate: worker.rateFor(_item.garmentKey),
                  onTap: () => _pick(worker),
                ),
              ),
            if (selected != null) _rateStep(context, selected),
            const Divider(height: Space.lg),
            ListTile(
              leading: const Icon(Icons.person_add_alt_1_outlined),
              title: Text(l10n.workersAdd),
              onTap: () {
                Navigator.of(context).pop();
                widget.onAddWorker();
              },
            ),
            if (_item.workerId != null)
              ListTile(
                leading: Icon(
                  Icons.person_remove_outlined,
                  color: context.colors.error,
                ),
                title: Text(
                  l10n.workshopUnassign,
                  style: TextStyle(color: context.colors.error),
                ),
                onTap: () =>
                    Navigator.of(context)
                        .pop<WorkerChoice>((workerId: null, rate: 0)),
              ),
            Space.gapSm,
          ],
        ),
      ),
    );
  }

  Widget _rateStep(BuildContext context, Worker worker) {
    final l10n = context.l10n;
    final shop = context.shop;
    final rate = _rateValue;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.md, Space.sm, Space.md, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const ValueKey('assign-rate'),
            controller: _rate,
            autofocus: rate == 0,
            textInputAction: TextInputAction.done,
            style: context.text.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
            ],
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: l10n.workshopAssignRate,
              hintText: '0',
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
              suffixText: l10n.workshopPerPiece,
              helperText: l10n.workshopAssignTotal(
                _item.quantity,
                shop.money(rate),
                shop.money(rate * _item.quantity),
              ),
            ),
          ),
          Space.gapMd,
          AppButton(
            label: l10n.workshopAssignConfirm,
            icon: Icons.check,
            expand: true,
            onPressed: () =>
                Navigator.of(context)
                    .pop<WorkerChoice>((workerId: worker.id, rate: rate)),
          ),
        ],
      ),
    );
  }
}

class _WorkerTile extends StatelessWidget {
  const new({
    required this.worker,
    required this.isCurrent,
    required this.isSelected,
    required this.rate,
    required this.onTap,
  });

  final Worker worker;
  final bool isCurrent;
  final bool isSelected;
  final int rate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shop = context.shop;
    final c = context.colors;
    final details = [
      if (worker.skill.isNotEmpty) worker.skill,
      if (rate > 0) shop.money(rate),
    ].join(' · ');
    return FieldShell(
      selected: isSelected,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(Space.sm + Space.xxs),
        child: Row(
          children: [
            CustomerAvatar(name: worker.name, radius: 20),
            Space.gapMd,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    worker.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (details.isNotEmpty)
                    Text(
                      details,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(
                        color: c.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            if (isCurrent)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: Space.xs),
                child: Icon(Icons.check_circle, color: c.primary),
              )
            else
              Icon(
                isSelected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: isSelected ? c.primary : c.outline,
              ),
          ],
        ),
      ),
    );
  }
}

/// Initials + first name, shown on an assigned piece.
class WorkerChip extends StatelessWidget {
  const new({required this.worker, super.key});

  final Worker worker;

  @override
  Widget build(BuildContext context) {
    final first = worker.name.trim().split(RegExp(r'\s+')).first;
    final colors = context.colors;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(2, 2, Space.sm, 2),
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: const BorderRadius.all(Radius.circular(Corners.lg)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 9,
            backgroundColor: colors.secondary,
            foregroundColor: colors.onSecondary,
            child: Text(
              worker.initials,
              style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: Space.xs),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 90),
            child: Text(
              first,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelSmall?.copyWith(
                color: colors.onSecondaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

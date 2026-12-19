import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/catalog/garment_library.dart';
import '../../../../core/domain/catalog/localized_text.dart';
import '../../../../core/domain/entities/order.dart';
import '../../../../core/domain/entities/payment.dart';
import '../../../../core/domain/repositories/customer_repository.dart';
import '../../../../core/presentation/labels.dart';
import '../../../../core/presentation/routes.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../core/presentation/theme/tailor_theme.dart';
import '../../../../core/presentation/widgets/garment_picker.dart';
import '../../../../core/presentation/widgets/tailor_widgets.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/presentation/failure_message.dart';
import '../../data/order_reminders.dart';
import '../editor/order_editor_bloc.dart';
import '../widgets/customer_picker_sheet.dart';
import '../widgets/money_field.dart';
import '../widgets/piece_editor_page.dart';
import '../widgets/reminder_prompt.dart';
import '../widgets/totals_card.dart';

/// Book or change an order on one scrolling page: customer → pieces →
/// dates → money. The total stays visible at the bottom the whole time.
class OrderEditorPage extends StatelessWidget {
  const new({required this.customers, required this.reminders, super.key});

  final CustomerRepository customers;
  final OrderReminders reminders;

  Future<void> _onSaved(BuildContext context, OrderEditorState state) async {
    final l10n = context.l10n;
    final order = state.saved!;
    context.showMessage(state.isNew ? l10n.orderBooked : l10n.orderUpdated);
    await scheduleDeliveryReminder(context, reminders, order);
    if (!context.mounted) return;
    if (state.isNew) {
      context.pushReplacement(AppRoutes.order(order.id));
    } else {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<OrderEditorBloc, OrderEditorState>(
      listenWhen: (p, c) => p.status != c.status || p.failure != c.failure,
      listener: (context, state) async {
        if (state.failure case final failure?) {
          context.showMessage(failure.localized(l10n), isError: true);
        }
        if (state.status == OrderEditorStatus.saved) {
          await _onSaved(context, state);
        } else if (state.fieldErrors.isNotEmpty) {
          context.showMessage(l10n.errorValidation, isError: true);
        }
      },
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          title: Text(state.isNew ? l10n.orderNew : l10n.orderEdit),
        ),
        body: state.status == OrderEditorStatus.loading
            ? const LoadingView()
            : _EditorBody(state: state, customers: customers),
        bottomNavigationBar: state.status == OrderEditorStatus.loading
            ? null
            : _SaveBar(state: state),
      ),
    );
  }
}

class _SaveBar extends StatelessWidget {
  const new({required this.state});

  final OrderEditorState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    return Material(
      color: context.colors.surfaceContainer,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.md,
            vertical: Space.sm + Space.xs,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.commonTotal,
                      style: context.text.labelMedium?.copyWith(
                        color: context.colors.onSurfaceVariant,
                      ),
                    ),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      child: Text(
                        shop.money(state.totals.total),
                        key: ValueKey(state.totals.total),
                        style: context.text.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              AppButton(
                label: state.isNew ? l10n.orderBook : l10n.actionSave,
                icon: Icons.check,
                isLoading: state.status == OrderEditorStatus.saving,
                onPressed: () => context.read<OrderEditorBloc>().add(
                  const OrderEditorSaved(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditorBody extends StatelessWidget {
  const new({required this.state, required this.customers});

  final OrderEditorState state;
  final CustomerRepository customers;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = state.draft;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: maxContentWidth),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            Space.md,
            Space.xs,
            Space.md,
            Space.xxl,
          ),
          children: [
            _StepTitle(number: 1, title: l10n.orderStepCustomer),
            _CustomerSection(state: state, customers: customers),
            _StepTitle(number: 2, title: l10n.orderStepPieces),
            _PiecesSection(state: state),
            _StepTitle(number: 3, title: l10n.orderStepDates),
            _DatesSection(draft: draft, error: state.fieldErrors['dueAt']),
            _StepTitle(number: 4, title: l10n.orderStepPayment),
            _MoneySection(draft: draft, error: state.fieldErrors['amounts']),
            Space.gapMd,
            TotalsCard(
              totals: state.totals,
              paid: draft.isNew ? draft.advance : null,
            ),
          ],
        ),
      ),
    );
  }
}

class _StepTitle extends StatelessWidget {
  const new({required this.number, required this.title});

  final int number;
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Space.lg, bottom: Space.sm),
    child: Row(
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: context.colors.primary,
          foregroundColor: context.colors.onPrimary,
          child: Text(
            '$number',
            style: context.text.labelMedium?.copyWith(
              color: context.colors.onPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Space.gapSm,
        Text(
          title,
          style: context.text.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

class _CustomerSection extends StatelessWidget {
  const new({required this.state, required this.customers});

  final OrderEditorState state;
  final CustomerRepository customers;

  Future<void> _pick(BuildContext context) async {
    final bloc = context.read<OrderEditorBloc>();
    final customer = await pickCustomer(context, customers);
    if (customer != null) bloc.add(OrderEditorCustomerSelected(customer));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final customer = state.customer;
    final missing = state.fieldErrors.containsKey('customer');
    if (customer == null) {
      return Card(
        color: missing ? context.colors.errorContainer : null,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: Space.md,
            vertical: Space.sm,
          ),
          leading: CircleAvatar(
            backgroundColor: context.colors.primaryContainer,
            child: Icon(Icons.person_add_alt_1, color: context.colors.primary),
          ),
          title: Text(l10n.orderPickCustomer),
          subtitle: Text(
            missing ? l10n.orderCustomerRequired : l10n.orderPickCustomerHint,
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _pick(context),
        ),
      );
    }
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Space.md,
          vertical: Space.xs,
        ),
        leading: CustomerAvatar(name: customer.name, isVip: customer.isVip),
        title: Text(customer.name, style: context.text.titleMedium),
        subtitle: Text(
          [
            customer.code,
            customer.contactNumber,
          ].where((s) => s.isNotEmpty).join(' · '),
        ),
        trailing: state.isNew
            ? TextButton(
                onPressed: () => _pick(context),
                child: Text(l10n.orderChange),
              )
            : null,
      ),
    );
  }
}

class _PiecesSection extends StatelessWidget {
  const new({required this.state});

  final OrderEditorState state;

  Future<void> _add(BuildContext context) async {
    final bloc = context.read<OrderEditorBloc>();
    final catalog = context.shopNow.catalog;
    final language = context.shopNow.language;
    final garment = await pickGarment(context);
    if (garment == null || !context.mounted) return;
    final item = await _edit(
      context,
      garment,
      OrderItemDraft(
        garmentKey: garment.key,
        garmentName: garment.name.resolve(language),
        unitPrice: catalog.priceOf(garment.key),
      ),
      prefill: true,
    );
    if (item != null) bloc.add(OrderEditorItemAdded(item));
  }

  Future<OrderItemDraft?> _edit(
    BuildContext context,
    GarmentType garment,
    OrderItemDraft item, {
    required bool prefill,
  }) {
    final bloc = context.read<OrderEditorBloc>();
    final customerId = state.draft.customerId;
    return editPiece(
      context,
      garment: garment,
      initial: item,
      prefill: prefill,
      loadMeasurements: bloc.latestMeasurements,
      takeMeasurements: customerId.isEmpty
          ? null
          : () => context.push(
              AppRoutes.measurementNew(customerId, garmentKey: garment.key),
            ),
    );
  }

  Future<void> _change(BuildContext context, int index) async {
    final bloc = context.read<OrderEditorBloc>();
    final item = state.draft.items[index];
    final garment =
        context.shopNow.catalog.garment(item.garmentKey) ??
        GarmentType(
          key: item.garmentKey,
          name: LocalizedText.plain(item.garmentName),
          category: GarmentCategory.custom,
          audience: Audience.unisex,
          fieldKeys: item.measurements.keys.toList(),
        );
    final edited = await _edit(context, garment, item, prefill: false);
    if (edited != null) bloc.add(OrderEditorItemChanged(index, edited));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = state.draft.items;
    final missing = state.fieldErrors.containsKey('items');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, item) in items.indexed) ...[
          _PieceCard(
            key: ValueKey(item.id ?? '$index-${item.garmentKey}'),
            item: item,
            onTap: () => _change(context, index),
            onRemove: () => context.read<OrderEditorBloc>().add(
              OrderEditorItemRemoved(index),
            ),
          ),
          Space.gapSm,
        ],
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(56),
            side: BorderSide(
              color: missing ? context.colors.error : context.colors.outline,
            ),
          ),
          onPressed: () => _add(context),
          icon: const Icon(Icons.add),
          label: Text(
            items.isEmpty ? l10n.orderAddFirstPiece : l10n.orderAddPiece,
          ),
        ),
        if (missing)
          Padding(
            padding: const EdgeInsets.only(top: Space.xs),
            child: Text(
              l10n.orderItemsRequired,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.error,
              ),
            ),
          ),
      ],
    );
  }
}

class _PieceCard extends StatelessWidget {
  const new({
    required this.item,
    required this.onTap,
    required this.onRemove,
    super.key,
  });

  final OrderItemDraft item;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final garment = shop.catalog.garment(item.garmentKey);
    final details = [
      l10n.orderPieceSizesCount(item.measurements.length),
      if (item.styles.isNotEmpty)
        l10n.orderPieceStylesCount(item.styles.length),
      l10n.fabric(item.fabricSource),
    ].join(' · ');
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            Space.md,
            Space.sm + Space.xs,
            Space.xs,
            Space.sm + Space.xs,
          ),
          child: Row(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: context.colors.primaryContainer,
                  borderRadius: Corners.mdBorder,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(Space.sm),
                  child: Icon(
                    TailorIcons.category(
                      garment?.category ?? GarmentCategory.custom,
                    ),
                    color: context.colors.onPrimaryContainer,
                  ),
                ),
              ),
              Space.gapMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${item.garmentName}  ×${item.quantity}',
                      style: context.text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      details,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(
                        color: item.measurements.isEmpty
                            ? context.palette.warning
                            : context.colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Text(shop.money(item.total), style: context.text.titleSmall),
              IconButton(
                tooltip: l10n.orderRemovePiece,
                icon: const Icon(Icons.close),
                onPressed: onRemove,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DatesSection extends StatelessWidget {
  const new({required this.draft, required this.error});

  final OrderDraft draft;
  final String? error;

  Future<DateTime?> _pickDate(BuildContext context, DateTime initial) async {
    final local = initial.toLocal();
    final picked = await showDatePicker(
      context: context,
      initialDate: local,
      firstDate: DateTime(local.year - 1),
      lastDate: DateTime(local.year + 2),
    );
    if (picked == null) return null;
    return DateTime(picked.year, picked.month, picked.day, 18).toUtc();
  }

  @override
  Widget build(BuildContext context) {
    final (expressPercent, surchargeIsAuto) = context
        .select<OrderEditorBloc, (int, bool)>(
          (b) => (b.state.expressPercent, b.state.surchargeIsAuto),
        );
    final l10n = context.l10n;
    final shop = context.shop;
    final bloc = context.read<OrderEditorBloc>();
    final booked = draft.bookedAt.toLocal();
    DateTime plus(int days) =>
        DateTime(booked.year, booked.month, booked.day + days, 18).toUtc();

    Widget dateTile({
      required IconData icon,
      required String label,
      required String value,
      required VoidCallback onTap,
      Widget? trailing,
      bool isError = false,
    }) => ListTile(
      leading: Icon(icon, color: isError ? context.colors.error : null),
      title: Text(label),
      subtitle: Text(
        value,
        style: isError ? TextStyle(color: context.colors.error) : null,
      ),
      trailing: trailing ?? const Icon(Icons.edit_calendar_outlined),
      onTap: onTap,
    );

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          dateTile(
            icon: Icons.event_available,
            label: l10n.orderDueDate,
            value: shop.weekdayDate(draft.dueAt),
            isError: error != null,
            onTap: () async {
              final d = await _pickDate(context, draft.dueAt);
              if (d != null) bloc.add(OrderEditorDatesChanged(dueAt: d));
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.sm),
            child: Wrap(
              spacing: Space.sm,
              children: [
                for (final days in const [3, 7, 10, 14])
                  ChoiceChip(
                    label: Text(l10n.orderDueInDays(days)),
                    selected: daysUntil(draft.dueAt, draft.bookedAt) == days,
                    onSelected: (_) =>
                        bloc.add(OrderEditorDatesChanged(dueAt: plus(days))),
                  ),
              ],
            ),
          ),
          _DayLoadHint(dueAt: draft.dueAt),
          if (error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.md,
                0,
                Space.md,
                Space.sm,
              ),
              child: Text(
                l10n.orderDueBeforeBooking,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.error,
                ),
              ),
            ),
          const Divider(),
          dateTile(
            icon: Icons.accessibility_new,
            label: l10n.orderTrialDate,
            value: draft.trialAt == null
                ? l10n.orderTrialNone
                : shop.weekdayDate(draft.trialAt!),
            trailing: draft.trialAt == null
                ? null
                : IconButton(
                    tooltip: l10n.actionClear,
                    icon: const Icon(Icons.close),
                    onPressed: () => bloc.add(
                      const OrderEditorDatesChanged(clearTrial: true),
                    ),
                  ),
            onTap: () async {
              final d = await _pickDate(context, draft.trialAt ?? plus(3));
              if (d != null) bloc.add(OrderEditorDatesChanged(trialAt: d));
            },
          ),
          const Divider(),
          dateTile(
            icon: Icons.edit_note,
            label: l10n.orderBookedOn,
            value: shop.date(draft.bookedAt),
            onTap: () async {
              final d = await _pickDate(context, draft.bookedAt);
              if (d != null) bloc.add(OrderEditorDatesChanged(bookedAt: d));
            },
          ),
          const Divider(),
          SwitchListTile(
            secondary: Icon(Icons.bolt, color: context.palette.warning),
            title: Text(l10n.orderExpress),
            subtitle: Text(l10n.orderExpressHint),
            value: draft.isExpress,
            onChanged: (v) => bloc.add(OrderEditorTermsChanged(isExpress: v)),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            // A surcharge the tailor typed stays visible even without
            // express, so no charge is ever hidden.
            child: draft.isExpress || draft.surcharge > 0
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(
                      Space.md,
                      0,
                      Space.md,
                      Space.md,
                    ),
                    child: MoneyField(
                      key: const Key('order-surcharge'),
                      label: surchargeIsAuto
                          ? '${l10n.orderSurcharge} · '
                                '${l10n.orderExpressAuto(expressPercent)}'
                          : l10n.orderSurcharge,
                      helperText: surchargeIsAuto
                          ? l10n.orderExpressAutoHint
                          : null,
                      value: draft.surcharge,
                      onChanged: (v) {
                        // The field echoes outside changes back; only a
                        // real edit takes the surcharge over.
                        if (v != draft.surcharge) {
                          bloc.add(OrderEditorTermsChanged(surcharge: v));
                        }
                      },
                    ),
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }
}

class _MoneySection extends StatefulWidget {
  const new({required this.draft, required this.error});

  final OrderDraft draft;
  final String? error;

  @override
  State<_MoneySection> createState() => _MoneySectionState();
}

class _MoneySectionState extends State<_MoneySection> {
  late final _tax = TextEditingController(
    text: widget.draft.taxPercent == 0 ? '' : _trim(widget.draft.taxPercent),
  );
  late final _notes = TextEditingController(text: widget.draft.notes);

  static String _trim(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toString();

  @override
  void dispose() {
    _tax.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bloc = context.read<OrderEditorBloc>();
    final draft = widget.draft;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Space.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: MoneyField(
                    label: l10n.orderDiscount,
                    value: draft.discount,
                    errorText: widget.error != null
                        ? l10n.orderAmountInvalid
                        : null,
                    onChanged: (v) =>
                        bloc.add(OrderEditorTermsChanged(discount: v)),
                  ),
                ),
                Space.gapMd,
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _tax,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (t) => bloc.add(
                      OrderEditorTermsChanged(
                        taxPercent:
                            (double.tryParse(t.replaceAll(',', '.')) ?? 0)
                                .clamp(0, 100),
                      ),
                    ),
                    decoration: InputDecoration(
                      labelText: l10n.orderTax,
                      suffixText: '%',
                    ),
                  ),
                ),
              ],
            ),
            if (draft.isNew) ...[
              Space.gapMd,
              MoneyField(
                label: l10n.orderAdvance,
                value: draft.advance,
                helperText: l10n.orderAdvanceHint,
                onChanged: (v) => bloc.add(OrderEditorTermsChanged(advance: v)),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                child: draft.advance > 0
                    ? Padding(
                        padding: const EdgeInsets.only(top: Space.sm),
                        child: Wrap(
                          spacing: Space.sm,
                          runSpacing: Space.xs,
                          children: [
                            for (final m in PaymentMethod.values)
                              ChoiceChip(
                                avatar: Icon(TailorIcons.method(m), size: 18),
                                label: Text(l10n.method(m)),
                                selected: m == draft.advanceMethod,
                                onSelected: (_) => bloc.add(
                                  OrderEditorTermsChanged(advanceMethod: m),
                                ),
                              ),
                          ],
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ],
            Space.gapMd,
            TextField(
              controller: _notes,
              minLines: 2,
              maxLines: 5,
              onChanged: (t) => bloc.add(OrderEditorTermsChanged(notes: t)),
              decoration: InputDecoration(
                labelText: l10n.orderNotes,
                hintText: l10n.orderNotesHint,
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "3 orders already due that day" under the delivery date, so a busy day
/// is noticed before booking more work on it.
class _DayLoadHint extends StatelessWidget {
  const new({required this.dueAt});

  final DateTime dueAt;

  /// From this many other orders the hint turns into a warning.
  static const _busy = 3;

  @override
  Widget build(BuildContext context) {
    final count = context.select<OrderEditorBloc, int>(
      (b) => b.state.dueDayOrders,
    );
    final busy = count >= _busy;
    final color = busy
        ? context.palette.warning
        : context.colors.onSurfaceVariant;
    return Padding(
      key: const Key('order-day-load'),
      padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.sm),
      child: Row(
        children: [
          Icon(
            busy ? Icons.warning_amber_rounded : Icons.event_note_outlined,
            size: 16,
            color: color,
          ),
          const SizedBox(width: Space.xs),
          Expanded(
            child: Text(
              context.l10n.orderEditorDayLoad(count),
              style: context.text.bodySmall?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

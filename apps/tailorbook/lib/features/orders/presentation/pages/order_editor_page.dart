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
import '../../../../core/presentation/widgets/form_widgets.dart';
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
            Space.sm,
            Space.md,
            Space.xxl,
          ),
          children: [
            FormSection(
              icon: Icons.person_outline,
              title: l10n.orderStepCustomer,
              subtitle: l10n.orderStepCustomerHint,
              children: [_CustomerField(state: state, customers: customers)],
            ),
            Space.gapMd,
            FormSection(
              icon: Icons.checkroom_outlined,
              title: l10n.orderStepPieces,
              subtitle: l10n.orderStepPiecesHint,
              trailing: draft.items.isEmpty
                  ? null
                  : _CountBadge(
                      count: draft.items.fold(0, (n, i) => n + i.quantity),
                    ),
              children: [_PiecesSection(state: state)],
            ),
            Space.gapMd,
            _DatesSection(draft: draft, error: state.fieldErrors['dueAt']),
            Space.gapMd,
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

class _CountBadge extends StatelessWidget {
  const new({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: context.colors.primaryContainer,
      borderRadius: BorderRadius.circular(99),
    ),
    child: Text(
      '$count',
      style: context.text.labelLarge?.copyWith(
        color: context.colors.onPrimaryContainer,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

/// A small error line under a field-like row.
class _FieldError extends StatelessWidget {
  const new(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: Space.md, top: Space.xs),
    child: Row(
      children: [
        Icon(Icons.error_outline, size: 16, color: context.colors.error),
        const SizedBox(width: Space.xs),
        Expanded(
          child: Text(
            message,
            style: context.text.bodySmall?.copyWith(
              color: context.colors.error,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    ),
  );
}

class _CustomerField extends StatelessWidget {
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
    final c = context.colors;
    final customer = state.customer;
    final missing = state.fieldErrors.containsKey('customer');
    if (customer == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FieldShell(
            selected: missing,
            onTap: () => _pick(context),
            child: Padding(
              padding: const EdgeInsets.all(Space.sm + Space.xxs),
              child: Row(
                children: [
                  FormIconBadge(
                    Icons.person_search_outlined,
                    size: 44,
                    color: missing ? c.error : c.primary,
                  ),
                  Space.gapMd,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.orderPickCustomer,
                          style: context.text.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: c.primary,
                          ),
                        ),
                        Text(
                          l10n.orderPickCustomerHint,
                          style: context.text.bodySmall?.copyWith(
                            color: c.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: c.onSurfaceVariant),
                ],
              ),
            ),
          ),
          if (missing) _FieldError(l10n.orderCustomerRequired),
        ],
      );
    }
    final contact = [
      customer.code,
      customer.contactNumber,
    ].where((s) => s.isNotEmpty).join(' · ');
    return FieldShell(
      onTap: state.isNew ? () => _pick(context) : null,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          Space.sm + Space.xxs,
          Space.sm + Space.xxs,
          Space.xs,
          Space.sm + Space.xxs,
        ),
        child: Row(
          children: [
            CustomerAvatar(name: customer.name, isVip: customer.isVip),
            Space.gapMd,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    customer.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (contact.isNotEmpty)
                    Text(
                      contact,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(
                        color: c.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            if (state.isNew)
              TextButton(
                onPressed: () => _pick(context),
                child: Text(l10n.orderChange),
              ),
          ],
        ),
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
    final c = context.colors;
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
            minimumSize: const Size.fromHeight(52),
            backgroundColor: c.primary.withValues(alpha: 0.05),
            foregroundColor: missing ? c.error : c.primary,
            side: BorderSide(
              color: missing ? c.error : c.primary.withValues(alpha: 0.45),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          onPressed: () => _add(context),
          icon: const Icon(Icons.add_circle_outline),
          label: Text(
            items.isEmpty ? l10n.orderAddFirstPiece : l10n.orderAddPiece,
          ),
        ),
        if (missing) _FieldError(l10n.orderItemsRequired),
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
    return FieldShell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          Space.sm + Space.xxs,
          Space.sm,
          0,
          Space.sm,
        ),
        child: Row(
          children: [
            FormIconBadge(
              TailorIcons.category(garment?.category ?? GarmentCategory.custom),
              size: 44,
            ),
            Space.gapMd,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${item.garmentName}  ×${item.quantity}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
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
            Space.gapSm,
            Text(
              shop.money(item.total),
              style: context.text.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            IconButton(
              tooltip: l10n.orderRemovePiece,
              visualDensity: VisualDensity.compact,
              icon: Icon(
                Icons.close,
                size: 20,
                color: context.colors.onSurfaceVariant,
              ),
              onPressed: onRemove,
            ),
          ],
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
    const calendar = Icon(Icons.edit_calendar_outlined);

    return FormSection(
      icon: Icons.event_outlined,
      title: l10n.orderStepDates,
      subtitle: l10n.orderStepDatesHint,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FieldShell(
              selected: error != null,
              onTap: () async {
                final d = await _pickDate(context, draft.dueAt);
                if (d != null) bloc.add(OrderEditorDatesChanged(dueAt: d));
              },
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
                child: Row(
                  children: [
                    Icon(
                      Icons.event_available,
                      color: error != null
                          ? context.colors.error
                          : context.colors.primary,
                    ),
                    Space.gapMd,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.orderDueDate,
                            style: context.text.bodyMedium?.copyWith(
                              color: context.colors.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            shop.weekdayDate(draft.dueAt),
                            style: context.text.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: error != null
                                  ? context.colors.error
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.edit_calendar_outlined,
                      color: context.colors.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            ),
            if (error != null) _FieldError(l10n.orderDueBeforeBooking),
            const SizedBox(height: Space.sm),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final days in const [3, 7, 10, 14])
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: Space.sm),
                      child: ChoiceChip(
                        label: Text(l10n.orderDueInDays(days)),
                        selected:
                            daysUntil(draft.dueAt, draft.bookedAt) == days,
                        onSelected: (_) => bloc.add(
                          OrderEditorDatesChanged(dueAt: plus(days)),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: Space.sm),
            _DayLoadHint(dueAt: draft.dueAt),
          ],
        ),
        FormPickerRow(
          icon: Icons.accessibility_new,
          label: l10n.orderTrialDate,
          value: draft.trialAt == null
              ? l10n.orderTrialNone
              : shop.weekdayDate(draft.trialAt!),
          placeholder: draft.trialAt == null,
          trailing: draft.trialAt == null
              ? calendar
              : IconButton(
                  tooltip: l10n.actionClear,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.close),
                  onPressed: () =>
                      bloc.add(const OrderEditorDatesChanged(clearTrial: true)),
                ),
          onTap: () async {
            final d = await _pickDate(context, draft.trialAt ?? plus(3));
            if (d != null) bloc.add(OrderEditorDatesChanged(trialAt: d));
          },
        ),
        FormPickerRow(
          icon: Icons.edit_note,
          label: l10n.orderBookedOn,
          value: shop.date(draft.bookedAt),
          trailing: calendar,
          onTap: () async {
            final d = await _pickDate(context, draft.bookedAt);
            if (d != null) bloc.add(OrderEditorDatesChanged(bookedAt: d));
          },
        ),
        FormSwitchRow(
          icon: Icons.bolt,
          title: l10n.orderExpress,
          subtitle: expressPercent > 0
              ? '${l10n.orderExpressHint} · '
                    '${l10n.orderExpressAuto(expressPercent)}'
              : l10n.orderExpressHint,
          value: draft.isExpress,
          onChanged: (v) => bloc.add(OrderEditorTermsChanged(isExpress: v)),
        ),
        // A surcharge the tailor typed stays visible even without express,
        // so no charge is ever hidden.
        if (draft.isExpress || draft.surcharge > 0)
          MoneyField(
            key: const Key('order-surcharge'),
            label: surchargeIsAuto
                ? '${l10n.orderSurcharge} · '
                      '${l10n.orderExpressAuto(expressPercent)}'
                : l10n.orderSurcharge,
            helperText: surchargeIsAuto ? l10n.orderExpressAutoHint : null,
            value: draft.surcharge,
            textInputAction: TextInputAction.next,
            onChanged: (v) {
              // The field echoes outside changes back; only a real edit
              // takes the surcharge over.
              if (v != draft.surcharge) {
                bloc.add(OrderEditorTermsChanged(surcharge: v));
              }
            },
          ),
      ],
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
    return FormSection(
      icon: Icons.payments_outlined,
      title: l10n.orderStepPayment,
      subtitle: l10n.orderStepPaymentHint,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: MoneyField(
                label: l10n.orderDiscount,
                value: draft.discount,
                textInputAction: TextInputAction.next,
                errorText: widget.error != null
                    ? l10n.orderAmountInvalid
                    : null,
                onChanged: (v) =>
                    bloc.add(OrderEditorTermsChanged(discount: v)),
              ),
            ),
            Space.gapSm,
            Expanded(
              flex: 2,
              child: TextField(
                controller: _tax,
                textInputAction: TextInputAction.next,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                style: context.text.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                onChanged: (t) => bloc.add(
                  OrderEditorTermsChanged(
                    taxPercent: (double.tryParse(t.replaceAll(',', '.')) ?? 0)
                        .clamp(0, 100),
                  ),
                ),
                decoration: InputDecoration(
                  labelText: l10n.orderTax,
                  hintText: '0',
                  suffixIcon: Padding(
                    padding: const EdgeInsetsDirectional.only(end: 16),
                    child: Text(
                      '%',
                      style: context.text.bodyLarge?.copyWith(
                        color: context.colors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  suffixIconConstraints: const BoxConstraints(),
                ),
              ),
            ),
          ],
        ),
        if (draft.isNew)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MoneyField(
                label: l10n.orderAdvance,
                value: draft.advance,
                large: true,
                helperText: l10n.orderAdvanceHint,
                textInputAction: TextInputAction.next,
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
          ),
        TextField(
          controller: _notes,
          minLines: 2,
          maxLines: 5,
          textCapitalization: TextCapitalization.sentences,
          onChanged: (t) => bloc.add(OrderEditorTermsChanged(notes: t)),
          decoration: InputDecoration(
            labelText: l10n.orderNotes,
            hintText: l10n.orderNotesHint,
            alignLabelWithHint: true,
          ),
        ),
      ],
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

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../../../core/domain/catalog/style_options.dart';
import '../../../../core/domain/entities/business_profile.dart';
import '../../../../core/domain/entities/order.dart';
import '../../../../core/domain/entities/payment.dart';
import '../../../../core/presentation/labels.dart';
import '../../../../core/presentation/pdf/pdf_kit.dart';
import '../../../../core/presentation/routes.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../core/presentation/theme/tailor_theme.dart';
import '../../../../core/presentation/util/contact_launcher.dart';
import '../../../../core/presentation/widgets/form_widgets.dart';
import '../../../../core/presentation/widgets/tailor_widgets.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/presentation/failure_message.dart';
import '../detail/order_detail_cubit.dart';
import '../invoice/invoice_pdf.dart';
import '../widgets/order_card.dart';
import '../widgets/order_messages.dart';
import '../widgets/payment_sheet.dart';
import '../widgets/totals_card.dart';

/// Everything about one order, and every action on it.
class OrderDetailPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<OrderDetailCubit, OrderDetailState>(
      listenWhen: (p, c) => p.effectId != c.effectId || p.failure != c.failure,
      listener: (context, state) {
        if (state.failure case final failure?) {
          context.showMessage(failure.localized(l10n), isError: true);
          return;
        }
        final message = switch (state.effect) {
          OrderDetailEffect.delivered => l10n.orderMarkedDelivered,
          OrderDetailEffect.cancelled => l10n.orderCancelledMessage,
          OrderDetailEffect.deleted => l10n.orderDeleted,
          OrderDetailEffect.paymentAdded => l10n.paymentSaved,
          OrderDetailEffect.paymentDeleted => l10n.paymentDeleted,
          OrderDetailEffect.rackSaved => l10n.orderRackSaved,
          OrderDetailEffect.stageMoved || OrderDetailEffect.none => null,
        };
        if (message != null) context.showMessage(message);
        if (state.effect == OrderDetailEffect.deleted) context.pop();
      },
      builder: (context, state) => switch (state) {
        OrderDetailState(status: OrderDetailStatus.loading) => const Scaffold(
          body: LoadingView(),
        ),
        OrderDetailState(:final order?, status: OrderDetailStatus.ready) =>
          _Detail(state: state, order: order),
        OrderDetailState(status: OrderDetailStatus.notFound) => Scaffold(
          appBar: AppBar(),
          body: EmptyView(icon: Icons.search_off, title: l10n.errorNotFound),
        ),
        _ => Scaffold(
          appBar: AppBar(),
          body: ErrorView(title: l10n.errorStorage),
        ),
      },
    );
  }
}

enum _Menu { duplicate, cancel, delete }

class _Detail extends StatelessWidget {
  const new({required this.state, required this.order});

  final OrderDetailState state;
  final Order order;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<OrderDetailCubit>();
    final now = state.now ?? order.updatedAt;
    return Scaffold(
      appBar: AppBar(
        title: Text(order.number),
        actions: [
          IconButton(
            tooltip: l10n.actionEdit,
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push(AppRoutes.orderEdit(order.id)),
          ),
          IconButton(
            tooltip: l10n.invoiceTitle,
            icon: const Icon(Icons.receipt_long_outlined),
            onPressed: () => _invoiceSheet(context, order, state.payments),
          ),
          PopupMenuButton<_Menu>(
            onSelected: (item) => switch (item) {
              _Menu.duplicate => context.push(
                '${AppRoutes.orderNew()}?duplicate=${order.id}',
              ),
              _Menu.cancel => _confirmCancel(context, cubit),
              _Menu.delete => _confirmDelete(context, cubit),
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _Menu.duplicate,
                child: ListTile(
                  leading: const Icon(Icons.copy_all_outlined),
                  title: Text(l10n.orderDuplicate),
                ),
              ),
              if (order.status.isOpen)
                PopupMenuItem(
                  value: _Menu.cancel,
                  child: ListTile(
                    leading: const Icon(Icons.block),
                    title: Text(l10n.orderCancel),
                  ),
                ),
              PopupMenuItem(
                value: _Menu.delete,
                child: ListTile(
                  leading: Icon(
                    Icons.delete_outline,
                    color: context.colors.error,
                  ),
                  title: Text(l10n.actionDelete),
                ),
              ),
            ],
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: maxContentWidth),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              Space.md,
              Space.xs,
              Space.md,
              Space.xxl * 2,
            ),
            children: [
              _HeaderCard(order: order, now: now),
              SectionHeader(l10n.orderProduction),
              for (final item in order.items) ...[
                _PieceProgress(
                  item: item,
                  workerName: switch (item.workerId) {
                    final id? => state.workerNames[id],
                    null => null,
                  },
                  enabled: order.status != OrderStatus.cancelled,
                  onStage: (stage) => cubit.moveStage(item, stage),
                ),
                Space.gapSm,
              ],
              SectionHeader(
                l10n.orderMoney,
                action: order.status != OrderStatus.cancelled
                    ? l10n.paymentRefund
                    : null,
                onAction: () => _receive(context, order, PaymentKind.refund),
              ),
              TotalsCard(totals: order.totals, paid: order.paid),
              if (state.payments.isNotEmpty) ...[
                SectionHeader(l10n.orderPayments),
                Card(
                  child: Column(
                    children: [
                      for (final (index, p) in state.payments.indexed) ...[
                        if (index > 0) const Divider(height: 1),
                        _PaymentTile(
                          payment: p,
                          onDelete: () => _confirmDeletePayment(context, p),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              if (order.notes.isNotEmpty) ...[
                SectionHeader(l10n.commonNotes),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(Space.md),
                    child: Text(order.notes),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      bottomNavigationBar: order.status.isOpen
          ? _ActionBar(order: order, isWorking: state.isWorking)
          : null,
    );
  }

  Future<void> _confirmCancel(
    BuildContext context,
    OrderDetailCubit cubit,
  ) async {
    final l10n = context.l10n;
    if (await confirm(
      context,
      title: l10n.orderCancelTitle,
      message: l10n.orderCancelMessage,
      confirmLabel: l10n.orderCancel,
      cancelLabel: l10n.actionBack,
      isDestructive: true,
    )) {
      await cubit.cancelOrder();
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    OrderDetailCubit cubit,
  ) async {
    final l10n = context.l10n;
    if (await confirm(
      context,
      title: l10n.orderDeleteTitle,
      message: l10n.orderDeleteMessage,
      confirmLabel: l10n.actionDelete,
      cancelLabel: l10n.actionCancel,
      isDestructive: true,
    )) {
      await cubit.deleteOrder();
    }
  }

  Future<void> _confirmDeletePayment(BuildContext context, Payment p) async {
    final l10n = context.l10n;
    final cubit = context.read<OrderDetailCubit>();
    if (await confirm(
      context,
      title: l10n.paymentDeleteTitle,
      message: l10n.paymentDeleteMessage(context.shopNow.money(p.amount)),
      confirmLabel: l10n.actionDelete,
      cancelLabel: l10n.actionCancel,
      isDestructive: true,
    )) {
      await cubit.deletePayment(p.id);
    }
  }
}

/// Receive a payment or give a refund.
Future<void> _receive(
  BuildContext context,
  Order order,
  PaymentKind kind,
) async {
  final cubit = context.read<OrderDetailCubit>();
  final input = await showPaymentSheet(
    context,
    balance: order.balance,
    kind: kind,
  );
  if (input == null) return;
  await cubit.receive(
    amount: input.amount,
    method: input.method,
    kind: input.kind,
    note: input.note,
  );
}

class _HeaderCard extends StatelessWidget {
  const new({required this.order, required this.now});

  final Order order;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final colors = context.colors;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Space.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CustomerAvatar(name: order.customerName, radius: 26),
                Space.gapMd,
                Expanded(
                  child: InkWell(
                    borderRadius: Corners.smBorder,
                    onTap: () =>
                        context.push(AppRoutes.customer(order.customerId)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.customerName,
                          style: context.text.titleLarge,
                        ),
                        if (order.customerPhone.isNotEmpty)
                          Text(
                            order.customerPhone,
                            style: context.text.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                StatusPill(order.status),
              ],
            ),
            Space.gapMd,
            Wrap(
              spacing: Space.lg,
              runSpacing: Space.sm,
              children: [
                _Fact(
                  label: l10n.orderBookedOn,
                  value: shop.date(order.bookedAt),
                ),
                if (order.trialAt case final trial?)
                  _Fact(label: l10n.orderTrialDate, value: shop.date(trial)),
                _Fact(
                  label: l10n.orderDueDate,
                  value: shop.weekdayDate(order.dueAt),
                  extra: DueLabel(
                    dueAt: order.dueAt,
                    now: now,
                    done: !order.status.isOpen,
                  ),
                ),
                if (order.deliveredAt case final delivered?)
                  _Fact(
                    label: l10n.statusDelivered,
                    value: shop.date(delivered),
                  ),
              ],
            ),
            if (order.isExpress) ...[
              Space.gapSm,
              Pill(
                label: l10n.orderExpress,
                icon: Icons.bolt,
                background: context.palette.warningContainer,
                foreground: context.palette.warning,
              ),
            ],
            if (order.status == OrderStatus.ready || order.rack.isNotEmpty) ...[
              Space.gapMd,
              _RackRow(order: order, now: now),
            ],
            Space.gapMd,
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: order.customerPhone.isEmpty
                        ? null
                        : () => ContactLauncher.call(order.customerPhone),
                    icon: const Icon(Icons.call_outlined),
                    label: Text(l10n.actionCall),
                  ),
                ),
                Space.gapSm,
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () => _whatsAppSheet(context, order),
                    icon: const Icon(Icons.chat_outlined),
                    label: Text(l10n.actionWhatsApp),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// How long a ready order has waited, and the rack it sits on. The rack
/// is one tap to set: "Set rack" stands out until it is filled.
class _RackRow extends StatelessWidget {
  const new({required this.order, required this.now});

  final Order order;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final waiting = order.status == OrderStatus.ready && order.readyAt != null;
    final days = order.daysWaiting(now);
    final (bg, fg) = waitingColors(context, days);
    final editable = order.status != OrderStatus.cancelled;
    return Wrap(
      spacing: Space.sm,
      runSpacing: Space.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (waiting)
          Pill(
            label: l10n.orderWaitingDays(days),
            icon: Icons.hourglass_bottom,
            background: bg,
            foreground: fg,
          ),
        if (order.rack.isNotEmpty)
          ActionChip(
            key: const Key('order-rack'),
            avatar: const Icon(Icons.shelves, size: 18),
            label: Text(l10n.orderRackLabel(order.rack)),
            tooltip: l10n.orderRackTitle,
            onPressed: editable ? () => _editRack(context, order) : null,
          )
        else if (editable)
          FilledButton.tonalIcon(
            key: const Key('order-set-rack'),
            onPressed: () => _editRack(context, order),
            icon: const Icon(Icons.shelves, size: 18),
            label: Text(l10n.orderSetRack),
          ),
      ],
    );
  }
}

Future<void> _editRack(BuildContext context, Order order) async {
  final cubit = context.read<OrderDetailCubit>();
  final recent = await cubit.recentRacks();
  if (!context.mounted) return;
  final rack = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _RackSheet(initial: order.rack, recent: recent),
  );
  if (rack != null && rack != order.rack) await cubit.setRack(rack);
}

class _RackSheet extends StatefulWidget {
  const new({required this.initial, required this.recent});

  final String initial;
  final List<String> recent;

  @override
  State<_RackSheet> createState() => _RackSheetState();
}

class _RackSheetState extends State<_RackSheet> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save([String? value]) =>
      Navigator.of(context).pop((value ?? _controller.text).trim());

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Space.md,
        0,
        Space.md,
        Space.md + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const FormIconBadge(Icons.shelves, size: 44),
              Space.gapMd,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.orderRackTitle,
                      style: context.text.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      l10n.orderRackHelp,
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
          TextField(
            key: const Key('rack-field'),
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: l10n.orderRackTitle,
              hintText: l10n.orderRackHint,
              prefixIcon: const Icon(Icons.shelves),
            ),
            onSubmitted: (_) => _save(),
          ),
          if (widget.recent.isNotEmpty) ...[
            Space.gapMd,
            Text(
              l10n.orderRackRecent,
              style: context.text.labelLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            Space.gapSm,
            Wrap(
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: [
                for (final rack in widget.recent)
                  ActionChip(
                    avatar: const Icon(Icons.history, size: 18),
                    label: Text(rack),
                    onPressed: () => _save(rack),
                  ),
              ],
            ),
          ],
          Space.gapLg,
          Row(
            children: [
              if (widget.initial.isNotEmpty)
                TextButton(
                  onPressed: () => _save(''),
                  child: Text(l10n.orderRackClear),
                ),
              const Spacer(),
              FilledButton(
                key: const Key('rack-save'),
                onPressed: _save,
                child: Text(l10n.actionSave),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const new({required this.label, required this.value, this.extra});

  final String label;
  final String value;
  final Widget? extra;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        label,
        style: context.text.labelSmall?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
      Text(value, style: context.text.titleSmall),
      ?extra,
    ],
  );
}

/// A piece with its stage track: tap a stage to move it there.
class _PieceProgress extends StatelessWidget {
  const new({
    required this.item,
    required this.enabled,
    required this.onStage,
    this.workerName,
  });

  final OrderItem item;

  /// The karigar stitching this piece, when one is assigned.
  final String? workerName;
  final bool enabled;
  final ValueChanged<ProductionStage> onStage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final colors = context.colors;
    final language = shop.language;
    final current = stageColor(context, item.stage);

    return Card(
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: Space.md),
          childrenPadding: const EdgeInsets.fromLTRB(
            Space.md,
            0,
            Space.md,
            Space.md,
          ),
          title: Text(
            '${item.garmentName}  ×${item.quantity}',
            style: context.text.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: Space.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    for (final stage in ProductionStage.values) ...[
                      Expanded(
                        child: Tooltip(
                          message: l10n.stage(stage),
                          child: InkWell(
                            onTap: enabled ? () => onStage(stage) : null,
                            borderRadius: Corners.smBorder,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: Space.sm,
                              ),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                height: 6,
                                decoration: BoxDecoration(
                                  color: stage.index <= item.stage.index
                                      ? current
                                      : colors.surfaceContainerHighest,
                                  borderRadius: Corners.smBorder,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (stage != ProductionStage.values.last)
                        const SizedBox(width: Space.xxs),
                    ],
                  ],
                ),
                Row(
                  children: [
                    Icon(
                      TailorIcons.stage(item.stage),
                      size: 16,
                      color: current,
                    ),
                    const SizedBox(width: Space.xs),
                    Text(
                      l10n.stage(item.stage),
                      style: context.text.labelLarge?.copyWith(color: current),
                    ),
                    const Spacer(),
                    if (enabled && item.stage.next != null)
                      TextButton.icon(
                        onPressed: () => onStage(item.stage.next!),
                        icon: const Icon(Icons.arrow_forward, size: 18),
                        label: Text(l10n.stage(item.stage.next!)),
                      ),
                  ],
                ),
                if (workerName case final name? when name.isNotEmpty)
                  Row(
                    children: [
                      Icon(
                        Icons.person_outline,
                        size: 16,
                        color: colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: Space.xs),
                      Expanded(
                        child: Text(
                          l10n.orderKarigar(name),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          children: [
            if (item.measurements.isNotEmpty)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Wrap(
                  spacing: Space.sm,
                  runSpacing: Space.sm,
                  children: [
                    for (final e in item.measurements.entries)
                      Chip(
                        visualDensity: VisualDensity.compact,
                        label: Text(
                          '${shop.catalog.field(e.key)?.name.resolve(language) ?? e.key}  '
                          '${shop.measure(e.value)}',
                        ),
                      ),
                  ],
                ),
              ),
            Space.gapSm,
            _Line(icon: Icons.straighten, text: l10n.fit(item.fit)),
            for (final e in item.styles.entries)
              if (StyleGroups.byKey[e.key] case final group?)
                _Line(
                  icon: Icons.design_services_outlined,
                  text:
                      '${group.name.resolve(language)}: '
                      '${group.option(e.value)?.name.resolve(language) ?? e.value}',
                ),
            _Line(
              icon: Icons.texture,
              text: [
                l10n.fabric(item.fabricSource),
                if (item.fabricNotes.isNotEmpty) item.fabricNotes,
              ].join(' · '),
            ),
            if (item.notes.isNotEmpty)
              _Line(icon: Icons.sticky_note_2_outlined, text: item.notes),
            _Line(
              icon: Icons.sell_outlined,
              text:
                  '${shop.money(item.unitPrice)} × ${item.quantity} = '
                  '${shop.money(item.total)}',
            ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const new({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Space.xxs + 1),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: context.colors.onSurfaceVariant),
        Space.gapSm,
        Expanded(child: Text(text, style: context.text.bodyMedium)),
      ],
    ),
  );
}

class _PaymentTile extends StatelessWidget {
  const new({required this.payment, required this.onDelete});

  final Payment payment;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final refund = payment.kind == PaymentKind.refund;
    final color = refund ? context.colors.error : context.palette.success;
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.12),
        child: Icon(TailorIcons.method(payment.method), color: color, size: 20),
      ),
      title: Text(
        '${refund ? '− ' : ''}${shop.money(payment.amount)}',
        style: context.text.titleSmall?.copyWith(color: color),
      ),
      subtitle: Text(
        [
          l10n.paymentKind(payment.kind),
          l10n.method(payment.method),
          shop.date(payment.paidAt),
          if (payment.note.isNotEmpty) payment.note,
        ].join(' · '),
      ),
      trailing: IconButton(
        tooltip: l10n.actionDelete,
        icon: const Icon(Icons.delete_outline),
        onPressed: onDelete,
      ),
    );
  }
}

class _ActionBar extends StatelessWidget {
  const new({required this.order, required this.isWorking});

  final Order order;
  final bool isWorking;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<OrderDetailCubit>();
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
              if (order.balance > 0) ...[
                Expanded(
                  flex: 2,
                  child: AppButton.secondary(
                    label: l10n.paymentReceive,
                    icon: Icons.payments_outlined,
                    onPressed: isWorking
                        ? null
                        : () => _receive(context, order, PaymentKind.payment),
                  ),
                ),
                Space.gapSm,
              ],
              Expanded(
                flex: 3,
                child: AppButton(
                  label: l10n.orderMarkDelivered,
                  icon: Icons.local_shipping_outlined,
                  isLoading: isWorking,
                  onPressed: () async {
                    if (order.balance > 0 &&
                        !await confirm(
                          context,
                          title: l10n.orderDeliverWithBalanceTitle,
                          message: l10n.orderDeliverWithBalanceMessage(
                            context.shopNow.money(order.balance),
                          ),
                          confirmLabel: l10n.orderMarkDelivered,
                          cancelLabel: l10n.actionBack,
                        )) {
                      return;
                    }
                    await cubit.markDelivered();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _whatsAppSheet(BuildContext context, Order order) async {
  final l10n = context.l10n;
  if (order.customerPhone.isEmpty) {
    context.showMessage(l10n.whatsAppMissing, isError: true);
    return;
  }
  final shop = context.shopNow;
  final kind = await showModalBottomSheet<OrderMessage>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.sm),
            child: Text(l10n.orderMsgTitle, style: context.text.titleLarge),
          ),
          for (final (kind, icon, label) in [
            (
              OrderMessage.confirmation,
              Icons.receipt_outlined,
              l10n.orderMsgConfirmLabel,
            ),
            (
              OrderMessage.ready,
              Icons.check_circle_outline,
              l10n.orderMsgReadyLabel,
            ),
            (
              OrderMessage.paymentReminder,
              Icons.payments_outlined,
              l10n.orderMsgPaymentLabel,
            ),
            (
              OrderMessage.thanks,
              Icons.favorite_outline,
              l10n.orderMsgThanksLabel,
            ),
          ])
            ListTile(
              leading: Icon(icon),
              title: Text(label),
              onTap: () => Navigator.pop(context, kind),
            ),
          Space.gapSm,
        ],
      ),
    ),
  );
  if (kind == null || !context.mounted) return;
  final text = orderMessageText(kind, order, l10n, shop);
  final opened = await ContactLauncher.whatsApp(
    order.customerPhone,
    text,
    dialCode: CountryPreset.byCode(shop.profile.countryCode)?.dialCode ?? '',
  );
  if (!opened && context.mounted) {
    context.showMessage(l10n.openFailed, isError: true);
  }
}

Future<void> _invoiceSheet(
  BuildContext context,
  Order order,
  List<Payment> payments,
) async {
  final l10n = context.l10n;
  final shop = context.shopNow;
  final choice = await showModalBottomSheet<(PaperSize, bool)>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.sm),
            child: Text(l10n.invoiceTitle, style: context.text.titleLarge),
          ),
          ListTile(
            leading: const Icon(Icons.share_outlined),
            title: Text(l10n.invoiceShare),
            subtitle: Text(l10n.invoiceShareHint),
            onTap: () => Navigator.pop(context, (PaperSize.a4, true)),
          ),
          const Divider(),
          for (final (size, label) in [
            (PaperSize.a4, l10n.invoicePrintA4),
            (PaperSize.a5, l10n.invoicePrintA5),
            (PaperSize.thermal80, l10n.invoicePrintThermal),
          ])
            ListTile(
              leading: Icon(
                size == PaperSize.thermal80
                    ? Icons.receipt_outlined
                    : Icons.print_outlined,
              ),
              title: Text(label),
              onTap: () => Navigator.pop(context, (size, false)),
            ),
          Space.gapSm,
        ],
      ),
    ),
  );
  if (choice == null || !context.mounted) return;
  final (size, share) = choice;
  final format = InvoiceFormat(
    l10n: l10n,
    money: shop.money,
    date: shop.date,
    language: shop.language,
  );
  try {
    final bytes = await buildInvoicePdf(
      order: order,
      payments: payments,
      shop: shop.profile,
      format: format,
      size: size,
    );
    if (share) {
      await Printing.sharePdf(bytes: bytes, filename: '${order.number}.pdf');
    } else {
      await Printing.layoutPdf(
        name: order.number,
        format: PdfKit.format(size),
        onLayout: (_) async => bytes,
      );
    }
  } on Object {
    if (context.mounted) context.showMessage(l10n.invoiceFailed, isError: true);
  }
}

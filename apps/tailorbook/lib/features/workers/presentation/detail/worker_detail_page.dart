import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../../../core/domain/entities/business_profile.dart';
import '../../../../core/domain/entities/worker.dart';
import '../../../../core/presentation/routes.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../core/presentation/util/contact_launcher.dart';
import '../../../../core/presentation/widgets/tailor_widgets.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/presentation/failure_message.dart';
import '../slip/worker_slip.dart';
import '../widgets/worker_labels.dart';
import '../widgets/worker_widgets.dart';
import 'worker_detail_cubit.dart';
import 'worker_entry_sheet.dart';
import 'worker_period.dart';

/// One karigar's sheet: what's owed, work in hand, work done, payments.
class WorkerDetailPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<WorkerDetailCubit, WorkerDetailState>(
      listenWhen: (p, c) => c.failure != null && p.failure != c.failure,
      listener: (context, state) =>
          context.showMessage(state.failure!.localized(l10n), isError: true),
      builder: (context, state) {
        final worker = state.worker;
        return Scaffold(
          appBar: AppBar(
            title: Text(worker?.name ?? l10n.workersTitle),
            actions: [
              if (worker != null && state.status == WorkerDetailStatus.ready)
                IconButton(
                  tooltip: l10n.workerShareSlip,
                  icon: const Icon(Icons.ios_share),
                  onPressed: () => _share(context, state),
                ),
              if (worker != null)
                IconButton(
                  tooltip: l10n.actionEdit,
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () =>
                      context.push(AppRoutes.workerEdit(worker.id)),
                ),
            ],
          ),
          body: switch (state.status) {
            WorkerDetailStatus.loading => const LoadingView(),
            WorkerDetailStatus.notFound => EmptyView(
              icon: Icons.person_off_outlined,
              title: l10n.errorNotFound,
            ),
            WorkerDetailStatus.failure when worker == null => ErrorView(
              title: l10n.errorStorage,
            ),
            _ => _Body(state: state),
          },
          bottomNavigationBar: worker == null
              ? null
              : SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      Space.md,
                      Space.sm,
                      Space.md,
                      Space.md,
                    ),
                    child: AppButton(
                      label: l10n.workerPay,
                      icon: Icons.payments_outlined,
                      expand: true,
                      onPressed: () => _pay(context, state),
                    ),
                  ),
                ),
        );
      },
    );
  }

  void _pay(BuildContext context, WorkerDetailState state) {
    final cubit = context.read<WorkerDetailCubit>();
    showWorkerEntrySheet(
      context,
      workerId: state.worker!.id,
      balance: state.balance,
      now: cubit.now,
      onSave: cubit.addEntry,
    ).ignore();
  }

  void _share(BuildContext context, WorkerDetailState state) {
    final l10n = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.chat_outlined),
              title: Text(l10n.workerSlipWhatsApp),
              subtitle: Text(l10n.workerSlipWhatsAppHint),
              onTap: () {
                Navigator.of(sheet).pop();
                _sendWhatsApp(context, state).ignore();
              },
            ),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf_outlined),
              title: Text(l10n.workerSlipPdf),
              subtitle: Text(l10n.workerSlipPdfHint),
              onTap: () {
                Navigator.of(sheet).pop();
                _sharePdf(context, state).ignore();
              },
            ),
            Space.gapSm,
          ],
        ),
      ),
    ).ignore();
  }

  Future<void> _sendWhatsApp(
    BuildContext context,
    WorkerDetailState state,
  ) async {
    final shop = context.shopNow;
    final l10n = context.l10n;
    final text = buildWorkerSlipText(
      shop.profile.name,
      slipContent(context, state),
    );
    final ok = await ContactLauncher.whatsApp(
      state.worker!.phone,
      text,
      dialCode: CountryPreset.byCode(shop.profile.countryCode)?.dialCode ?? '',
    );
    if (!ok && context.mounted) {
      context.showMessage(l10n.openFailed, isError: true);
    }
  }

  Future<void> _sharePdf(BuildContext context, WorkerDetailState state) async {
    final l10n = context.l10n;
    final shop = context.shopNow;
    final content = slipContent(context, state);
    try {
      final bytes = await buildWorkerSlipPdf(shop.profile, content);
      final name = state.worker!.name
          .toLowerCase()
          .replaceAll(RegExp('[^a-z0-9]+'), '-')
          .replaceAll(RegExp(r'^-|-$'), '');
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'slip-${name.isEmpty ? 'karigar' : name}.pdf',
      );
    } on Object catch (_) {
      if (context.mounted) {
        context.showMessage(l10n.workerSlipFailed, isError: true);
      }
    }
  }
}

/// "14 Dec – 20 Dec 2026", or "All time".
String periodText(BuildContext context, WorkerDetailState state) {
  final shop = context.shopNow;
  final (from, to) = (state.from, state.to);
  if (from == null || to == null) return context.l10n.period(state.period);
  final last = to.subtract(const Duration(hours: 12));
  return '${shop.shortDate(from)} – ${shop.date(last)}';
}

/// Everything the slip says, translated and formatted.
WorkerSlipContent slipContent(BuildContext context, WorkerDetailState state) {
  final l10n = context.l10n;
  final shop = context.shopNow;
  final s = state.summary;
  String signed(int v) => v < 0 ? '−${shop.money(-v)}' : shop.money(v);
  return (
    title: l10n.workerSlipTitle,
    heading: l10n.workerSlipHeading(state.worker!.name),
    periodLabel: l10n.workerSlipPeriod,
    period: '${l10n.period(state.period)} · ${periodText(context, state)}',
    piecesTitle: l10n.workerPieces(s.pieces),
    garmentHeader: l10n.workerSlipGarment,
    qtyHeader: l10n.workerSlipQty,
    rateHeader: l10n.workerSlipRate,
    amountHeader: l10n.workerSlipAmount,
    lines: [
      for (final line in state.slipLines)
        (
          shop.catalog.garment(line.garmentKey)?.name.resolve(shop.language) ??
              line.garmentName,
          '${line.quantity}',
          shop.money(line.rate),
          shop.money(line.amount),
        ),
    ],
    totals: [
      (l10n.workerSummaryEarned, shop.money(s.earned)),
      if (s.bonus > 0) (l10n.workerSummaryBonus, '+${shop.money(s.bonus)}'),
      if (s.advances > 0)
        (l10n.workerSummaryAdvances, '−${shop.money(s.advances)}'),
      if (s.payouts > 0)
        (l10n.workerSummaryPayouts, '−${shop.money(s.payouts)}'),
      if (s.deductions > 0)
        (l10n.workerSummaryDeductions, '−${shop.money(s.deductions)}'),
    ],
    net: (l10n.workerSummaryNet, signed(s.net)),
    paymentsTitle: l10n.workerPaymentsTitle,
    payments: [
      for (final e in state.entries)
        (
          shop.shortDate(e.at),
          [l10n.entryKind(e.kind), if (e.note.isNotEmpty) e.note].join(' · '),
          signed(e.kind.signed(e.amount)),
        ),
    ],
    balance: (l10n.workerSlipBalance, _balanceText(context, state.balance)),
    footer: l10n.workerSlipFooter,
  );
}

String _balanceText(BuildContext context, int balance) {
  final l10n = context.l10n;
  final shop = context.shopNow;
  return balance > 0
      ? l10n.workerToPay(shop.money(balance))
      : balance < 0
      ? l10n.workerAdvanceBalance(shop.money(-balance))
      : l10n.workerSettled;
}

class _Body extends StatelessWidget {
  const new({required this.state});

  final WorkerDetailState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        Space.md,
        Space.sm,
        Space.md,
        Space.lg,
      ),
      children: [
        _Header(account: state.account!),
        Space.gapMd,
        _PeriodChips(selected: state.period),
        Space.gapSm,
        _SummaryCard(state: state),
        WorkerSection(
          title: l10n.workerInHandTitle,
          icon: Icons.content_cut,
          trailing: _CountBadge(state.inHand.fold(0, (n, j) => n + j.quantity)),
          children: [
            if (state.inHand.isEmpty) SectionEmpty(l10n.workerInHandEmpty),
            for (final (i, job) in state.inHand.indexed) ...[
              if (i > 0) const Divider(height: 1),
              _JobTile(job: job, now: context.read<WorkerDetailCubit>().now),
            ],
          ],
        ),
        WorkerSection(
          title: l10n.workerDoneTitle,
          icon: Icons.check_circle_outline,
          trailing: _CountBadge(state.summary.pieces),
          children: [
            if (state.done.isEmpty) SectionEmpty(l10n.workerDoneEmpty),
            for (final (i, job) in state.done.indexed) ...[
              if (i > 0) const Divider(height: 1),
              _JobTile(job: job, now: context.read<WorkerDetailCubit>().now),
            ],
          ],
        ),
        WorkerSection(
          title: l10n.workerPaymentsTitle,
          icon: Icons.receipt_long_outlined,
          children: [
            if (state.entries.isEmpty) SectionEmpty(l10n.workerPaymentsEmpty),
            for (final (i, entry) in state.entries.indexed) ...[
              if (i > 0) const Divider(height: 1),
              _EntryTile(entry: entry),
            ],
          ],
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const new({required this.account});

  final WorkerAccount account;

  Future<void> _call(BuildContext context) async {
    final ok = await ContactLauncher.call(account.worker.phone);
    if (!ok && context.mounted) {
      context.showMessage(context.l10n.openFailed, isError: true);
    }
  }

  Future<void> _whatsApp(BuildContext context) async {
    final shop = context.shopNow;
    final ok = await ContactLauncher.whatsApp(
      account.worker.phone,
      '',
      dialCode: CountryPreset.byCode(shop.profile.countryCode)?.dialCode ?? '',
    );
    if (!ok && context.mounted) {
      context.showMessage(context.l10n.openFailed, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final worker = account.worker;
    final balance = account.balance;
    final color = balanceColor(context, balance);
    final muted = context.text.bodyMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Space.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CustomerAvatar(name: worker.name, radius: 26),
                Space.gapMd,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        worker.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (worker.skill.isNotEmpty)
                        Text(
                          worker.skill,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: muted,
                        ),
                      if (!worker.isActive)
                        Text(l10n.workerInactive, style: muted),
                    ],
                  ),
                ),
              ],
            ),
            if (worker.phone.isNotEmpty) ...[
              Space.gapMd,
              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () => _call(context),
                      icon: const Icon(Icons.call_outlined),
                      label: Text(l10n.actionCall),
                    ),
                  ),
                  Space.gapSm,
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () => _whatsApp(context),
                      icon: const Icon(Icons.chat_outlined),
                      label: Text(l10n.actionWhatsApp),
                    ),
                  ),
                ],
              ),
            ],
            Space.gapMd,
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.md,
                vertical: Space.sm + Space.xs,
              ),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: Corners.mdBorder,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          balance > 0
                              ? l10n.workerBalanceOwed
                              : balance < 0
                              ? l10n.workerBalanceAdvance
                              : l10n.workerBalanceSettled,
                          style: context.text.labelLarge?.copyWith(
                            color: color,
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            shop.money(balance.abs()),
                            style: context.text.headlineMedium?.copyWith(
                              color: color,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        l10n.workerInHandCount(account.piecesInHand),
                        style: context.text.labelMedium,
                      ),
                      Text(
                        l10n.workerDoneCount(account.piecesDone),
                        style: context.text.labelMedium,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PeriodChips extends StatelessWidget {
  const new({required this.selected});

  final WorkerPeriod selected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<WorkerDetailCubit>();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final period in WorkerPeriod.values)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: Space.sm),
              child: ChoiceChip(
                label: Text(l10n.period(period)),
                selected: period == selected,
                onSelected: (_) => cubit.selectPeriod(period),
              ),
            ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const new({required this.state});

  final WorkerDetailState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final s = state.summary;
    final muted = context.text.bodyMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    Widget row(String label, String value, {Color? color}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.xxs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: muted)),
          Text(
            value,
            style: context.text.bodyLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
    final net = s.net;
    return WorkerSection(
      title: periodText(context, state),
      icon: Icons.date_range_outlined,
      children: [
        row(l10n.workerSummaryPieces, '${s.pieces}'),
        row(l10n.workerSummaryEarned, shop.money(s.earned)),
        if (s.bonus > 0)
          row(
            l10n.workerSummaryBonus,
            '+${shop.money(s.bonus)}',
            color: entryColor(context, WorkerEntryKind.bonus),
          ),
        if (s.advances > 0)
          row(l10n.workerSummaryAdvances, '−${shop.money(s.advances)}'),
        if (s.payouts > 0)
          row(l10n.workerSummaryPayouts, '−${shop.money(s.payouts)}'),
        if (s.deductions > 0)
          row(
            l10n.workerSummaryDeductions,
            '−${shop.money(s.deductions)}',
            color: context.colors.error,
          ),
        const Divider(),
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.workerSummaryNet,
                style: context.text.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              net < 0 ? '−${shop.money(-net)}' : shop.money(net),
              style: context.text.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                color: net < 0 ? context.colors.error : null,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CountBadge extends StatelessWidget {
  const new(this.count);

  final int count;

  @override
  Widget build(BuildContext context) => Pill(
    label: '$count',
    background: context.colors.secondaryContainer,
    foreground: context.colors.onSecondaryContainer,
  );
}

class _JobTile extends StatelessWidget {
  const new({required this.job, required this.now});

  final WorkerJob job;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final shop = context.shop;
    final name =
        shop.catalog.garment(job.garmentKey)?.name.resolve(shop.language) ??
        job.garmentName;
    final title = job.quantity > 1 ? '$name  ×${job.quantity}' : name;
    final muted = context.text.bodySmall?.copyWith(
      color: context.colors.onSurfaceVariant,
    );
    return InkWell(
      onTap: () => context.push(AppRoutes.order(job.orderId)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.sm),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    [
                      job.orderNumber,
                      job.customerName,
                      if (job.isStitched && job.stitchedAt != null)
                        shop.shortDate(job.stitchedAt!),
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                ],
              ),
            ),
            Space.gapSm,
            if (job.isStitched)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    shop.money(job.amount),
                    style: context.text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (job.quantity > 1)
                    Text(
                      '${job.quantity} × ${shop.money(job.rate)}',
                      style: muted,
                    ),
                ],
              )
            else
              DueLabel(dueAt: job.dueAt, now: now),
          ],
        ),
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const new({required this.entry});

  final WorkerEntry entry;

  Future<bool> _confirmDelete(BuildContext context) {
    final l10n = context.l10n;
    return confirm(
      context,
      title: l10n.workerEntryDeleteTitle,
      message: l10n.workerEntryDeleteMessage,
      confirmLabel: l10n.actionDelete,
      cancelLabel: l10n.actionCancel,
      isDestructive: true,
    );
  }

  Future<void> _delete(BuildContext context) async {
    final cubit = context.read<WorkerDetailCubit>();
    final l10n = context.l10n;
    if (!await _confirmDelete(context)) return;
    await cubit.deleteEntry(entry.id);
    if (context.mounted) context.showMessage(l10n.workerEntryDeleted);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final color = entryColor(context, entry.kind);
    final signed = entry.kind.signed(entry.amount);
    final cubit = context.read<WorkerDetailCubit>();
    return Dismissible(
      key: ValueKey('entry-${entry.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => _confirmDelete(context),
      onDismissed: (_) {
        cubit.deleteEntry(entry.id).ignore();
        context.showMessage(l10n.workerEntryDeleted);
      },
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: Space.md),
        color: context.colors.errorContainer,
        child: Icon(
          Icons.delete_outline,
          color: context.colors.onErrorContainer,
        ),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        onLongPress: () => _delete(context),
        leading: CircleAvatar(
          radius: 18,
          backgroundColor: color.withValues(alpha: 0.14),
          foregroundColor: color,
          child: Icon(entryIcon(entry.kind), size: 18),
        ),
        title: Text(
          l10n.entryKind(entry.kind),
          style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          style: context.text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
          [
            shop.weekdayDate(entry.at),
            if (entry.note.isNotEmpty) entry.note,
          ].join(' · '),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Text(
          signed < 0 ? '−${shop.money(-signed)}' : '+${shop.money(signed)}',
          style: context.text.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: signed > 0 ? color : null,
          ),
        ),
      ),
    );
  }
}

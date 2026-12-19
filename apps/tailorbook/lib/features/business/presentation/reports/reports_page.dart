import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../../../core/presentation/labels.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../core/presentation/theme/tailor_theme.dart';
import '../../../../core/presentation/widgets/tailor_widgets.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/presentation/failure_message.dart';
import 'report_pdf.dart';
import 'report_summary.dart';
import 'reports_cubit.dart';

class ReportsPage extends StatefulWidget {
  const new({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  bool _exporting = false;

  String _periodName(AppLocalizations l10n, ReportPeriod p) => switch (p) {
    ReportPeriod.thisMonth => l10n.reportsThisMonth,
    ReportPeriod.lastMonth => l10n.reportsLastMonth,
    ReportPeriod.last3Months => l10n.reportsLast3Months,
    ReportPeriod.thisYear => l10n.reportsThisYear,
  };

  String _rangeLabel(ReportRange r, String language) {
    final f = DateFormat.yMMMd(language);
    return '${f.format(r.start)} – '
        '${f.format(r.end.subtract(const Duration(days: 1)))}';
  }

  Future<void> _export(ReportSummary s) async {
    final l10n = context.l10n;
    final shop = context.shopNow;
    setState(() => _exporting = true);
    try {
      final bytes = await buildReportPdf(shop.profile, (
        title: l10n.reportsTitle,
        periodLabel: _rangeLabel(s.range, shop.language),
        headline: [
          (l10n.reportsRevenue, shop.money(s.revenue)),
          (l10n.reportsExpenses, shop.money(s.expenses)),
          (l10n.reportsProfit, shop.money(s.profit)),
          (l10n.reportsBookedValue, shop.money(s.bookedValue)),
          (l10n.reportsOrdersBooked, '${s.ordersBooked}'),
          (l10n.reportsOrdersDelivered, '${s.ordersDelivered}'),
          (l10n.reportsOutstanding, shop.money(s.outstanding)),
          (l10n.reportsPieces, '${s.piecesBooked}'),
        ],
        garmentsTitle: l10n.reportsTopGarments,
        garments: [
          for (final g in s.topGarments.take(10))
            (_garmentName(g), '${g.pieces}', shop.money(g.revenue)),
        ],
        methodsTitle: l10n.reportsByMethod,
        methods: [
          for (final (m, amount) in s.byMethod)
            (l10n.method(m), shop.money(amount)),
        ],
        expensesTitle: l10n.reportsExpensesByCategory,
        expenses: [
          for (final (c, amount) in s.expensesByCategory)
            (l10n.expense(c), shop.money(amount)),
        ],
        footer: l10n.reportsPdfFooter,
      ));
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'report-${DateFormat('yyyy-MM').format(s.range.start)}.pdf',
      );
    } on Object catch (_) {
      if (mounted) context.showMessage(l10n.reportsExportFailed, isError: true);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  String _garmentName(GarmentCount g) {
    final shop = context.shopNow;
    return shop.catalog.garment(g.key)?.name.resolve(shop.language) ?? g.name;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final state = context.watch<ReportsCubit>().state;
    final s = state.summary;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.reportsTitle),
        actions: [
          if (_exporting)
            const Padding(
              padding: EdgeInsets.all(Space.md),
              child: SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              tooltip: l10n.reportsExport,
              icon: const Icon(Icons.picture_as_pdf_outlined),
              onPressed: state.status == ReportsStatus.ready
                  ? () => _export(s)
                  : null,
            ),
        ],
      ),
      body: Center(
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
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final p in ReportPeriod.values) ...[
                      ChoiceChip(
                        label: Text(_periodName(l10n, p)),
                        selected: s.range.period == p,
                        onSelected: (_) =>
                            context.read<ReportsCubit>().select(p),
                      ),
                      Space.gapSm,
                    ],
                  ],
                ),
              ),
              Space.gapXs,
              Text(
                _rangeLabel(s.range, shop.language),
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              Space.gapMd,
              switch (state.status) {
                ReportsStatus.loading => const Padding(
                  padding: EdgeInsets.all(Space.xl),
                  child: LoadingView(),
                ),
                ReportsStatus.failure => ErrorView(
                  title: l10n.errorStorage,
                  message: state.failure!.localized(l10n),
                ),
                ReportsStatus.ready => _ReportBody(
                  summary: s,
                  garmentName: _garmentName,
                ),
              },
            ],
          ),
        ),
      ),
    );
  }
}

class _ReportBody extends StatelessWidget {
  const new({required this.summary, required this.garmentName});

  final ReportSummary summary;
  final String Function(GarmentCount) garmentName;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final s = summary;
    final palette = context.palette;
    final colors = context.colors;
    final maxPieces = s.topGarments.isEmpty ? 1 : s.topGarments.first.pieces;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ProfitCard(summary: s),
        Space.gapMd,
        LayoutBuilder(
          builder: (context, c) {
            final width = (c.maxWidth - Space.sm) / 2;
            return Wrap(
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: [
                for (final (icon, label, value, tone) in [
                  (
                    Icons.shopping_bag_outlined,
                    l10n.reportsOrdersBooked,
                    '${s.ordersBooked}',
                    colors.primary,
                  ),
                  (
                    Icons.local_shipping_outlined,
                    l10n.reportsOrdersDelivered,
                    '${s.ordersDelivered}',
                    palette.success,
                  ),
                  (
                    Icons.request_quote_outlined,
                    l10n.reportsBookedValue,
                    shop.money(s.bookedValue),
                    palette.info,
                  ),
                  (
                    Icons.account_balance_wallet_outlined,
                    l10n.reportsOutstanding,
                    shop.money(s.outstanding),
                    palette.warning,
                  ),
                ])
                  SizedBox(
                    width: width,
                    child: KpiTile(
                      icon: icon,
                      label: label,
                      value: value,
                      tone: tone,
                    ),
                  ),
              ],
            );
          },
        ),
        Space.gapLg,
        SectionHeader(l10n.reportsTopGarments),
        if (s.topGarments.isEmpty)
          _Empty(text: l10n.reportsNoOrders)
        else
          Card(
            child: Padding(
              padding: const EdgeInsets.all(Space.md),
              child: Column(
                children: [
                  for (final g in s.topGarments.take(8)) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            garmentName(g),
                            style: context.text.bodyMedium,
                          ),
                        ),
                        Text(
                          l10n.commonPieces(g.pieces),
                          style: context.text.labelLarge,
                        ),
                      ],
                    ),
                    Space.gapXs,
                    ClipRRect(
                      borderRadius: Corners.smBorder,
                      child: LinearProgressIndicator(
                        value: g.pieces / maxPieces,
                        minHeight: 6,
                      ),
                    ),
                    Space.gapSm,
                  ],
                ],
              ),
            ),
          ),
        Space.gapLg,
        SectionHeader(l10n.reportsByMethod),
        if (s.byMethod.isEmpty)
          _Empty(text: l10n.reportsNoPayments)
        else
          Card(
            child: Column(
              children: [
                for (final (m, amount) in s.byMethod)
                  ListTile(
                    leading: Icon(TailorIcons.method(m)),
                    title: Text(l10n.method(m)),
                    trailing: Text(
                      shop.money(amount),
                      style: context.text.titleSmall,
                    ),
                  ),
              ],
            ),
          ),
        Space.gapLg,
        SectionHeader(l10n.reportsExpensesByCategory),
        if (s.expensesByCategory.isEmpty)
          _Empty(text: l10n.expensesEmpty)
        else
          Card(
            child: Column(
              children: [
                for (final (c, amount) in s.expensesByCategory)
                  ListTile(
                    leading: Icon(TailorIcons.expense(c)),
                    title: Text(l10n.expense(c)),
                    trailing: Text(
                      shop.money(amount),
                      style: context.text.titleSmall,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ProfitCard extends StatelessWidget {
  const new({required this.summary});

  final ReportSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final palette = context.palette;
    const onHero = Colors.white;
    final s = summary;

    Widget figure(String label, int amount) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: context.text.bodySmall?.copyWith(
              color: onHero.withValues(alpha: 0.75),
            ),
          ),
          Text(
            shop.money(amount),
            style: context.text.titleMedium?.copyWith(color: onHero),
          ),
        ],
      ),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: Corners.lgBorder,
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [palette.heroStart, palette.heroEnd],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Space.md + Space.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.reportsProfit,
              style: context.text.bodyMedium?.copyWith(
                color: onHero.withValues(alpha: 0.8),
              ),
            ),
            Text(
              shop.money(s.profit),
              style: context.text.displaySmall?.copyWith(
                color: onHero,
                fontWeight: FontWeight.w700,
              ),
            ),
            Space.gapMd,
            Row(
              children: [
                figure(l10n.reportsRevenue, s.revenue),
                figure(l10n.reportsExpenses, s.expenses),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: Space.md),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: context.text.bodyMedium?.copyWith(
        color: context.colors.onSurfaceVariant,
      ),
    ),
  );
}

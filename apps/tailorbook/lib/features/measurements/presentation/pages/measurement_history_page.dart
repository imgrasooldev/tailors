import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/catalog/measurement_fields.dart';
import '../../../../core/domain/entities/measurement.dart';
import '../../../../core/presentation/format/measure_format.dart';
import '../../../../core/presentation/labels.dart';
import '../../../../core/presentation/routes.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../core/presentation/theme/tailor_theme.dart';
import '../../../../core/presentation/widgets/tailor_widgets.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/presentation/failure_message.dart';
import '../history/measurement_history_cubit.dart';
import '../share/measurement_sheet.dart';
import '../share/share_actions.dart';

/// Every version of one garment's measurements, with side-by-side
/// comparison of any two and sharing / printing of any one.
class MeasurementHistoryPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final state = context.watch<MeasurementHistoryCubit>().state;
    final garment = shop.catalog.garment(state.garmentKey);
    final garmentName =
        garment?.name.resolve(shop.language) ?? state.garmentKey;
    final customer = state.customer;
    final fields = garment == null
        ? [
            for (final key in {for (final r in state.records) ...r.values.keys})
              ?shop.catalog.field(key),
          ]
        : shop.catalog.fieldsOf(garment);

    MeasurementSheet? sheetFor(MeasurementRecord record) {
      if (customer == null) return null;
      final index = state.records.indexOf(record);
      return MeasurementSheet(
        shop: shop.profile,
        customer: customer,
        garmentName: garmentName,
        fields: fields,
        record: record,
        previous: index >= 0 && index + 1 < state.records.length
            ? state.records[index + 1]
            : null,
        language: shop.language,
        l10n: l10n,
      );
    }

    return BlocListener<MeasurementHistoryCubit, MeasurementHistoryState>(
      listenWhen: (p, c) => c.failure != null && p.failure != c.failure,
      listener: (context, state) =>
          context.showMessage(state.failure!.localized(l10n), isError: true),
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(garmentName),
              if (customer != null)
                Text(
                  '${customer.name} · ${customer.code}',
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          actions: [
            if (state.latest case final latest?)
              IconButton(
                tooltip: l10n.actionShare,
                icon: const Icon(Icons.ios_share),
                onPressed: () {
                  if (sheetFor(latest) case final sheet?) {
                    unawaited(showMeasurementShareSheet(context, sheet));
                  }
                },
              ),
          ],
        ),
        floatingActionButton: customer == null
            ? null
            : FloatingActionButton.extended(
                heroTag: 'measure-history-fab',
                onPressed: () => context.push(
                  AppRoutes.measurementNew(
                    customer.id,
                    garmentKey: state.garmentKey,
                  ),
                ),
                icon: const Icon(Icons.straighten),
                label: Text(l10n.measureNewVersion),
              ),
        body: switch (state.status) {
          MeasurementHistoryStatus.loading => const LoadingView(),
          MeasurementHistoryStatus.failure => ErrorView(
            title: l10n.errorStorage,
          ),
          _ when state.records.isEmpty => EmptyView(
            icon: Icons.straighten,
            title: l10n.measureHistoryEmpty,
          ),
          _ => Center(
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
                  if (state.comparison case (final older, final newer))
                    _CompareCard(older: older, newer: newer, fields: fields)
                  else if (state.records.length > 1)
                    Padding(
                      padding: const EdgeInsets.only(bottom: Space.sm),
                      child: Text(
                        l10n.measureCompareHint,
                        style: context.text.bodyMedium?.copyWith(
                          color: context.colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  SectionHeader(l10n.measureVersions(state.records.length)),
                  for (final (i, record) in state.records.indexed) ...[
                    _VersionCard(
                      record: record,
                      fields: fields,
                      isLatest: i == 0,
                      selected: state.selected.contains(record.id),
                      canCompare: state.records.length > 1,
                      onShare: () {
                        if (sheetFor(record) case final sheet?) {
                          unawaited(showMeasurementShareSheet(context, sheet));
                        }
                      },
                    ),
                    Space.gapSm,
                  ],
                ],
              ),
            ),
          ),
        },
      ),
    );
  }
}

class _CompareCard extends StatelessWidget {
  const new({required this.older, required this.newer, required this.fields});

  final MeasurementRecord older;
  final MeasurementRecord newer;
  final List<MeasurementField> fields;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final format = MeasureFormat(shop.unit);
    final deltas = newer.differencesFrom(older);
    final rows = fields
        .where(
          (f) => older.values[f.key] != null || newer.values[f.key] != null,
        )
        .toList();
    final header = context.text.labelMedium?.copyWith(
      color: context.colors.onSurfaceVariant,
      fontWeight: FontWeight.w700,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Space.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.compare_arrows, color: context.colors.primary),
                Space.gapSm,
                Expanded(
                  child: Text(
                    l10n.measureCompare,
                    style: context.text.titleMedium,
                  ),
                ),
                if (deltas.isEmpty)
                  Pill(
                    label: l10n.measureNoChanges,
                    background: context.palette.successContainer,
                    foreground: context.palette.success,
                  )
                else
                  Pill(
                    label: l10n.measureChangedCount(deltas.length),
                    background: context.palette.warningContainer,
                    foreground: context.palette.warning,
                  ),
              ],
            ),
            Space.gapMd,
            Table(
              columnWidths: const {
                0: FlexColumnWidth(2.2),
                1: FlexColumnWidth(),
                2: FlexColumnWidth(),
                3: FlexColumnWidth(),
              },
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              children: [
                TableRow(
                  children: [
                    Text(l10n.measureField, style: header),
                    Text(
                      shop.shortDate(older.takenAt),
                      style: header,
                      textAlign: TextAlign.end,
                    ),
                    Text(
                      shop.shortDate(newer.takenAt),
                      style: header,
                      textAlign: TextAlign.end,
                    ),
                    Text('Δ', style: header, textAlign: TextAlign.end),
                  ],
                ),
                for (final f in rows)
                  TableRow(
                    decoration: deltas.containsKey(f.key)
                        ? BoxDecoration(
                            color: context.palette.warningContainer.withValues(
                              alpha: 0.5,
                            ),
                          )
                        : null,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: Space.xs + 2,
                        ),
                        child: Text(f.name.resolve(shop.language)),
                      ),
                      _Num(older.values[f.key], format),
                      _Num(newer.values[f.key], format, bold: true),
                      Text(
                        deltas[f.key] == null
                            ? ''
                            : format.formatDelta(deltas[f.key]!),
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          color: context.palette.warning,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Num extends StatelessWidget {
  const new(this.value, this.format, {this.bold = false});

  final double? value;
  final MeasureFormat format;
  final bool bold;

  @override
  Widget build(BuildContext context) => Text(
    value == null ? '—' : format.format(value!),
    textAlign: TextAlign.end,
    style: bold ? const TextStyle(fontWeight: FontWeight.w700) : null,
  );
}

class _VersionCard extends StatelessWidget {
  const new({
    required this.record,
    required this.fields,
    required this.isLatest,
    required this.selected,
    required this.canCompare,
    required this.onShare,
  });

  final MeasurementRecord record;
  final List<MeasurementField> fields;
  final bool isLatest;
  final bool selected;
  final bool canCompare;
  final VoidCallback onShare;

  Future<void> _delete(BuildContext context) async {
    final l10n = context.l10n;
    final cubit = context.read<MeasurementHistoryCubit>();
    final yes = await confirm(
      context,
      title: l10n.measureDeleteTitle,
      message: l10n.measureDeleteMessage,
      confirmLabel: l10n.actionDelete,
      cancelLabel: l10n.actionCancel,
      isDestructive: true,
    );
    if (yes) await cubit.delete(record.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final colors = context.colors;
    final format = MeasureFormat(shop.unit);
    final values = [
      for (final f in fields)
        if (record.values[f.key] case final v?)
          '${f.name.resolve(shop.language)} ${format.format(v)}',
    ];

    return Card(
      color: selected ? colors.primaryContainer.withValues(alpha: 0.45) : null,
      child: InkWell(
        onTap: canCompare
            ? () => context.read<MeasurementHistoryCubit>().toggle(record.id)
            : null,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            Space.xs,
            Space.sm,
            Space.xs,
            Space.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (canCompare)
                    Checkbox(
                      value: selected,
                      semanticLabel: l10n.measureSelectToCompare,
                      onChanged: (_) => context
                          .read<MeasurementHistoryCubit>()
                          .toggle(record.id),
                    )
                  else
                    const SizedBox(width: Space.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                '${shop.date(record.takenAt)} · ${shop.time(record.takenAt)}',
                                style: context.text.titleSmall,
                              ),
                            ),
                            if (isLatest) ...[
                              Space.gapSm,
                              Pill(
                                label: l10n.measureCurrent,
                                background: context.palette.successContainer,
                                foreground: context.palette.success,
                              ),
                            ],
                          ],
                        ),
                        Text(
                          '${l10n.fit(record.fit)} · ${l10n.measureFieldCount(record.values.length)}',
                          style: context.text.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: l10n.measureMore,
                    onSelected: (value) => switch (value) {
                      'share' => onShare(),
                      'copy' => context.push(
                        AppRoutes.measurementNew(
                          record.customerId,
                          fromId: record.id,
                        ),
                      ),
                      _ => _delete(context),
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'share',
                        child: ListTile(
                          leading: const Icon(Icons.ios_share),
                          title: Text(l10n.actionShare),
                        ),
                      ),
                      PopupMenuItem(
                        value: 'copy',
                        child: ListTile(
                          leading: const Icon(Icons.content_copy),
                          title: Text(l10n.measureStartFromThis),
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: ListTile(
                          leading: Icon(
                            Icons.delete_outline,
                            color: colors.error,
                          ),
                          title: Text(l10n.actionDelete),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: Space.sm + Space.xs,
                  end: Space.sm,
                ),
                child: Text(
                  values.join('  ·  '),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.bodySmall,
                ),
              ),
              if (record.notes.isNotEmpty)
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: Space.sm + Space.xs,
                    top: Space.xs,
                  ),
                  child: Text(
                    record.notes,
                    style: context.text.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

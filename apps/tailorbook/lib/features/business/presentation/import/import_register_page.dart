import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/catalog/measurement_fields.dart';
import '../../../../core/presentation/format/measure_format.dart';
import '../../../../core/presentation/routes.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../core/presentation/theme/tailor_theme.dart';
import '../../../../core/presentation/widgets/tailor_widgets.dart';
import '../../../../l10n/l10n.dart';
import '../../domain/import/register_importer.dart';
import '../../domain/import/register_mapping.dart';
import 'import_register_cubit.dart';

/// Moves an existing paper / Excel register into the app in one go.
class ImportRegisterPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<ImportRegisterCubit>().state;
    return PopScope(
      // Leaving half-way would stop an import between rows.
      canPop: state.step != ImportStep.importing,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.importTitle)),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxContentWidth),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: switch (state.step) {
                ImportStep.pick => _PickStep(problem: state.problem),
                ImportStep.map => _MapStep(state: state),
                ImportStep.importing => _ProgressStep(state: state),
                ImportStep.done => _DoneStep(summary: state.summary),
              },
            ),
          ),
        ),
        bottomNavigationBar: state.step == ImportStep.map
            ? SafeArea(
                child: Padding(
                  padding: Space.screen,
                  child: AppButton(
                    key: const Key('import-run'),
                    label: l10n.importAction(state.namedRows),
                    icon: Icons.download_done,
                    expand: true,
                    onPressed: state.canImport
                        ? () {
                            final format = MeasureFormat(context.shopNow.unit);
                            unawaited(
                              context.read<ImportRegisterCubit>().import(
                                format.parse,
                              ),
                            );
                          }
                        : null,
                  ),
                ),
              )
            : null,
      ),
    );
  }
}

class _PickStep extends StatelessWidget {
  const new({required this.problem});

  final ImportProblem problem;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final cubit = context.read<ImportRegisterCubit>();
    final steps = [l10n.importStep1, l10n.importStep2, l10n.importStep3];
    return ListView(
      key: const ValueKey('pick'),
      padding: Space.screen,
      children: [
        Card(
          color: colors.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(Space.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.table_view_outlined,
                  size: 40,
                  color: colors.onPrimaryContainer,
                ),
                Space.gapMd,
                Text(
                  l10n.importIntroTitle,
                  style: context.text.headlineSmall?.copyWith(
                    color: colors.onPrimaryContainer,
                  ),
                ),
                Space.gapSm,
                Text(
                  l10n.importIntroBody,
                  style: context.text.bodyMedium?.copyWith(
                    color: colors.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ),
        Space.gapMd,
        for (final (i, text) in steps.indexed)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(
              radius: 16,
              backgroundColor: colors.secondaryContainer,
              foregroundColor: colors.onSecondaryContainer,
              child: Text('${i + 1}', style: context.text.labelLarge),
            ),
            title: Text(text),
          ),
        if (problem != ImportProblem.none) ...[
          Space.gapSm,
          Text(
            problem == ImportProblem.empty
                ? l10n.importEmpty
                : l10n.importUnreadable,
            style: context.text.bodyMedium?.copyWith(color: colors.error),
          ),
        ],
        Space.gapLg,
        AppButton(
          key: const Key('import-pick'),
          label: l10n.importPick,
          icon: Icons.upload_file,
          expand: true,
          onPressed: cubit.pick,
        ),
        Space.gapSm,
        AppButton.secondary(
          label: l10n.importTemplate,
          icon: Icons.ios_share,
          expand: true,
          onPressed: cubit.shareTemplate,
        ),
      ],
    );
  }
}

class _MapStep extends StatelessWidget {
  const new({required this.state});

  final ImportRegisterState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final cubit = context.read<ImportRegisterCubit>();
    final catalog = shop.catalog;
    final garment = state.garmentKey == null
        ? null
        : catalog.garment(state.garmentKey!);
    final fields = garment == null
        ? const <MeasurementField>[]
        : catalog.fieldsOf(garment);
    final format = MeasureFormat(shop.unit);
    final preview = [
      for (final cells in state.rows.take(3))
        RegisterRow.read(cells, state.targets, format.parse),
    ];

    return ListView(
      key: const ValueKey('map'),
      padding: const EdgeInsets.fromLTRB(
        Space.md,
        Space.sm,
        Space.md,
        Space.xl,
      ),
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.description_outlined),
            title: Text(
              state.fileName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(l10n.importRows(state.rows.length)),
            trailing: TextButton(
              onPressed: () => unawaited((cubit..reset()).pick()),
              child: Text(l10n.importChangeFile),
            ),
          ),
        ),
        SectionHeader(l10n.importGarment),
        DropdownButtonFormField<String?>(
          key: const Key('import-garment'),
          initialValue: state.garmentKey,
          isExpanded: true,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.straighten),
            helperText: l10n.importGarmentHint,
            helperMaxLines: 2,
          ),
          items: [
            DropdownMenuItem(child: Text(l10n.importGarmentNone)),
            for (final g in catalog.visible)
              DropdownMenuItem(
                value: g.key,
                child: Text(g.name.resolve(shop.language)),
              ),
          ],
          onChanged: (key) {
            final picked = key == null ? null : catalog.garment(key);
            cubit.selectGarment(
              key,
              picked == null ? const [] : catalog.fieldsOf(picked),
            );
          },
        ),
        SectionHeader(l10n.importColumns),
        if (!state.hasNameColumn)
          Padding(
            padding: const EdgeInsets.only(bottom: Space.sm),
            child: Row(
              children: [
                Icon(Icons.info_outline, size: 18, color: context.colors.error),
                Space.gapSm,
                Expanded(
                  child: Text(
                    l10n.importNeedsName,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.error,
                    ),
                  ),
                ),
              ],
            ),
          ),
        Card(
          child: Column(
            children: [
              for (final (i, header) in state.headers.indexed) ...[
                if (i > 0) const Divider(height: 1),
                _ColumnRow(
                  index: i,
                  header: header,
                  sample: _sample(i),
                  target: state.targets[i],
                  fields: fields,
                ),
              ],
            ],
          ),
        ),
        if (state.hasNameColumn && preview.isNotEmpty) ...[
          SectionHeader(l10n.importPreview),
          for (final row in preview.where((r) => r.hasName))
            Card(
              child: ListTile(
                leading: CustomerAvatar(name: row.name, radius: 20),
                title: Text(row.name),
                subtitle: Text(
                  [
                    if (row.phone.isNotEmpty) row.phone,
                    if (row.address.isNotEmpty) row.address,
                    if (row.measurements.isNotEmpty)
                      l10n.importMeasurementsCount(row.measurements.length),
                  ].join(' · '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
        ],
      ],
    );
  }

  /// First filled cell of the column, to show what it holds.
  String _sample(int column) {
    for (final row in state.rows) {
      if (column < row.length && row[column].trim().isNotEmpty) {
        return row[column].trim();
      }
    }
    return '';
  }
}

class _ColumnRow extends StatelessWidget {
  const new({
    required this.index,
    required this.header,
    required this.sample,
    required this.target,
    required this.fields,
  });

  final int index;
  final String header;
  final String sample;
  final ColumnTarget target;
  final List<MeasurementField> fields;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final language = context.shop.language;
    String label(CustomerColumn c) => switch (c) {
      CustomerColumn.name => l10n.importColName,
      CustomerColumn.phone => l10n.importColPhone,
      CustomerColumn.whatsapp => l10n.importColWhatsApp,
      CustomerColumn.address => l10n.importColAddress,
      CustomerColumn.notes => l10n.importColNotes,
    };
    final options = <ColumnTarget>[
      const IgnoreColumn(),
      for (final c in CustomerColumn.values) CustomerTarget(c),
      for (final f in fields) MeasurementTarget(f.key),
    ];
    // A measurement of another garment: keep it listed until changed.
    if (!options.contains(target)) options.add(target);
    final ignored = target is IgnoreColumn;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.md,
        vertical: Space.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  header.isEmpty ? '—' : header,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.titleSmall?.copyWith(
                    color: ignored ? context.colors.onSurfaceVariant : null,
                  ),
                ),
                if (sample.isNotEmpty)
                  Text(
                    l10n.importColumnSample(sample),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          Space.gapSm,
          Flexible(
            child: DropdownButton<ColumnTarget>(
              key: Key('import-column-$index'),
              value: target,
              isExpanded: true,
              underline: const SizedBox.shrink(),
              items: [
                for (final option in options)
                  DropdownMenuItem(
                    value: option,
                    child: Text(
                      switch (option) {
                        IgnoreColumn() => l10n.importIgnore,
                        CustomerTarget(:final column) => label(column),
                        MeasurementTarget(:final fieldKey) =>
                          context.shop.catalog
                                  .field(fieldKey)
                                  ?.name
                                  .resolve(language) ??
                              fieldKey,
                      },
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: option is IgnoreColumn
                          ? TextStyle(color: context.colors.onSurfaceVariant)
                          : null,
                    ),
                  ),
              ],
              onChanged: (value) {
                if (value != null) {
                  context.read<ImportRegisterCubit>().setTarget(index, value);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressStep extends StatelessWidget {
  const new({required this.state});

  final ImportRegisterState state;

  @override
  Widget build(BuildContext context) {
    final done = state.summary.processed;
    final total = state.total;
    return Padding(
      key: const ValueKey('progress'),
      padding: Space.screen,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.cloud_download_outlined,
            size: 48,
            color: context.colors.primary,
          ),
          Space.gapLg,
          ClipRRect(
            borderRadius: Corners.smBorder,
            child: LinearProgressIndicator(
              value: total == 0 ? null : done / total,
              minHeight: 8,
            ),
          ),
          Space.gapMd,
          Text(
            context.l10n.importProgress(done, total),
            style: context.text.titleMedium,
          ),
        ],
      ),
    );
  }
}

class _DoneStep extends StatelessWidget {
  const new({required this.summary});

  final ImportSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final colors = context.colors;
    final lines = [
      (
        Icons.person_add_alt_1,
        l10n.importDoneImported,
        summary.imported,
        palette.success,
      ),
      if (summary.measurements > 0)
        (
          Icons.straighten,
          l10n.importDoneMeasurements,
          summary.measurements,
          colors.primary,
        ),
      (
        Icons.people_outline,
        l10n.importDoneDuplicates,
        summary.duplicates,
        colors.onSurfaceVariant,
      ),
      (
        Icons.person_off_outlined,
        l10n.importDoneEmpty,
        summary.empty,
        colors.onSurfaceVariant,
      ),
      if (summary.failed > 0)
        (
          Icons.error_outline,
          l10n.importDoneFailed,
          summary.failed,
          colors.error,
        ),
    ];
    return ListView(
      key: const ValueKey('done'),
      padding: Space.screen,
      children: [
        Space.gapLg,
        Icon(Icons.check_circle, size: 64, color: palette.success),
        Space.gapMd,
        Text(
          l10n.importDoneTitle,
          textAlign: TextAlign.center,
          style: context.text.headlineSmall,
        ),
        Space.gapLg,
        Card(
          child: Column(
            children: [
              for (final (i, (icon, label, count, tone)) in lines.indexed) ...[
                if (i > 0) const Divider(height: 1),
                ListTile(
                  leading: Icon(icon, color: tone),
                  title: Text(label),
                  trailing: Text(
                    '$count',
                    key: Key('import-count-$i'),
                    style: context.text.titleLarge?.copyWith(color: tone),
                  ),
                ),
              ],
            ],
          ),
        ),
        Space.gapLg,
        AppButton(
          label: l10n.importViewCustomers,
          icon: Icons.people_alt_outlined,
          expand: true,
          onPressed: () => context.go(AppRoutes.customers),
        ),
        Space.gapSm,
        AppButton.secondary(
          label: l10n.importAnother,
          icon: Icons.upload_file,
          expand: true,
          onPressed: context.read<ImportRegisterCubit>().reset,
        ),
      ],
    );
  }
}

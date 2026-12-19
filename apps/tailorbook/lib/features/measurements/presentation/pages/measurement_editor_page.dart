import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/catalog/measurement_fields.dart';
import '../../../../core/domain/entities/business_profile.dart';
import '../../../../core/domain/entities/measurement.dart';
import '../../../../core/presentation/format/measure_format.dart';
import '../../../../core/presentation/labels.dart';
import '../../../../core/presentation/routes.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../core/presentation/theme/tailor_theme.dart';
import '../../../../core/presentation/widgets/form_widgets.dart';
import '../../../../core/presentation/widgets/garment_picker.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/presentation/failure_message.dart';
import '../editor/measurement_editor_bloc.dart';
import '../widgets/measurement_field_tile.dart';

/// Taking measurements — the screen a tailor uses most. Big numbers, one
/// tap fractions, the last values right under each field, and nothing to
/// scroll past on the way to "Save".
class MeasurementEditorPage extends StatelessWidget {
  const new({super.key});

  Future<void> _chooseGarment(BuildContext context) async {
    final bloc = context.read<MeasurementEditorBloc>();
    final garment = await pickGarment(
      context,
      highlight: bloc.state.measuredGarments,
    );
    if (garment != null) bloc.add(MeasurementEditorGarmentSelected(garment));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<MeasurementEditorBloc, MeasurementEditorState>(
      listenWhen: (p, c) => p.status != c.status || p.failure != c.failure,
      listener: (context, state) {
        if (state.failure case final failure?) {
          context.showMessage(failure.localized(l10n), isError: true);
        }
        switch (state.status) {
          case MeasurementEditorStatus.saved:
            context
              ..showMessage(l10n.measureSaved)
              ..pop(state.savedRecord?.id);
          case MeasurementEditorStatus.choosingGarment:
            // Open the picker straight away: it is the only thing to do.
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) unawaited(_chooseGarment(context));
            });
          case _:
            break;
        }
      },
      buildWhen: (p, c) =>
          p.status != c.status ||
          p.garment != c.garment ||
          p.revision != c.revision ||
          p.customer != c.customer ||
          p.fieldErrors != c.fieldErrors,
      builder: (context, state) {
        final customer = state.customer;
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.measureTitle),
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
              if (state.garment != null &&
                  state.previous != null &&
                  customer != null)
                IconButton(
                  tooltip: l10n.measureHistory,
                  icon: const Icon(Icons.history),
                  onPressed: () => context.push(
                    AppRoutes.measurementHistory(
                      customer.id,
                      state.garment!.key,
                    ),
                  ),
                ),
              if (state.garment != null)
                PopupMenuButton<String>(
                  tooltip: l10n.measureMore,
                  onSelected: (value) => switch (value) {
                    'clear' => context.read<MeasurementEditorBloc>().add(
                      const MeasurementEditorCleared(),
                    ),
                    _ => _chooseGarment(context),
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'garment',
                      child: Text(l10n.measureChangeGarment),
                    ),
                    PopupMenuItem(
                      value: 'clear',
                      child: Text(l10n.measureClearAll),
                    ),
                  ],
                ),
            ],
          ),
          body: switch (state.status) {
            MeasurementEditorStatus.loading => const LoadingView(),
            MeasurementEditorStatus.failure => ErrorView(
              title: l10n.errorNotFound,
            ),
            MeasurementEditorStatus.choosingGarment => EmptyView(
              icon: Icons.checkroom,
              title: l10n.measureChooseGarmentTitle,
              message: l10n.measureChooseGarmentMessage,
              actionLabel: l10n.measureChooseGarment,
              onAction: () => _chooseGarment(context),
            ),
            _ => _Editor(
              key: ValueKey('${state.garment?.key}-${state.revision}'),
              state: state,
              onChangeGarment: () => _chooseGarment(context),
            ),
          },
        );
      },
    );
  }
}

class _Editor extends StatefulWidget {
  const new({required this.state, required this.onChangeGarment, super.key});

  /// Snapshot at the last bulk change; live values come from the bloc.
  final MeasurementEditorState state;
  final VoidCallback onChangeGarment;

  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  late final List<MeasurementField> _fields = widget.state.fields;
  final _controllers = <String, TextEditingController>{};
  final _focus = <String, FocusNode>{};
  late final _notes = TextEditingController(text: widget.state.notes);
  String? _focused;

  MeasurementEditorBloc get _bloc => context.read<MeasurementEditorBloc>();

  @override
  void initState() {
    super.initState();
    for (final f in _fields) {
      _focus[f.key] = FocusNode()
        ..addListener(() {
          final node = _focus[f.key]!;
          if (node.hasFocus) {
            setState(() => _focused = f.key);
          } else if (_focused == f.key) {
            setState(() => _focused = null);
          }
        });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controllers.isEmpty) {
      final format = MeasureFormat(context.shopNow.unit);
      for (final f in _fields) {
        final v = widget.state.values[f.key];
        _controllers[f.key] = TextEditingController(
          text: v == null ? '' : format.toInput(v),
        );
      }
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    for (final f in _focus.values) {
      f.dispose();
    }
    _notes.dispose();
    super.dispose();
  }

  void _changed(MeasurementField field, String text, MeasureFormat format) =>
      _bloc.add(MeasurementEditorValueChanged(field.key, format.parse(text)));

  void _next(int index) {
    if (index + 1 < _fields.length) {
      _focus[_fields[index + 1].key]!.requestFocus();
    } else {
      FocusScope.of(context).unfocus();
    }
  }

  /// Applies a fraction / step to the focused field.
  void _adjust(MeasureFormat format, {double? fraction, int step = 0}) {
    final key = _focused;
    if (key == null) return;
    final controller = _controllers[key]!;
    final unitValue = format.unit.fromInches(
      format.parse(controller.text) ?? 0,
    );
    var next = unitValue;
    if (fraction != null) next = unitValue.truncateToDouble() + fraction;
    next = (next + step).clamp(0, 999).toDouble();
    final inches = format.unit.toInches(next);
    controller.text = next <= 0 ? '' : format.toInput(inches);
    controller.selection = TextSelection.collapsed(
      offset: controller.text.length,
    );
    _bloc.add(MeasurementEditorValueChanged(key, next <= 0 ? null : inches));
  }

  String? _error(String key, MeasureFormat format) {
    final l10n = context.l10n;
    return switch (widget.state.fieldErrors[key]) {
      MeasurementDraft.valueOutOfRange => l10n.measureTooLarge(
        format.format(MeasurementDraft.maxInches),
      ),
      null => null,
      _ => l10n.errorValidation,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final format = MeasureFormat(shop.unit);
    final live = context.watch<MeasurementEditorBloc>().state;
    final garment = live.garment!;
    final previous = live.previous;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    // Fields grouped by body region, keeping the garment's order inside.
    final groups = <BodyRegion, List<(int, MeasurementField)>>{};
    for (final (i, f) in _fields.indexed) {
      (groups[f.region] ??= []).add((i, f));
    }

    return Column(
      children: [
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxContentWidth),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  Space.md,
                  Space.xs,
                  Space.md,
                  Space.xl,
                ),
                children: [
                  _GarmentHeader(
                    name: garment.name.resolve(shop.language),
                    icon: TailorIcons.category(garment.category),
                    filled: live.filledCount,
                    total: _fields.length,
                    onChange: widget.onChangeGarment,
                  ),
                  if (previous != null) ...[
                    Space.gapSm,
                    _PreviousBanner(
                      date: shop.date(previous.takenAt),
                      changed: live.changedKeys.length,
                      onCopy: () =>
                          _bloc.add(const MeasurementEditorPreviousCopied()),
                    ),
                  ],
                  if (live.fieldErrors['values'] != null) ...[
                    Space.gapSm,
                    Text(
                      l10n.measureNeedOne,
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.error,
                      ),
                    ),
                  ],
                  Space.gapMd,
                  FormSection(
                    icon: Icons.accessibility_new,
                    title: l10n.measureFit,
                    subtitle: l10n.measureFitHint,
                    children: [
                      SegmentedButton<FitPreference>(
                        showSelectedIcon: false,
                        segments: [
                          for (final fit in FitPreference.values)
                            ButtonSegment(
                              value: fit,
                              label: Text(l10n.fit(fit)),
                            ),
                        ],
                        selected: {live.fit},
                        onSelectionChanged: (s) =>
                            _bloc.add(MeasurementEditorFitChanged(s.first)),
                      ),
                    ],
                  ),
                  for (final MapEntry(key: region, value: entries)
                      in groups.entries) ...[
                    _RegionHeader(
                      icon: _regionIcon(region),
                      title: l10n.region(region),
                      filled: entries
                          .where((e) => live.values[e.$2.key] != null)
                          .length,
                      total: entries.length,
                    ),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = constraints.maxWidth >= 560 ? 3 : 2;
                        final width =
                            (constraints.maxWidth - Space.sm * (columns - 1)) /
                            columns;
                        return Wrap(
                          spacing: Space.sm,
                          runSpacing: Space.sm,
                          children: [
                            for (final (index, field) in entries)
                              SizedBox(
                                width: width,
                                child: MeasurementFieldTile(
                                  field: field,
                                  label: field.name.resolve(shop.language),
                                  hint: field.hint?.resolve(shop.language),
                                  controller: _controllers[field.key]!,
                                  focusNode: _focus[field.key]!,
                                  format: format,
                                  previous: previous?.values[field.key],
                                  current: live.values[field.key],
                                  isLast: index == _fields.length - 1,
                                  error: _error(field.key, format),
                                  onChanged: (text) =>
                                      _changed(field, text, format),
                                  onSubmitted: () => _next(index),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                  Space.gapLg,
                  FormSection(
                    icon: Icons.sticky_note_2_outlined,
                    title: l10n.commonNotes,
                    children: [
                      TextField(
                        controller: _notes,
                        minLines: 2,
                        maxLines: 6,
                        textCapitalization: TextCapitalization.sentences,
                        onChanged: (v) =>
                            _bloc.add(MeasurementEditorNotesChanged(v)),
                        decoration: InputDecoration(
                          hintText: l10n.measureNotesHint,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        if (keyboardOpen && _focused != null)
          FractionBar(
            isInches: shop.unit == MeasurementUnit.inch,
            onFraction: (f) => _adjust(format, fraction: f),
            onStep: (s) => _adjust(format, step: s),
            onDone: () => FocusScope.of(context).unfocus(),
          )
        else
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.md,
                Space.sm,
                Space.md,
                Space.md,
              ),
              child: AppButton(
                label: l10n.measureSave,
                icon: Icons.check,
                expand: true,
                isLoading: live.isSaving,
                onPressed: () => _bloc.add(const MeasurementEditorSaved()),
              ),
            ),
          ),
      ],
    );
  }
}

class _GarmentHeader extends StatelessWidget {
  const new({
    required this.name,
    required this.icon,
    required this.filled,
    required this.total,
    required this.onChange,
  });

  final String name;
  final IconData icon;
  final int filled;
  final int total;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Space.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: Corners.mdBorder,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(Space.sm),
                    child: Icon(icon, color: colors.onPrimaryContainer),
                  ),
                ),
                Space.gapMd,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: context.text.titleMedium),
                      Text(
                        l10n.measureProgress(filled, total),
                        style: context.text.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: onChange,
                  icon: const Icon(Icons.swap_horiz, size: 18),
                  label: Text(l10n.measureChange),
                ),
              ],
            ),
            Space.gapSm,
            ClipRRect(
              borderRadius: Corners.smBorder,
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: total == 0 ? 0 : filled / total),
                duration: const Duration(milliseconds: 300),
                builder: (context, value, _) => LinearProgressIndicator(
                  value: value,
                  minHeight: 6,
                  backgroundColor: colors.surfaceContainerHighest,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviousBanner extends StatelessWidget {
  const new({required this.date, required this.changed, required this.onCopy});

  final String date;
  final int changed;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Card(
      color: colors.secondaryContainer.withValues(alpha: 0.7),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          Space.md,
          Space.sm,
          Space.sm,
          Space.sm,
        ),
        child: Row(
          children: [
            Icon(Icons.history, color: colors.onSecondaryContainer),
            Space.gapSm,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.measureLastTaken(date),
                    style: context.text.labelLarge?.copyWith(
                      color: colors.onSecondaryContainer,
                    ),
                  ),
                  if (changed > 0)
                    Text(
                      l10n.measureChangedCount(changed),
                      style: context.text.labelSmall?.copyWith(
                        color: colors.onSecondaryContainer,
                      ),
                    ),
                ],
              ),
            ),
            FilledButton.tonalIcon(
              onPressed: onCopy,
              icon: const Icon(Icons.content_copy, size: 18),
              label: Text(l10n.measureCopyPrevious),
            ),
          ],
        ),
      ),
    );
  }
}

IconData _regionIcon(BodyRegion region) => switch (region) {
  BodyRegion.neck => Icons.face_outlined,
  BodyRegion.torso => Icons.checkroom_outlined,
  BodyRegion.arm => Icons.back_hand_outlined,
  BodyRegion.waist => Icons.straighten,
  BodyRegion.leg => Icons.directions_walk,
  BodyRegion.length => Icons.height,
  BodyRegion.other => Icons.more_horiz,
};

class _RegionHeader extends StatelessWidget {
  const new({
    required this.icon,
    required this.title,
    required this.filled,
    required this.total,
  });

  final IconData icon;
  final String title;
  final int filled;
  final int total;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Space.lg, bottom: Space.sm),
    child: Row(
      children: [
        FormIconBadge(icon, size: 30),
        const SizedBox(width: Space.sm + Space.xxs),
        Expanded(
          child: Text(
            title,
            style: context.text.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        _RegionCount(filled: filled, total: total),
      ],
    ),
  );
}

class _RegionCount extends StatelessWidget {
  const new({required this.filled, required this.total});

  final int filled;
  final int total;

  @override
  Widget build(BuildContext context) {
    final done = filled == total;
    final tone = done
        ? context.palette.success
        : context.colors.onSurfaceVariant;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          context.l10n.measureRegionCount(filled, total),
          style: context.text.labelMedium?.copyWith(
            color: tone,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

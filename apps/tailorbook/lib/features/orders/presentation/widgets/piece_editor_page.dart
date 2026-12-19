import 'package:flutter/services.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/catalog/garment_library.dart';
import '../../../../core/domain/catalog/measurement_fields.dart';
import '../../../../core/domain/catalog/style_options.dart';
import '../../../../core/domain/entities/measurement.dart';
import '../../../../core/domain/entities/order.dart';
import '../../../../core/presentation/format/measure_format.dart';
import '../../../../core/presentation/labels.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../core/presentation/widgets/form_widgets.dart';
import '../../../../l10n/l10n.dart';
import 'money_field.dart';

/// Loads the customer's newest measurements for a garment.
typedef MeasurementLoader = Future<MeasurementRecord?> Function(
  String garmentKey,
);

/// Opens the full-screen piece editor. Returns the edited piece, or `null`
/// when the tailor backs out.
Future<OrderItemDraft?> editPiece(
  BuildContext context, {
  required GarmentType garment,
  required OrderItemDraft initial,
  required MeasurementLoader loadMeasurements,
  required bool prefill,
  Future<void> Function()? takeMeasurements,
}) => Navigator.of(context).push<OrderItemDraft>(
  MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => PieceEditorPage(
      garment: garment,
      initial: initial,
      loadMeasurements: loadMeasurements,
      prefill: prefill,
      takeMeasurements: takeMeasurements,
    ),
  ),
);

/// One garment of an order: how many, price, sizes, design and fabric.
class PieceEditorPage extends StatefulWidget {
  const new({
    required this.garment,
    required this.initial,
    required this.loadMeasurements,
    required this.prefill,
    this.takeMeasurements,
    super.key,
  });

  final GarmentType garment;
  final OrderItemDraft initial;
  final MeasurementLoader loadMeasurements;

  /// Fill sizes from the customer's latest record when the piece has none.
  final bool prefill;

  /// Opens the measurement screen; sizes reload when it closes.
  final Future<void> Function()? takeMeasurements;

  @override
  State<PieceEditorPage> createState() => _PieceEditorPageState();
}

class _PieceEditorPageState extends State<PieceEditorPage> {
  late OrderItemDraft _draft = widget.initial;
  final _controllers = <String, TextEditingController>{};
  DateTime? _loadedFrom;
  bool _loading = false;
  late final _fabricNotes = TextEditingController(
    text: widget.initial.fabricNotes,
  );
  late final _notes = TextEditingController(text: widget.initial.notes);

  @override
  void initState() {
    super.initState();
    if (widget.prefill && widget.initial.measurements.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    }
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    _fabricNotes.dispose();
    _notes.dispose();
    super.dispose();
  }

  MeasureFormat get _format => MeasureFormat(context.shopNow.unit);

  TextEditingController _controller(String key) => _controllers.putIfAbsent(
    key,
    () => TextEditingController(
      text: switch (_draft.measurements[key]) {
        final v? => _format.toInput(v),
        null => '',
      },
    ),
  );

  Future<void> _load() async {
    setState(() => _loading = true);
    final record = await widget.loadMeasurements(widget.garment.key);
    if (!mounted) return;
    setState(() {
      _loading = false;
      if (record == null) return;
      _loadedFrom = record.takenAt;
      _draft = _draft.copyWith(measurements: record.values, fit: record.fit);
      for (final MapEntry(:key, :value) in record.values.entries) {
        _controller(key).text = _format.toInput(value);
      }
    });
  }

  Future<void> _takeNew() async {
    await widget.takeMeasurements?.call();
    if (mounted) await _load();
  }

  void _setMeasurement(String key, String text) {
    final value = _format.parse(text);
    final values = Map.of(_draft.measurements);
    if (value == null) {
      values.remove(key);
    } else {
      values[key] = value;
    }
    setState(() => _draft = _draft.copyWith(measurements: values));
  }

  void _setStyle(String group, String? option) {
    final styles = Map.of(_draft.styles);
    if (option == null) {
      styles.remove(group);
    } else {
      styles[group] = option;
    }
    setState(() => _draft = _draft.copyWith(styles: styles));
  }

  void _done() => Navigator.pop(
    context,
    _draft.copyWith(fabricNotes: _fabricNotes.text, notes: _notes.text),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final fields = shop.catalog.fieldsOf(widget.garment);
    final groups = [
      for (final key in widget.garment.styleKeys) ?StyleGroups.byKey[key],
    ];
    final name = widget.garment.name.resolve(shop.language);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: l10n.actionClose,
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(name),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: Space.sm),
            child: FilledButton(onPressed: _done, child: Text(l10n.actionDone)),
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
              Space.xxl * 2,
            ),
            children: [
              FormSection(
                icon: Icons.sell_outlined,
                title: l10n.orderPiecePriceSection,
                children: [
                  _QuantityAndPrice(
                    draft: _draft,
                    onChanged: (d) => setState(() => _draft = d),
                  ),
                ],
              ),
              Space.gapMd,
              FormSection(
                icon: Icons.straighten,
                title: l10n.orderPieceMeasurements,
                subtitle: _loadedFrom == null
                    ? null
                    : l10n.orderPieceMeasuredOn(shop.date(_loadedFrom!)),
                trailing: widget.takeMeasurements == null
                    ? null
                    : TextButton(
                        onPressed: _takeNew,
                        child: Text(l10n.orderPieceTakeNew),
                      ),
                children: [
                  if (_loading) const LinearProgressIndicator(),
                  _MeasurementGrid(
                    fields: fields,
                    controller: _controller,
                    suffix: _format.suffix.trim(),
                    language: shop.language,
                    onChanged: _setMeasurement,
                  ),
                  SegmentedButton<FitPreference>(
                    segments: [
                      for (final f in FitPreference.values)
                        ButtonSegment(value: f, label: Text(l10n.fit(f))),
                    ],
                    selected: {_draft.fit},
                    onSelectionChanged: (s) =>
                        setState(() => _draft = _draft.copyWith(fit: s.first)),
                  ),
                ],
              ),
              if (groups.isNotEmpty) ...[
                Space.gapMd,
                FormSection(
                  icon: Icons.design_services_outlined,
                  title: l10n.orderPieceDesign,
                  gap: Space.sm + Space.xxs,
                  children: [
                    for (final group in groups)
                      _StyleGroupChips(
                        group: group,
                        selected: _draft.styles[group.key],
                        language: shop.language,
                        onSelected: (option) => _setStyle(group.key, option),
                      ),
                  ],
                ),
              ],
              Space.gapMd,
              FormSection(
                icon: Icons.texture,
                title: l10n.orderPieceFabric,
                children: [
                  SegmentedButton<FabricSource>(
                    segments: [
                      for (final s in FabricSource.values)
                        ButtonSegment(
                          value: s,
                          label: Text(l10n.fabric(s)),
                          icon: Icon(
                            s == FabricSource.customer
                                ? Icons.person_outline
                                : Icons.storefront_outlined,
                          ),
                        ),
                    ],
                    selected: {_draft.fabricSource},
                    onSelectionChanged: (s) => setState(
                      () => _draft = _draft.copyWith(fabricSource: s.first),
                    ),
                  ),
                  TextField(
                    controller: _fabricNotes,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: l10n.orderPieceFabricNotes,
                      hintText: l10n.orderPieceFabricHint,
                      prefixIcon: const Icon(Icons.texture),
                    ),
                  ),
                  TextField(
                    controller: _notes,
                    minLines: 2,
                    maxLines: 5,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: l10n.orderPieceNotes,
                      hintText: l10n.orderPieceNotesHint,
                      alignLabelWithHint: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: Space.screen,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.commonPieces(_draft.quantity),
                      style: context.text.bodySmall,
                    ),
                    Text(
                      shop.money(_draft.total),
                      style: context.text.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              AppButton(
                label: l10n.orderPieceSave,
                icon: Icons.check,
                onPressed: _done,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuantityAndPrice extends StatelessWidget {
  const new({required this.draft, required this.onChanged});

  final OrderItemDraft draft;
  final ValueChanged<OrderItemDraft> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: MoneyField(
            label: l10n.orderPiecePrice,
            value: draft.unitPrice,
            textInputAction: TextInputAction.next,
            onChanged: (v) => onChanged(draft.copyWith(unitPrice: v)),
          ),
        ),
        Space.gapMd,
        SizedBox(
          height: 60,
          child: FieldShell(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: l10n.orderQtyLess,
                  icon: const Icon(Icons.remove),
                  onPressed: draft.quantity > 1
                      ? () => onChanged(
                          draft.copyWith(quantity: draft.quantity - 1),
                        )
                      : null,
                ),
                Semantics(
                  label: l10n.orderQty,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 24),
                    child: Text(
                      '${draft.quantity}',
                      textAlign: TextAlign.center,
                      style: context.text.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.orderQtyMore,
                  icon: Icon(Icons.add, color: context.colors.primary),
                  onPressed: () =>
                      onChanged(draft.copyWith(quantity: draft.quantity + 1)),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MeasurementGrid extends StatelessWidget {
  const new({
    required this.fields,
    required this.controller,
    required this.suffix,
    required this.language,
    required this.onChanged,
  });

  final List<MeasurementField> fields;
  final TextEditingController Function(String key) controller;
  final String suffix;
  final String language;
  final void Function(String key, String text) onChanged;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = (constraints.maxWidth / 170).floor().clamp(2, 4);
      final width = (constraints.maxWidth - Space.sm * (columns - 1)) / columns;
      return Wrap(
        spacing: Space.sm,
        runSpacing: Space.sm,
        children: [
          for (final (index, field) in fields.indexed)
            SizedBox(
              width: width,
              child: TextField(
                controller: controller(field.key),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp('[0-9.,/ ]')),
                ],
                textInputAction: index == fields.length - 1
                    ? TextInputAction.done
                    : TextInputAction.next,
                onChanged: (text) => onChanged(field.key, text),
                decoration: InputDecoration(
                  labelText: field.name.resolve(language),
                  suffixText: suffix,
                  isDense: true,
                ),
              ),
            ),
        ],
      );
    },
  );
}

class _StyleGroupChips extends StatelessWidget {
  const new({
    required this.group,
    required this.selected,
    required this.language,
    required this.onSelected,
  });

  final StyleGroup group;
  final String? selected;
  final String language;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          group.name.resolve(language),
          style: context.text.labelLarge?.copyWith(
            color: context.colors.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        Space.gapXs,
        Wrap(
          spacing: Space.sm,
          runSpacing: Space.xs,
          children: [
            for (final option in group.options)
              ChoiceChip(
                label: Text(option.name.resolve(language)),
                selected: option.key == selected,
                onSelected: (on) => onSelected(on ? option.key : null),
              ),
          ],
        ),
      ],
    ),
  );
}

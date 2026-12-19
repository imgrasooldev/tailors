import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/catalog/garment_library.dart';
import '../../../../core/domain/catalog/measurement_fields.dart';
import '../../../../core/domain/catalog/style_options.dart';
import '../../../../core/presentation/labels.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../core/presentation/widgets/form_widgets.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/presentation/failure_message.dart';
import '../widgets/form_group.dart';
import 'garment_editor_cubit.dart';

class GarmentEditorPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<GarmentEditorCubit, GarmentEditorState>(
      listenWhen: (a, b) => a.status != b.status || a.failure != b.failure,
      listener: (context, state) {
        if (state.failure case final f?) {
          context.showMessage(f.localized(l10n), isError: true);
        }
        switch (state.status) {
          case GarmentEditorStatus.saved:
            context
              ..showMessage(l10n.garmentSaved)
              ..pop();
          case GarmentEditorStatus.deleted:
            context
              ..showMessage(l10n.garmentDeleted)
              ..pop();
          case _:
            break;
        }
      },
      builder: (context, state) {
        final shop = context.shop;
        final title = state.isNew
            ? l10n.garmentNew
            : state.builtInName?.resolve(shop.language) ?? state.name;
        return Scaffold(
          appBar: AppBar(
            title: Text(title),
            actions: [
              if (state.isCustom && !state.isNew)
                IconButton(
                  tooltip: l10n.actionDelete,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: state.isBusy ? null : () => _delete(context),
                ),
            ],
          ),
          body: switch (state.status) {
            GarmentEditorStatus.loading => const LoadingView(),
            GarmentEditorStatus.notFound => EmptyView(
              icon: Icons.search_off,
              title: l10n.errorNotFound,
            ),
            _ => _EditorBody(state: state),
          },
          bottomNavigationBar: state.status == GarmentEditorStatus.notFound
              ? null
              : SafeArea(
                  child: Padding(
                    padding: Space.screen,
                    child: AppButton(
                      label: l10n.actionSave,
                      icon: Icons.check,
                      expand: true,
                      isLoading: state.status == GarmentEditorStatus.saving,
                      onPressed: context.read<GarmentEditorCubit>().save,
                    ),
                  ),
                ),
        );
      },
    );
  }

  Future<void> _delete(BuildContext context) async {
    final l10n = context.l10n;
    final cubit = context.read<GarmentEditorCubit>();
    if (await confirm(
      context,
      title: l10n.garmentDeleteTitle,
      message: l10n.garmentDeleteMessage,
      confirmLabel: l10n.actionDelete,
      cancelLabel: l10n.actionCancel,
      isDestructive: true,
    )) {
      await cubit.delete();
    }
  }
}

class _EditorBody extends StatefulWidget {
  const new({required this.state});

  final GarmentEditorState state;

  @override
  State<_EditorBody> createState() => _EditorBodyState();
}

class _EditorBodyState extends State<_EditorBody> {
  late final _name = TextEditingController(text: widget.state.name);
  late final _price = TextEditingController();
  bool _priceReady = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_priceReady) {
      _price.text = context.shopNow.moneyFormat.toInput(widget.state.price);
      _priceReady = true;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final state = widget.state;
    final cubit = context.read<GarmentEditorCubit>();
    final catalog = shop.catalog;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: maxContentWidth),
        child: ListView(
          padding: Space.screen,
          children: [
            if (state.isCustom)
              FormGroup(
                title: l10n.garmentDetails,
                icon: Icons.design_services_outlined,
                subtitle: l10n.garmentDetailsHint,
                children: [
                  TextField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    onChanged: cubit.nameChanged,
                    decoration: InputDecoration(
                      labelText: l10n.garmentName,
                      hintText: l10n.garmentNameHint,
                      prefixIcon: const Icon(Icons.checkroom_outlined),
                      errorText: state.fieldErrors['name'] == null
                          ? null
                          : l10n.garmentNameRequired,
                    ),
                  ),
                  DropdownButtonFormField<GarmentCategory>(
                    initialValue: state.category,
                    decoration: InputDecoration(
                      labelText: l10n.garmentCategory,
                      prefixIcon: const Icon(Icons.category_outlined),
                    ),
                    borderRadius: Corners.mdBorder,
                    items: [
                      for (final c in GarmentCategory.values)
                        DropdownMenuItem(
                          value: c,
                          child: Row(
                            children: [
                              Icon(TailorIcons.category(c), size: 18),
                              const SizedBox(width: Space.sm),
                              Text(l10n.category(c)),
                            ],
                          ),
                        ),
                    ],
                    onChanged: (c) =>
                        c == null ? null : cubit.categoryChanged(c),
                  ),
                  SegmentedButton<Audience>(
                    showSelectedIcon: false,
                    segments: [
                      for (final a in Audience.values)
                        ButtonSegment(
                          value: a,
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(l10n.audience(a), maxLines: 1),
                          ),
                        ),
                    ],
                    selected: {state.audience},
                    onSelectionChanged: (s) => cubit.audienceChanged(s.single),
                  ),
                ],
              )
            else
              FormSection(
                icon: TailorIcons.category(state.category),
                title: l10n.category(state.category),
                subtitle: l10n.garmentBuiltInHint,
                children: const [],
              ),
            if (!state.isCustom) Space.gapMd,
            FormGroup(
              title: l10n.garmentPricing,
              icon: Icons.sell_outlined,
              subtitle: l10n.garmentPricingHint,
              children: [
                TextField(
                  controller: _price,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (v) =>
                      cubit.priceChanged(shop.moneyFormat.parse(v) ?? 0),
                  decoration: InputDecoration(
                    labelText: l10n.garmentPrice,
                    prefixIcon: const Icon(Icons.payments_outlined),
                    prefixText: '${shop.profile.currencySymbol} ',
                    helperText: l10n.garmentPriceHint,
                  ),
                ),
                FormSwitchRow(
                  icon: Icons.visibility_outlined,
                  title: l10n.garmentShowWhenOrdering,
                  value: !state.hidden,
                  onChanged: (v) => cubit.hiddenChanged(hidden: !v),
                ),
              ],
            ),
            FormGroup(
              title: l10n.garmentFieldsTitle(state.allFieldKeys.length),
              icon: Icons.straighten,
              subtitle: l10n.garmentFieldsHint,
              children: [
                if (state.fieldErrors['fields'] != null)
                  Text(
                    l10n.garmentFieldsRequired,
                    style: context.text.bodySmall?.copyWith(
                      color: context.colors.error,
                    ),
                  ),
                Wrap(
                  spacing: Space.sm,
                  runSpacing: Space.sm,
                  children: [
                    for (final key in state.allFieldKeys)
                      if (catalog.field(key) case final field?)
                        InputChip(
                          label: Text(field.name.resolve(shop.language)),
                          onDeleted: state.baseFieldKeys.contains(key)
                              ? null
                              : () => cubit.toggleField(key),
                          deleteButtonTooltipMessage: l10n.actionDelete,
                        ),
                  ],
                ),
                OutlinedButton.icon(
                  onPressed: () => _addField(context, state),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.garmentAddField),
                ),
              ],
            ),
            FormGroup(
              title: l10n.garmentStylesTitle,
              icon: Icons.style_outlined,
              subtitle: l10n.garmentStylesHint,
              children: [
                if (!state.isCustom && state.styleKeys.isEmpty)
                  Text(l10n.commonNone),
                Wrap(
                  spacing: Space.sm,
                  runSpacing: Space.sm,
                  children: [
                    for (final group in StyleGroups.all)
                      if (state.isCustom)
                        FilterChip(
                          label: Text(group.name.resolve(shop.language)),
                          selected: state.styleKeys.contains(group.key),
                          onSelected: (_) => cubit.toggleStyle(group.key),
                        )
                      else if (state.styleKeys.contains(group.key))
                        Chip(label: Text(group.name.resolve(shop.language))),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addField(BuildContext context, GarmentEditorState state) async {
    final cubit = context.read<GarmentEditorCubit>();
    final result = await showModalBottomSheet<_FieldChoice>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: _FieldPicker(existing: state.allFieldKeys.toSet()),
      ),
    );
    switch (result) {
      case _ExistingField(:final key):
        cubit.toggleField(key);
      case _NewField(:final name, :final region):
        await cubit.createField(name, region);
      case null:
        break;
    }
  }
}

sealed class _FieldChoice {
  const new();
}

final class _ExistingField extends _FieldChoice {
  const new(this.key);
  final String key;
}

final class _NewField extends _FieldChoice {
  const new(this.name, this.region);
  final String name;
  final BodyRegion region;
}

/// Pick a measurement field by body region, or make a new one.
class _FieldPicker extends StatefulWidget {
  const new({required this.existing});

  final Set<String> existing;

  @override
  State<_FieldPicker> createState() => _FieldPickerState();
}

class _FieldPickerState extends State<_FieldPicker> {
  final _name = TextEditingController();
  BodyRegion _region = BodyRegion.other;
  bool _creating = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final fields = [
      ...MeasurementFields.all,
      ...shop.catalog.customFields,
    ].where((f) => !widget.existing.contains(f.key)).toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.xl),
        children: [
          Text(l10n.garmentAddField, style: context.text.titleLarge),
          Space.gapMd,
          if (_creating)
            FieldShell(
              child: Padding(
                padding: const EdgeInsets.all(Space.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _name,
                      autofocus: true,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: l10n.garmentNewFieldName,
                      ),
                    ),
                    Space.gapMd,
                    DropdownButtonFormField<BodyRegion>(
                      initialValue: _region,
                      decoration: InputDecoration(
                        labelText: l10n.garmentFieldRegion,
                      ),
                      items: [
                        for (final r in BodyRegion.values)
                          DropdownMenuItem(
                            value: r,
                            child: Text(l10n.region(r)),
                          ),
                      ],
                      onChanged: (r) => setState(() => _region = r ?? _region),
                    ),
                    Space.gapMd,
                    FilledButton(
                      onPressed: () {
                        if (_name.text.trim().isEmpty) return;
                        Navigator.pop(
                          context,
                          _NewField(_name.text.trim(), _region),
                        );
                      },
                      child: Text(l10n.actionAdd),
                    ),
                  ],
                ),
              ),
            )
          else
            OutlinedButton.icon(
              onPressed: () => setState(() => _creating = true),
              icon: const Icon(Icons.add_circle_outline),
              label: Text(l10n.garmentCreateField),
            ),
          for (final region in BodyRegion.values)
            if (fields.any((f) => f.region == region)) ...[
              Padding(
                padding: const EdgeInsets.only(top: Space.md, bottom: Space.sm),
                child: Text(
                  l10n.region(region),
                  style: context.text.titleSmall?.copyWith(
                    color: context.colors.primary,
                  ),
                ),
              ),
              Wrap(
                spacing: Space.sm,
                runSpacing: Space.sm,
                children: [
                  for (final f in fields.where((f) => f.region == region))
                    ActionChip(
                      label: Text(f.name.resolve(shop.language)),
                      onPressed: () =>
                          Navigator.pop(context, _ExistingField(f.key)),
                    ),
                ],
              ),
            ],
        ],
      ),
    );
  }
}

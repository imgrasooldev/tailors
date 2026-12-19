import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/entities/business_profile.dart';
import '../../../../core/presentation/labels.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../core/presentation/widgets/form_widgets.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/presentation/failure_message.dart';
import '../widgets/country_sheet.dart';
import '../widgets/form_group.dart';
import 'business_profile_cubit.dart';

class BusinessProfilePage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<BusinessProfileCubit, BusinessProfileState>(
      listenWhen: (a, b) => a.status != b.status || a.failure != b.failure,
      listener: (context, state) {
        if (state.failure case final f?) {
          context.showMessage(f.localized(l10n), isError: true);
        }
        if (state.status == BusinessProfileStatus.saved) {
          context
            ..showMessage(l10n.businessProfileSaved)
            ..pop();
        }
      },
      buildWhen: (a, b) =>
          a.status != b.status ||
          a.fieldErrors != b.fieldErrors ||
          a.profile.countryCode != b.profile.countryCode ||
          a.profile.unit != b.profile.unit ||
          a.profile.defaultDeliveryDays != b.profile.defaultDeliveryDays ||
          a.profile.reminderHour != b.profile.reminderHour ||
          a.profile.currencyCode != b.profile.currencyCode,
      builder: (context, state) => Scaffold(
        appBar: AppBar(title: Text(l10n.businessProfileTitle)),
        body: state.status == BusinessProfileStatus.loading
            ? const LoadingView()
            : _ProfileForm(state: state),
        bottomNavigationBar: state.status == BusinessProfileStatus.loading
            ? null
            : SafeArea(
                child: Padding(
                  padding: Space.screen,
                  child: AppButton(
                    label: l10n.actionSave,
                    icon: Icons.check,
                    expand: true,
                    isLoading: state.status == BusinessProfileStatus.saving,
                    onPressed: context.read<BusinessProfileCubit>().save,
                  ),
                ),
              ),
      ),
    );
  }
}

class _ProfileForm extends StatefulWidget {
  const new({required this.state});

  final BusinessProfileState state;

  @override
  State<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<_ProfileForm> {
  BusinessProfile get _p => widget.state.profile;
  late final _name = TextEditingController(text: _p.name);
  late final _owner = TextEditingController(text: _p.ownerName);
  late final _phone = TextEditingController(text: _p.phone);
  late final _whatsapp = TextEditingController(text: _p.whatsapp);
  late final _address = TextEditingController(text: _p.address);
  late final _symbol = TextEditingController(text: _p.currencySymbol);
  late final _tax = TextEditingController(
    text: _p.taxPercent == 0 ? '' : _trim(_p.taxPercent),
  );
  late final _express = TextEditingController(
    text: _p.expressPercent == 0 ? '' : '${_p.expressPercent}',
  );
  late final _prefix = TextEditingController(text: _p.orderPrefix);
  late final _terms = TextEditingController(text: _p.invoiceTerms);

  static String _trim(double v) =>
      v == v.roundToDouble() ? v.round().toString() : v.toString();

  @override
  void didUpdateWidget(_ProfileForm old) {
    super.didUpdateWidget(old);
    // Picking a country changes the symbol behind the field's back.
    if (old.state.profile.currencyCode != _p.currencyCode) {
      _symbol.text = _p.currencySymbol;
    }
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _owner,
      _phone,
      _whatsapp,
      _address,
      _symbol,
      _tax,
      _express,
      _prefix,
      _terms,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<BusinessProfileCubit>();
    final errors = widget.state.fieldErrors;
    final country = CountryPreset.byCode(_p.countryCode);
    final hourLabel = context.shop.time(
      DateTime(2000, 1, 1, _p.reminderHour).toUtc(),
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: maxContentWidth),
        child: ListView(
          padding: Space.screen,
          children: [
            FormGroup(
              title: l10n.setupShopSection,
              icon: Icons.storefront_outlined,
              subtitle: l10n.businessShopSectionHint,
              children: [
                TextField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  onChanged: (v) => cubit.update((p) => p.copyWith(name: v)),
                  decoration: InputDecoration(
                    labelText: l10n.setupShopName,
                    prefixIcon: const Icon(Icons.storefront_outlined),
                    errorText: errors['name'] == null
                        ? null
                        : l10n.setupNameRequired,
                  ),
                ),
                TextField(
                  controller: _owner,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                  onChanged: (v) =>
                      cubit.update((p) => p.copyWith(ownerName: v)),
                  decoration: InputDecoration(
                    labelText: l10n.setupOwnerName,
                    prefixIcon: const Icon(Icons.person_outline),
                  ),
                ),
              ],
            ),
            FormGroup(
              title: l10n.setupContactSection,
              icon: Icons.contact_phone_outlined,
              subtitle: l10n.businessContactSectionHint,
              children: [
                TextField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  onChanged: (v) => cubit.update((p) => p.copyWith(phone: v)),
                  decoration: InputDecoration(
                    labelText: l10n.setupPhone,
                    prefixIcon: const Icon(Icons.call_outlined),
                  ),
                ),
                TextField(
                  controller: _whatsapp,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  onChanged: (v) =>
                      cubit.update((p) => p.copyWith(whatsapp: v)),
                  decoration: InputDecoration(
                    labelText: l10n.setupWhatsApp,
                    prefixIcon: const Icon(Icons.chat_outlined),
                  ),
                ),
                TextField(
                  controller: _address,
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 1,
                  maxLines: 3,
                  onChanged: (v) => cubit.update((p) => p.copyWith(address: v)),
                  decoration: InputDecoration(
                    labelText: l10n.setupAddress,
                    prefixIcon: const Icon(Icons.place_outlined),
                  ),
                ),
              ],
            ),
            FormGroup(
              title: l10n.setupRegionSection,
              icon: Icons.public,
              subtitle: l10n.businessRegionSectionHint,
              children: [
                FormPickerRow(
                  icon: Icons.flag_outlined,
                  label: l10n.businessCountry,
                  value:
                      '${country?.name ?? _p.countryCode} · ${_p.currencyCode}',
                  onTap: () async {
                    final picked = await showCountrySheet(
                      context,
                      currentCode: _p.countryCode,
                    );
                    if (picked != null) cubit.countryChanged(picked);
                  },
                ),
                TextField(
                  controller: _symbol,
                  onChanged: (v) =>
                      cubit.update((p) => p.copyWith(currencySymbol: v.trim())),
                  decoration: InputDecoration(
                    labelText: l10n.businessCurrencySymbol,
                    prefixIcon: const Icon(Icons.payments_outlined),
                  ),
                ),
                Text(
                  l10n.businessUnit,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SegmentedButton<MeasurementUnit>(
                  showSelectedIcon: false,
                  segments: [
                    for (final u in MeasurementUnit.values)
                      ButtonSegment(value: u, label: Text(l10n.unit(u))),
                  ],
                  selected: {_p.unit},
                  onSelectionChanged: (s) =>
                      cubit.update((p) => p.copyWith(unit: s.single)),
                ),
              ],
            ),
            FormGroup(
              title: l10n.businessOrdersSection,
              icon: Icons.receipt_long_outlined,
              subtitle: l10n.businessOrdersSectionHint,
              children: [
                TextField(
                  controller: _prefix,
                  onChanged: (v) =>
                      cubit.update((p) => p.copyWith(orderPrefix: v)),
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(
                    labelText: l10n.businessOrderPrefix,
                    prefixIcon: const Icon(Icons.tag),
                    helperText: l10n.businessNextOrder(
                      '${_p.orderPrefix}${_p.nextOrderNumber}',
                    ),
                    errorText: errors['prefix'] == null
                        ? null
                        : l10n.businessPrefixRequired,
                  ),
                ),
                FormStepperRow(
                  icon: Icons.event_available_outlined,
                  label: l10n.businessDeliveryDays,
                  value: l10n.businessDays(_p.defaultDeliveryDays),
                  onMinus: _p.defaultDeliveryDays > 0
                      ? () => cubit.update(
                          (p) => p.copyWith(
                            defaultDeliveryDays: p.defaultDeliveryDays - 1,
                          ),
                        )
                      : null,
                  onPlus: _p.defaultDeliveryDays < 90
                      ? () => cubit.update(
                          (p) => p.copyWith(
                            defaultDeliveryDays: p.defaultDeliveryDays + 1,
                          ),
                        )
                      : null,
                ),
                TextField(
                  controller: _tax,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp('[0-9.]')),
                  ],
                  onChanged: (v) => cubit.update(
                    (p) => p.copyWith(
                      taxPercent: (double.tryParse(v) ?? 0).clamp(0, 100),
                    ),
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.businessTax,
                    suffixText: '%',
                    prefixIcon: const Icon(Icons.percent),
                    helperText: l10n.businessTaxHint,
                  ),
                ),
                TextField(
                  key: const Key('business-express'),
                  controller: _express,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(3),
                  ],
                  onChanged: (v) => cubit.update(
                    (p) => p.copyWith(
                      expressPercent: (int.tryParse(v) ?? 0).clamp(
                        0,
                        BusinessProfileCubit.maxExpressPercent,
                      ),
                    ),
                  ),
                  decoration: InputDecoration(
                    labelText: l10n.businessExpressPercent,
                    suffixText: '%',
                    prefixIcon: const Icon(Icons.bolt),
                    helperText: l10n.businessExpressPercentHint,
                    helperMaxLines: 2,
                  ),
                ),
                FormPickerRow(
                  icon: Icons.notifications_active_outlined,
                  label: l10n.businessReminderTime,
                  value: hourLabel,
                  trailing: Icon(
                    Icons.schedule,
                    color: context.colors.onSurfaceVariant,
                  ),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay(hour: _p.reminderHour, minute: 0),
                    );
                    if (picked != null) {
                      cubit.update(
                        (p) => p.copyWith(reminderHour: picked.hour),
                      );
                    }
                  },
                ),
              ],
            ),
            FormGroup(
              title: l10n.businessInvoiceSection,
              icon: Icons.description_outlined,
              subtitle: l10n.businessInvoiceSectionHint,
              children: [
                TextField(
                  controller: _terms,
                  minLines: 3,
                  maxLines: 6,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (v) =>
                      cubit.update((p) => p.copyWith(invoiceTerms: v)),
                  decoration: InputDecoration(
                    labelText: l10n.businessInvoiceTerms,
                    hintText: l10n.businessInvoiceTermsHint,
                    alignLabelWithHint: true,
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

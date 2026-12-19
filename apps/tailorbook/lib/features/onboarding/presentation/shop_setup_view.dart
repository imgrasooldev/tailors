import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/domain/entities/business_profile.dart';
import '../../../core/presentation/labels.dart';
import '../../../core/presentation/theme/tailor_theme.dart';
import '../../../core/presentation/widgets/form_widgets.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/presentation/failure_message.dart';
import 'onboarding_page.dart';
import 'shop_setup_cubit.dart';

/// "Tell us about your shop" — the only form before the app opens.
class ShopSetupView extends StatelessWidget {
  const new({this.onLanguageChanged, super.key});

  final LocaleSetter? onLanguageChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<ShopSetupCubit, ShopSetupState>(
      listenWhen: (a, b) => a.failure != b.failure && b.failure != null,
      listener: (context, state) =>
          context.showMessage(state.failure!.localized(l10n), isError: true),
      buildWhen: (a, b) =>
          a.status != b.status ||
          a.fieldErrors != b.fieldErrors ||
          a.country != b.country ||
          a.unit != b.unit,
      builder: (context, state) => state.status == ShopSetupStatus.loading
          ? const LoadingView()
          : _SetupForm(state: state, onLanguageChanged: onLanguageChanged),
    );
  }
}

class _SetupForm extends StatefulWidget {
  const new({required this.state, this.onLanguageChanged});

  final ShopSetupState state;
  final LocaleSetter? onLanguageChanged;

  @override
  State<_SetupForm> createState() => _SetupFormState();
}

class _SetupFormState extends State<_SetupForm> {
  late final _name = TextEditingController(text: widget.state.name);
  late final _owner = TextEditingController(text: widget.state.ownerName);
  late final _phone = TextEditingController(text: widget.state.phone);
  late final _whatsapp = TextEditingController(text: widget.state.whatsapp);
  late final _address = TextEditingController(text: widget.state.address);

  @override
  void dispose() {
    for (final c in [_name, _owner, _phone, _whatsapp, _address]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _error(String field) => switch (widget.state.fieldErrors[field]) {
    ShopSetupState.nameRequired => context.l10n.setupNameRequired,
    ShopSetupState.phoneInvalid => context.l10n.setupPhoneInvalid,
    null => null,
    _ => context.l10n.errorValidation,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<ShopSetupCubit>();
    final state = widget.state;
    final language = Localizations.localeOf(context).languageCode;

    return Column(
      children: [
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxContentWidth),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  Space.md,
                  0,
                  Space.md,
                  Space.lg,
                ),
                children: [
                  Text(l10n.setupHeadline, style: context.text.headlineSmall),
                  Space.gapXs,
                  Text(
                    l10n.setupSubtitle,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                  Space.gapMd,
                  const _GuestBanner(),
                  Space.gapMd,
                  FormSection(
                    icon: Icons.storefront_outlined,
                    title: l10n.setupShopSection,
                    subtitle: l10n.setupShopSectionHint,
                    children: [
                      TextField(
                        key: const Key('setup-name'),
                        controller: _name,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        onChanged: cubit.nameChanged,
                        decoration: InputDecoration(
                          labelText: l10n.setupShopName,
                          hintText: l10n.setupShopNameHint,
                          prefixIcon: const Icon(Icons.storefront_outlined),
                          errorText: _error('name'),
                        ),
                      ),
                      TextField(
                        controller: _owner,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        onChanged: cubit.ownerChanged,
                        decoration: InputDecoration(
                          labelText: l10n.setupOwnerName,
                          prefixIcon: const Icon(Icons.person_outline),
                        ),
                      ),
                    ],
                  ),
                  Space.gapMd,
                  FormSection(
                    icon: Icons.contact_phone_outlined,
                    title: l10n.setupContactSection,
                    subtitle: l10n.setupContactSectionHint,
                    children: [
                      TextField(
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        onChanged: cubit.phoneChanged,
                        decoration: InputDecoration(
                          labelText: l10n.setupPhone,
                          prefixIcon: const Icon(Icons.call_outlined),
                          errorText: _error('phone'),
                        ),
                      ),
                      TextField(
                        controller: _whatsapp,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        onChanged: cubit.whatsappChanged,
                        decoration: InputDecoration(
                          labelText: l10n.setupWhatsApp,
                          prefixIcon: const Icon(Icons.chat_outlined),
                          errorText: _error('whatsapp'),
                        ),
                      ),
                      TextField(
                        controller: _address,
                        minLines: 1,
                        maxLines: 3,
                        textCapitalization: TextCapitalization.sentences,
                        onChanged: cubit.addressChanged,
                        decoration: InputDecoration(
                          labelText: l10n.setupAddress,
                          prefixIcon: const Icon(Icons.place_outlined),
                        ),
                      ),
                    ],
                  ),
                  Space.gapMd,
                  FormSection(
                    icon: Icons.public,
                    title: l10n.setupRegionSection,
                    subtitle: l10n.setupRegionSectionHint,
                    gap: Space.sm + Space.xs,
                    children: [
                      FormPickerRow(
                        icon: Icons.flag_outlined,
                        label: l10n.setupCountry,
                        value:
                            '${state.country.name} · '
                            '${state.country.currencyCode} '
                            '(${state.country.currencySymbol})',
                        onTap: () async {
                          final picked = await pickCountry(
                            context,
                            state.country,
                          );
                          if (picked != null) cubit.countryChanged(picked);
                        },
                      ),
                      _FieldLabel(l10n.setupUnit),
                      SegmentedButton<MeasurementUnit>(
                        showSelectedIcon: false,
                        segments: [
                          for (final u in MeasurementUnit.values)
                            ButtonSegment(value: u, label: Text(l10n.unit(u))),
                        ],
                        selected: {state.unit},
                        onSelectionChanged: (s) => cubit.unitChanged(s.single),
                      ),
                      if (widget.onLanguageChanged case final setLocale?) ...[
                        _FieldLabel(l10n.settingsLanguage),
                        SegmentedButton<String>(
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(value: 'en', label: Text('English')),
                            ButtonSegment(value: 'ur', label: Text('اردو')),
                          ],
                          selected: {if (language == 'ur') 'ur' else 'en'},
                          onSelectionChanged: (s) =>
                              setLocale(Locale(s.single)),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: Space.screen,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: maxContentWidth),
                child: AppButton(
                  key: const Key('setup-submit'),
                  label: l10n.setupSubmit,
                  icon: Icons.arrow_forward,
                  expand: true,
                  isLoading: state.status == ShopSetupStatus.saving,
                  onPressed: cubit.submit,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GuestBanner extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.successContainer,
        borderRadius: Corners.mdBorder,
      ),
      child: Padding(
        padding: const EdgeInsets.all(Space.sm + Space.xs),
        child: Row(
          children: [
            Icon(Icons.verified_user_outlined, color: palette.success),
            const SizedBox(width: Space.sm + Space.xs),
            Expanded(
              child: Text(
                context.l10n.setupGuestNote,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: Space.xs, top: Space.xs),
    child: Text(
      text,
      style: context.text.bodyMedium?.copyWith(
        color: context.colors.onSurfaceVariant,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

/// Searchable list of countries with their currency.
Future<CountryPreset?> pickCountry(
  BuildContext context,
  CountryPreset current,
) => showModalBottomSheet<CountryPreset>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => DraggableScrollableSheet(
    expand: false,
    initialChildSize: 0.8,
    builder: (context, controller) =>
        _CountryList(controller: controller, current: current),
  ),
);

class _CountryList extends StatefulWidget {
  const new({required this.controller, required this.current});

  final ScrollController controller;
  final CountryPreset current;

  @override
  State<_CountryList> createState() => _CountryListState();
}

class _CountryListState extends State<_CountryList> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final countries = CountryPreset.all
        .where(
          (c) =>
              q.isEmpty ||
              c.name.toLowerCase().contains(q) ||
              c.currencyCode.toLowerCase().contains(q),
        )
        .toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.md, Space.sm),
          child: SearchBar(
            hintText: context.l10n.setupCountrySearch,
            leading: const Icon(Icons.search),
            elevation: const WidgetStatePropertyAll(0),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: ListView.builder(
            controller: widget.controller,
            itemCount: countries.length,
            itemBuilder: (context, i) {
              final c = countries[i];
              final selected = c.code == widget.current.code;
              return ListTile(
                selected: selected,
                leading: CircleAvatar(
                  child: Text(c.code, style: context.text.labelMedium),
                ),
                title: Text(c.name),
                subtitle: Text('${c.currencyCode} · ${c.currencySymbol}'),
                trailing: selected ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(context, c),
              );
            },
          ),
        ),
      ],
    );
  }
}

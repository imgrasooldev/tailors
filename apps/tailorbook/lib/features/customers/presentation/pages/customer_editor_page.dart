import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/entities/customer.dart';
import '../../../../core/presentation/labels.dart';
import '../../../../core/presentation/routes.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../core/presentation/theme/tailor_theme.dart';
import '../../../../core/presentation/widgets/form_widgets.dart';
import '../../../../core/presentation/widgets/tailor_widgets.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/presentation/failure_message.dart';
import '../editor/customer_editor_cubit.dart';

class CustomerEditorPage extends StatelessWidget {
  const new({required this.clock, super.key});

  final Clock clock;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<CustomerEditorCubit, CustomerEditorState>(
      listenWhen: (p, c) => p.status != c.status || p.failure != c.failure,
      listener: (context, state) {
        if (state.failure case final failure?) {
          context.showMessage(failure.localized(l10n), isError: true);
        }
        switch (state.status) {
          case CustomerEditorStatus.saved:
            context.showMessage(l10n.customerSaved);
            // A brand-new customer opens on their profile, ready for
            // measurements; an edit just closes.
            if (state.isNew && state.savedId != null) {
              context.pushReplacement(AppRoutes.customer(state.savedId!));
            } else {
              context.pop();
            }
          case CustomerEditorStatus.deleted:
            context
              ..showMessage(l10n.customerDeleted)
              ..go(AppRoutes.customers);
          case _:
            break;
        }
      },
      buildWhen: (p, c) =>
          p.status != c.status ||
          p.fieldErrors != c.fieldErrors ||
          p.duplicates != c.duplicates ||
          p.familyHead != c.familyHead,
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          title: Text(
            state.isFamilyMember
                ? (state.isNew
                      ? l10n.customerNewFamily
                      : l10n.customerEditFamily)
                : (state.isNew ? l10n.customerNew : l10n.customerEdit),
          ),
          actions: [
            if (!state.isNew)
              IconButton(
                tooltip: l10n.actionDelete,
                icon: const Icon(Icons.delete_outline),
                onPressed: state.isBusy ? null : () => _confirmDelete(context),
              ),
          ],
        ),
        body: state.status == CustomerEditorStatus.loading
            ? const LoadingView()
            : _Form(state: state, clock: clock),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: Space.screen,
            child: AppButton(
              label: l10n.actionSave,
              icon: Icons.check,
              expand: true,
              isLoading: state.status == CustomerEditorStatus.saving,
              onPressed: context.read<CustomerEditorCubit>().save,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final l10n = context.l10n;
    final cubit = context.read<CustomerEditorCubit>();
    final yes = await confirm(
      context,
      title: l10n.customerDeleteTitle,
      message: l10n.customerDeleteMessage,
      confirmLabel: l10n.actionDelete,
      cancelLabel: l10n.actionCancel,
      isDestructive: true,
    );
    if (yes) await cubit.delete();
  }
}

class _Form extends StatefulWidget {
  const new({required this.state, required this.clock});

  final CustomerEditorState state;
  final Clock clock;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  late final CustomerDraft _initial = widget.state.draft;
  late final _name = TextEditingController(text: _initial.name);
  late final _phone = TextEditingController(text: _initial.phone);
  late final _whatsapp = TextEditingController(text: _initial.whatsapp);
  late final _email = TextEditingController(text: _initial.email);
  late final _address = TextEditingController(text: _initial.address);
  late final _notes = TextEditingController(text: _initial.notes);
  late final _relation = TextEditingController(text: _initial.relation);
  late bool _sameWhatsApp =
      _initial.whatsapp.isEmpty || _initial.whatsapp == _initial.phone;

  CustomerEditorCubit get _cubit => context.read<CustomerEditorCubit>();

  @override
  void dispose() {
    for (final c in [
      _name,
      _phone,
      _whatsapp,
      _email,
      _address,
      _notes,
      _relation,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _error(String field) {
    final l10n = context.l10n;
    return switch (widget.state.fieldErrors[field]) {
      CustomerDraft.nameRequired => l10n.customerNameRequired,
      CustomerDraft.phoneInvalid => l10n.customerPhoneInvalid,
      CustomerDraft.emailInvalid => l10n.customerEmailInvalid,
      _ => null,
    };
  }

  void _phoneChanged(String value) {
    _cubit.update(
      (d) => d.copyWith(phone: value, whatsapp: _sameWhatsApp ? value : null),
    );
    if (_sameWhatsApp) _whatsapp.text = value;
    if (value.replaceAll(RegExp(r'\D'), '').length >= 7) {
      unawaited(_cubit.checkDuplicates());
    }
  }

  Future<void> _pickBirthday() async {
    final draft = _cubit.state.draft;
    final now = widget.clock.nowUtc().toLocal();
    final picked = await showDatePicker(
      context: context,
      initialDate: draft.birthday?.toLocal() ?? DateTime(now.year - 30),
      firstDate: DateTime(1920),
      lastDate: now,
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );
    if (picked != null) {
      _cubit.update(
        (d) => d.copyWith(
          birthday: DateTime.utc(picked.year, picked.month, picked.day),
        ),
      );
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = widget.state;
    final draft = context.select<CustomerEditorCubit, CustomerDraft>(
      (c) => c.state.draft,
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: maxContentWidth),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            Space.md,
            Space.sm,
            Space.md,
            Space.xl,
          ),
          children: [
            if (state.familyHead case final head?) ...[
              Card(
                color: context.colors.secondaryContainer,
                child: ListTile(
                  leading: CustomerAvatar(name: head.name, radius: 18),
                  title: Text(l10n.customerFamilyOf(head.name)),
                  subtitle: Text(head.code),
                ),
              ),
              Space.gapMd,
            ],
            FormSection(
              icon: Icons.contact_phone_outlined,
              title: l10n.customerSectionContact,
              subtitle: l10n.customerSectionContactHint,
              children: [
                TextField(
                  controller: _name,
                  autofocus: state.isNew,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                  maxLength: 120,
                  buildCounter: _noCounter,
                  onChanged: (v) => _cubit.update((d) => d.copyWith(name: v)),
                  decoration: InputDecoration(
                    labelText: l10n.customerName,
                    hintText: l10n.customerNameHint,
                    prefixIcon: const Icon(Icons.person_outline),
                    errorText: _error('name'),
                  ),
                ),
                if (state.isFamilyMember)
                  TextField(
                    controller: _relation,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.next,
                    onChanged: (v) =>
                        _cubit.update((d) => d.copyWith(relation: v)),
                    decoration: InputDecoration(
                      labelText: l10n.customerRelation,
                      hintText: l10n.customerRelationHint,
                      prefixIcon: const Icon(Icons.family_restroom),
                    ),
                  ),
                TextField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ()\-]')),
                  ],
                  onChanged: _phoneChanged,
                  decoration: InputDecoration(
                    labelText: l10n.customerPhone,
                    hintText: l10n.customerPhoneHint,
                    prefixIcon: const Icon(Icons.phone_outlined),
                    errorText: _error('phone'),
                  ),
                ),
                if (state.duplicates.isNotEmpty)
                  _DuplicateWarning(state: state),
                FormSwitchRow(
                  icon: Icons.chat_outlined,
                  title: l10n.customerWhatsAppSame,
                  value: _sameWhatsApp,
                  onChanged: (value) {
                    setState(() => _sameWhatsApp = value);
                    if (value) {
                      _whatsapp.text = _phone.text;
                      _cubit.update((d) => d.copyWith(whatsapp: _phone.text));
                    }
                  },
                ),
                if (!_sameWhatsApp)
                  TextField(
                    controller: _whatsapp,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    onChanged: (v) =>
                        _cubit.update((d) => d.copyWith(whatsapp: v)),
                    decoration: InputDecoration(
                      labelText: l10n.customerWhatsApp,
                      hintText: l10n.customerPhoneHint,
                      prefixIcon: const Icon(Icons.chat_outlined),
                      errorText: _error('whatsapp'),
                    ),
                  ),
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  onChanged: (v) => _cubit.update((d) => d.copyWith(email: v)),
                  decoration: InputDecoration(
                    labelText: '${l10n.customerEmail} (${l10n.commonOptional})',
                    prefixIcon: const Icon(Icons.alternate_email),
                    errorText: _error('email'),
                  ),
                ),
                TextField(
                  controller: _address,
                  textCapitalization: TextCapitalization.sentences,
                  autofillHints: const [AutofillHints.fullStreetAddress],
                  minLines: 1,
                  maxLines: 3,
                  onChanged: (v) =>
                      _cubit.update((d) => d.copyWith(address: v)),
                  decoration: InputDecoration(
                    labelText:
                        '${l10n.customerAddress} (${l10n.commonOptional})',
                    prefixIcon: const Icon(Icons.location_on_outlined),
                  ),
                ),
              ],
            ),
            Space.gapMd,
            FormSection(
              icon: Icons.badge_outlined,
              title: l10n.customerSectionPersonal,
              subtitle: l10n.customerSectionPersonalHint,
              children: [
                SegmentedButton<Gender>(
                  showSelectedIcon: false,
                  segments: [
                    for (final g in [Gender.male, Gender.female, Gender.other])
                      ButtonSegment(
                        value: g,
                        label: _OneLine(l10n.gender(g)),
                        icon: Icon(switch (g) {
                          Gender.male => Icons.man,
                          Gender.female => Icons.woman,
                          _ => Icons.person_outline,
                        }),
                      ),
                  ],
                  emptySelectionAllowed: true,
                  selected: {
                    if (draft.gender != Gender.unspecified) draft.gender,
                  },
                  onSelectionChanged: (s) => _cubit.update(
                    (d) => d.copyWith(
                      gender: s.isEmpty ? Gender.unspecified : s.first,
                    ),
                  ),
                ),
                FormPickerRow(
                  icon: Icons.cake_outlined,
                  label: l10n.customerBirthday,
                  value: draft.birthday == null
                      ? l10n.customerBirthdayNotSet
                      : context.shop.date(draft.birthday!),
                  placeholder: draft.birthday == null,
                  onTap: _pickBirthday,
                  trailing: draft.birthday == null
                      ? Icon(
                          Icons.edit_calendar_outlined,
                          color: context.colors.onSurfaceVariant,
                        )
                      : IconButton(
                          tooltip: l10n.actionClear,
                          icon: const Icon(Icons.close),
                          onPressed: () => _cubit.update(
                            (d) => d.copyWith(clearBirthday: true),
                          ),
                        ),
                ),
                FormSwitchRow(
                  icon: Icons.star_rounded,
                  title: l10n.customerVip,
                  subtitle: l10n.customerVipHint,
                  value: draft.isVip,
                  onChanged: (v) => _cubit.update((d) => d.copyWith(isVip: v)),
                ),
              ],
            ),
            Space.gapMd,
            FormSection(
              icon: Icons.sticky_note_2_outlined,
              title: l10n.commonNotes,
              subtitle: l10n.customerNotesSectionHint,
              children: [
                TextField(
                  controller: _notes,
                  minLines: 3,
                  maxLines: 8,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (v) => _cubit.update((d) => d.copyWith(notes: v)),
                  decoration: InputDecoration(
                    hintText: l10n.customerNotesHint,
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

class _DuplicateWarning extends StatelessWidget {
  const new({required this.state});

  final CustomerEditorState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final other = state.duplicates.first;
    return Padding(
      padding: EdgeInsets.zero,
      child: Card(
        color: palette.warningContainer,
        child: ListTile(
          leading: Icon(Icons.info_outline, color: palette.warning),
          title: Text(
            l10n.customerDuplicateTitle,
            style: TextStyle(
              color: palette.warning,
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Text(l10n.customerDuplicateMessage(other.name, other.code)),
          trailing: TextButton(
            onPressed: () => context.push(AppRoutes.customer(other.id)),
            child: Text(l10n.customerDuplicateOpen),
          ),
        ),
      ),
    );
  }
}

Widget? _noCounter(
  BuildContext context, {
  required int currentLength,
  required bool isFocused,
  required int? maxLength,
}) => null;

/// Segment label that shrinks instead of wrapping on narrow phones.
class _OneLine extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1));
}

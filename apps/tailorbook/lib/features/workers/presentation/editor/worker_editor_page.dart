import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/entities/worker.dart';
import '../../../../core/presentation/format/money_format.dart';
import '../../../../core/presentation/routes.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/presentation/failure_message.dart';
import '../widgets/worker_widgets.dart';
import 'worker_editor_cubit.dart';

class WorkerEditorPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<WorkerEditorCubit, WorkerEditorState>(
      listenWhen: (p, c) => p.status != c.status || p.failure != c.failure,
      listener: (context, state) {
        if (state.failure case final failure?) {
          context.showMessage(failure.localized(l10n), isError: true);
        }
        switch (state.status) {
          case WorkerEditorStatus.saved:
            context.showMessage(l10n.workerSaved);
            // A new karigar opens on their sheet; an edit just closes.
            if (state.isNew && state.savedId != null) {
              context.pushReplacement(AppRoutes.worker(state.savedId!));
            } else {
              context.pop();
            }
          case WorkerEditorStatus.deleted:
            context
              ..showMessage(l10n.workerDeleted)
              ..go(AppRoutes.workers);
          case _:
            break;
        }
      },
      buildWhen: (p, c) =>
          p.status != c.status || p.fieldErrors != c.fieldErrors,
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          title: Text(state.isNew ? l10n.workerNew : l10n.workerEdit),
          actions: [
            if (!state.isNew)
              IconButton(
                tooltip: l10n.actionDelete,
                icon: const Icon(Icons.delete_outline),
                onPressed: state.isBusy ? null : () => _confirmDelete(context),
              ),
          ],
        ),
        body: state.status == WorkerEditorStatus.loading
            ? const LoadingView()
            : _Form(state: state),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: Space.screen,
            child: AppButton(
              label: l10n.actionSave,
              icon: Icons.check,
              expand: true,
              isLoading: state.status == WorkerEditorStatus.saving,
              onPressed: context.read<WorkerEditorCubit>().save,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final l10n = context.l10n;
    final cubit = context.read<WorkerEditorCubit>();
    final yes = await confirm(
      context,
      title: l10n.workerDeleteTitle,
      message: l10n.workerDeleteMessage,
      confirmLabel: l10n.actionDelete,
      cancelLabel: l10n.actionCancel,
      isDestructive: true,
    );
    if (yes) await cubit.delete();
  }
}

class _Form extends StatefulWidget {
  const new({required this.state});

  final WorkerEditorState state;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  late final WorkerDraft _initial = widget.state.draft;
  late final _name = TextEditingController(text: _initial.name);
  late final _phone = TextEditingController(text: _initial.phone);
  late final _skill = TextEditingController(text: _initial.skill);
  late final _notes = TextEditingController(text: _initial.notes);
  final _rates = <String, TextEditingController>{};

  WorkerEditorCubit get _cubit => context.read<WorkerEditorCubit>();

  TextEditingController _rate(String key, MoneyFormat format) =>
      _rates.putIfAbsent(
        key,
        () => TextEditingController(
          text: format.toInput(_initial.rates[key] ?? 0),
        ),
      );

  @override
  void dispose() {
    for (final c in [_name, _phone, _skill, _notes, ..._rates.values]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _error(String field) => switch (widget.state.fieldErrors[field]) {
    WorkerDraft.nameRequired => context.l10n.workerNameRequired,
    WorkerDraft.rateInvalid => context.l10n.workerRateInvalid,
    null => null,
    _ => context.l10n.errorValidation,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final active = context.select<WorkerEditorCubit, bool>(
      (c) => c.state.draft.isActive,
    );
    final garments = shop.catalog.visible;
    return ListView(
      padding: Space.screen,
      children: [
        WorkerSection(
          title: l10n.workerDetailsTitle,
          icon: Icons.badge_outlined,
          children: [
            TextField(
              controller: _name,
              autofocus: _initial.isNew,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              onChanged: _cubit.nameChanged,
              decoration: InputDecoration(
                labelText: l10n.workerName,
                prefixIcon: const Icon(Icons.person_outline),
                errorText: _error('name'),
              ),
            ),
            Space.gapMd,
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-\s]')),
              ],
              onChanged: _cubit.phoneChanged,
              decoration: InputDecoration(
                labelText: l10n.workerPhone,
                prefixIcon: const Icon(Icons.phone_outlined),
              ),
            ),
            Space.gapMd,
            TextField(
              controller: _skill,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              onChanged: _cubit.skillChanged,
              decoration: InputDecoration(
                labelText: l10n.workerSkill,
                hintText: l10n.workerSkillHint,
                prefixIcon: const Icon(Icons.content_cut),
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.workerActive),
              subtitle: Text(l10n.workerActiveHint),
              value: active,
              onChanged: (v) => _cubit.activeChanged(active: v),
            ),
          ],
        ),
        WorkerSection(
          title: l10n.workerRatesTitle,
          icon: Icons.sell_outlined,
          children: [
            Text(
              l10n.workerRatesHint,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
            if (_error('rates') case final error?)
              Padding(
                padding: const EdgeInsets.only(top: Space.xs),
                child: Text(
                  error,
                  style: context.text.bodySmall?.copyWith(
                    color: context.colors.error,
                  ),
                ),
              ),
            for (final garment in garments)
              Padding(
                padding: const EdgeInsets.only(top: Space.sm),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        garment.name.resolve(shop.language),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.bodyLarge,
                      ),
                    ),
                    Space.gapSm,
                    SizedBox(
                      width: 128,
                      child: TextField(
                        key: ValueKey('rate-${garment.key}'),
                        controller: _rate(garment.key, shop.moneyFormat),
                        textAlign: TextAlign.end,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
                        ],
                        onChanged: (v) => _cubit.rateChanged(
                          garment.key,
                          shop.moneyFormat.parse(v),
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          prefixText: '${shop.profile.currencySymbol} ',
                          hintText: '0',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        WorkerSection(
          title: l10n.workerNotes,
          icon: Icons.notes_outlined,
          children: [
            TextField(
              controller: _notes,
              minLines: 2,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              onChanged: _cubit.notesChanged,
            ),
          ],
        ),
      ],
    );
  }
}

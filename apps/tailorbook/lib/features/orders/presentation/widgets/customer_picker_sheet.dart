import 'package:kit_core/kit_core.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/entities/customer.dart';
import '../../../../core/domain/repositories/customer_repository.dart';
import '../../../../core/presentation/widgets/tailor_widgets.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/presentation/failure_message.dart';

/// Search the customer book, or add a walk-in customer with just a name and
/// phone without leaving the order.
Future<Customer?> pickCustomer(
  BuildContext context,
  CustomerRepository customers,
) => showModalBottomSheet<Customer>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => DraggableScrollableSheet(
    expand: false,
    initialChildSize: 0.85,
    minChildSize: 0.5,
    builder: (context, controller) =>
        _CustomerPicker(customers: customers, controller: controller),
  ),
);

class _CustomerPicker extends StatefulWidget {
  const new({required this.customers, required this.controller});

  final CustomerRepository customers;
  final ScrollController controller;

  @override
  State<_CustomerPicker> createState() => _CustomerPickerState();
}

class _CustomerPickerState extends State<_CustomerPicker> {
  String _query = '';
  late Stream<List<Customer>> _stream = widget.customers.watchCustomers();

  void _search(String value) => setState(() {
    _query = value.trim();
    _stream = widget.customers.watchCustomers(query: _query);
  });

  Future<void> _quickAdd() async {
    final created = await showDialog<Customer>(
      context: context,
      builder: (_) =>
          _QuickAddDialog(customers: widget.customers, initialName: _query),
    );
    if (created != null && mounted) Navigator.pop(context, created);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.md),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.orderPickCustomer,
                  style: context.text.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: _quickAdd,
                icon: const Icon(Icons.person_add_alt_1),
                label: Text(l10n.orderQuickAddCustomer),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(Space.md),
          child: TextField(
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: _search,
            decoration: InputDecoration(
              hintText: l10n.orderSearchCustomer,
              prefixIcon: const Icon(Icons.search),
            ),
          ),
        ),
        Expanded(
          child: StreamBuilder<List<Customer>>(
            stream: _stream,
            builder: (context, snapshot) {
              final list = snapshot.data;
              if (list == null) return const LoadingView();
              if (list.isEmpty) {
                return EmptyView(
                  icon: Icons.person_search,
                  title: l10n.orderNoCustomerFound,
                  actionLabel: l10n.orderQuickAddCustomer,
                  onAction: _quickAdd,
                );
              }
              return ListView.builder(
                controller: widget.controller,
                padding: const EdgeInsets.only(bottom: Space.xl),
                itemCount: list.length,
                itemBuilder: (context, index) {
                  final c = list[index];
                  return ListTile(
                    leading: CustomerAvatar(name: c.name, isVip: c.isVip),
                    title: Text(c.name),
                    subtitle: Text(
                      [
                        c.code,
                        c.contactNumber,
                      ].where((s) => s.isNotEmpty).join(' · '),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.pop(context, c),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _QuickAddDialog extends StatefulWidget {
  const new({required this.customers, required this.initialName});

  final CustomerRepository customers;
  final String initialName;

  @override
  State<_QuickAddDialog> createState() => _QuickAddDialogState();
}

class _QuickAddDialogState extends State<_QuickAddDialog> {
  late final _name = TextEditingController(
    text: RegExp(r'\d{3,}').hasMatch(widget.initialName)
        ? ''
        : widget.initialName,
  );
  late final _phone = TextEditingController(
    text: RegExp(r'\d{3,}').hasMatch(widget.initialName)
        ? widget.initialName
        : '',
  );
  Map<String, String> _errors = const {};
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final result = await widget.customers.saveCustomer(
      CustomerDraft(
        name: _name.text,
        phone: _phone.text,
        whatsapp: _phone.text,
      ),
    );
    if (!mounted) return;
    switch (result) {
      case Ok(value: final customer):
        Navigator.pop(context, customer);
      case Err(failure: ValidationFailure(:final fieldErrors)):
        setState(() {
          _errors = fieldErrors;
          _saving = false;
        });
      case Err(:final failure):
        setState(() => _saving = false);
        context.showMessage(failure.localized(context.l10n), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.orderQuickAddCustomer),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _name,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: l10n.orderCustomerName,
              prefixIcon: const Icon(Icons.person_outline),
              errorText: _errors.containsKey('name')
                  ? l10n.orderCustomerNameRequired
                  : null,
            ),
          ),
          Space.gapMd,
          TextField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(
              labelText: l10n.orderCustomerPhone,
              prefixIcon: const Icon(Icons.phone_outlined),
              errorText: _errors.containsKey('phone')
                  ? l10n.orderCustomerPhoneInvalid
                  : null,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(l10n.actionAdd),
        ),
      ],
    );
  }
}

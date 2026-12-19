import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/entities/business_profile.dart';
import '../../../../l10n/l10n.dart';

/// Searchable country list; each country brings its currency.
Future<CountryPreset?> showCountrySheet(
  BuildContext context, {
  required String currentCode,
}) => showModalBottomSheet<CountryPreset>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => DraggableScrollableSheet(
    expand: false,
    initialChildSize: 0.8,
    builder: (context, controller) =>
        _Countries(controller: controller, currentCode: currentCode),
  ),
);

class _Countries extends StatefulWidget {
  const new({required this.controller, required this.currentCode});

  final ScrollController controller;
  final String currentCode;

  @override
  State<_Countries> createState() => _CountriesState();
}

class _CountriesState extends State<_Countries> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final list = CountryPreset.all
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
            hintText: context.l10n.businessCountrySearch,
            leading: const Icon(Icons.search),
            elevation: const WidgetStatePropertyAll(0),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: ListView.builder(
            controller: widget.controller,
            itemCount: list.length,
            itemBuilder: (context, i) {
              final c = list[i];
              final selected = c.code == widget.currentCode;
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

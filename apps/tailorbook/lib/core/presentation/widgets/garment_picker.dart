import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../domain/catalog/garment_library.dart';
import '../labels.dart';
import '../shop/shop_context.dart';

/// Bottom sheet to choose a garment from the shop's library: search in any
/// language, filter by shelf. Returns `null` when dismissed.
Future<GarmentType?> pickGarment(
  BuildContext context, {
  Set<String> highlight = const {},
}) => showModalBottomSheet<GarmentType>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => DraggableScrollableSheet(
    expand: false,
    initialChildSize: 0.85,
    minChildSize: 0.5,
    builder: (context, controller) =>
        _GarmentPicker(controller: controller, highlight: highlight),
  ),
);

class _GarmentPicker extends StatefulWidget {
  const new({required this.controller, required this.highlight});

  final ScrollController controller;

  /// Garments to show first with a dot (e.g. ones already measured).
  final Set<String> highlight;

  @override
  State<_GarmentPicker> createState() => _GarmentPickerState();
}

class _GarmentPickerState extends State<_GarmentPicker> {
  String _query = '';
  GarmentCategory? _category;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final all = shop.catalog.visible;
    final categories = [
      for (final c in GarmentCategory.values)
        if (all.any((g) => g.category == c)) c,
    ];
    final garments =
        all
            .where((g) => _category == null || g.category == _category)
            .where((g) => g.name.matches(_query))
            .toList()
          ..sort((a, b) {
            final ha = widget.highlight.contains(a.key) ? 0 : 1;
            final hb = widget.highlight.contains(b.key) ? 0 : 1;
            return ha.compareTo(hb);
          });

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.md),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.garmentPickerTitle,
                  style: context.text.titleLarge,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.md, Space.sm, Space.md, 0),
          child: SearchBar(
            hintText: l10n.garmentPickerSearch,
            leading: const Icon(Icons.search),
            elevation: const WidgetStatePropertyAll(0),
            onChanged: (value) => setState(() => _query = value),
          ),
        ),
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: Space.md,
              vertical: Space.sm,
            ),
            children: [
              ChoiceChip(
                label: Text(l10n.garmentPickerAll),
                selected: _category == null,
                onSelected: (_) => setState(() => _category = null),
              ),
              for (final c in categories) ...[
                Space.gapSm,
                ChoiceChip(
                  avatar: Icon(TailorIcons.category(c), size: 18),
                  label: Text(l10n.category(c)),
                  selected: _category == c,
                  onSelected: (_) => setState(() => _category = c),
                ),
              ],
            ],
          ),
        ),
        Expanded(
          child: garments.isEmpty
              ? EmptyView(
                  icon: Icons.search_off,
                  title: l10n.garmentPickerEmpty,
                )
              : GridView.builder(
                  controller: widget.controller,
                  padding: const EdgeInsets.fromLTRB(
                    Space.md,
                    Space.xs,
                    Space.md,
                    Space.xl,
                  ),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    mainAxisExtent: 112,
                    crossAxisSpacing: Space.sm,
                    mainAxisSpacing: Space.sm,
                  ),
                  itemCount: garments.length,
                  itemBuilder: (context, index) {
                    final g = garments[index];
                    return GarmentTile(
                      garment: g,
                      highlighted: widget.highlight.contains(g.key),
                      onTap: () => Navigator.pop(context, g),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

/// Card with a garment's icon, name and shelf.
class GarmentTile extends StatelessWidget {
  const new({
    required this.garment,
    required this.onTap,
    this.highlighted = false,
    this.trailing,
    super.key,
  });

  final GarmentType garment;
  final VoidCallback onTap;
  final bool highlighted;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final shop = context.shop;
    final colors = context.colors;
    final price = shop.catalog.priceOf(garment.key);
    return Card(
      color: highlighted
          ? colors.primaryContainer.withValues(alpha: 0.5)
          : null,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(Space.sm + Space.xs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    TailorIcons.category(garment.category),
                    color: colors.primary,
                    size: 22,
                  ),
                  const Spacer(),
                  if (highlighted)
                    Icon(Icons.straighten, size: 16, color: colors.primary),
                  ?trailing,
                ],
              ),
              const Spacer(),
              Text(
                garment.name.resolve(shop.language),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: context.text.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (price > 0)
                Text(
                  shop.money(price),
                  style: context.text.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

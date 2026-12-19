import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/catalog/garment_library.dart';
import '../../../../core/presentation/labels.dart';
import '../../../../core/presentation/routes.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../l10n/l10n.dart';
import '../../../../shared/presentation/failure_message.dart';
import 'garment_library_cubit.dart';

/// Every garment the shop can make: set prices, hide what you never sew,
/// add your own designs.
class GarmentLibraryPage extends StatefulWidget {
  const new({super.key});

  @override
  State<GarmentLibraryPage> createState() => _GarmentLibraryPageState();
}

class _GarmentLibraryPageState extends State<GarmentLibraryPage> {
  String _query = '';
  GarmentCategory? _category;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final catalog = shop.catalog;
    final all = catalog.all;
    final categories = [
      for (final c in GarmentCategory.values)
        if (all.any((g) => g.category == c)) c,
    ];
    final filtered = all
        .where((g) => _category == null || g.category == _category)
        .where((g) => g.name.matches(_query))
        .toList();
    final hiddenCount = all
        .where((g) => catalog.preferenceOf(g.key).hidden)
        .length;

    return BlocListener<GarmentLibraryCubit, GarmentLibraryState>(
      listenWhen: (a, b) => b.failure != null && a.failure != b.failure,
      listener: (context, state) =>
          context.showMessage(state.failure!.localized(l10n), isError: true),
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.garmentLibraryTitle)),
        floatingActionButton: FloatingActionButton.extended(
          heroTag: 'garment-new',
          onPressed: () => context.push(AppRoutes.garmentNew),
          icon: const Icon(Icons.add),
          label: Text(l10n.garmentNew),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxContentWidth),
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      Space.md,
                      Space.sm,
                      Space.md,
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.garmentLibrarySummary(all.length, hiddenCount),
                          style: context.text.bodyMedium?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                        Space.gapSm,
                        SearchBar(
                          hintText: l10n.garmentPickerSearch,
                          leading: const Icon(Icons.search),
                          elevation: const WidgetStatePropertyAll(0),
                          onChanged: (v) => setState(() => _query = v),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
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
                ),
                if (filtered.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyView(
                      icon: Icons.search_off,
                      title: l10n.garmentPickerEmpty,
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      Space.md,
                      0,
                      Space.md,
                      Space.xxl * 2,
                    ),
                    sliver: SliverList.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => Space.gapSm,
                      itemBuilder: (context, i) =>
                          _GarmentRow(garment: filtered[i]),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GarmentRow extends StatelessWidget {
  const new({required this.garment});

  final GarmentType garment;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final pref = shop.catalog.preferenceOf(garment.key);
    final colors = context.colors;
    final visible = !pref.hidden;

    return Card(
      child: InkWell(
        onTap: () => context.push(AppRoutes.garmentEdit(garment.key)),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            Space.md,
            Space.sm,
            Space.xs,
            Space.sm,
          ),
          child: Row(
            children: [
              AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: visible ? 1 : 0.4,
                child: CircleAvatar(
                  backgroundColor: colors.primaryContainer,
                  foregroundColor: colors.onPrimaryContainer,
                  child: Icon(TailorIcons.category(garment.category), size: 20),
                ),
              ),
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      garment.name.resolve(shop.language),
                      style: context.text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: visible ? null : colors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      [
                        l10n.category(garment.category),
                        l10n.garmentFieldCount(garment.fieldKeys.length),
                        if (pref.price > 0)
                          shop.money(pref.price)
                        else
                          l10n.garmentNoPrice,
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: visible,
                onChanged: (v) => context.read<GarmentLibraryCubit>().setHidden(
                  pref,
                  hidden: !v,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

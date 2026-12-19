import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/entities/business_profile.dart';
import '../../../../core/domain/entities/customer.dart';
import '../../../../core/domain/entities/measurement.dart';
import '../../../../core/domain/entities/order.dart';
import '../../../../core/presentation/labels.dart';
import '../../../../core/presentation/routes.dart';
import '../../../../core/presentation/shop/shop_context.dart';
import '../../../../core/presentation/theme/tailor_theme.dart';
import '../../../../core/presentation/util/contact_launcher.dart';
import '../../../../core/presentation/widgets/tailor_widgets.dart';
import '../../../../l10n/l10n.dart';
import '../detail/customer_detail_cubit.dart';

/// One customer's whole page in the diary: contact, money, measurements,
/// orders and family — every section live.
class CustomerDetailPage extends StatelessWidget {
  const new({required this.clock, super.key});

  final Clock clock;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<CustomerDetailCubit>().state;
    return switch (state) {
      CustomerDetailState(status: CustomerDetailStatus.loading) =>
        const Scaffold(body: LoadingView()),
      CustomerDetailState(status: CustomerDetailStatus.notFound) => Scaffold(
        appBar: AppBar(),
        body: EmptyView(
          icon: Icons.person_off_outlined,
          title: l10n.errorNotFound,
        ),
      ),
      CustomerDetailState(status: CustomerDetailStatus.failure) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(title: l10n.errorStorage),
      ),
      CustomerDetailState(customer: final customer?) => _Loaded(
        state: state,
        customer: customer,
        now: clock.nowUtc(),
      ),
      _ => const Scaffold(body: LoadingView()),
    };
  }
}

class _Loaded extends StatelessWidget {
  const new({required this.state, required this.customer, required this.now});

  final CustomerDetailState state;
  final Customer customer;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'customer-order-fab',
        onPressed: () =>
            context.push(AppRoutes.orderNew(customerId: customer.id)),
        icon: const Icon(Icons.add_shopping_cart),
        label: Text(l10n.customerNewOrder),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            title: Text(customer.name),
            actions: [
              IconButton(
                tooltip: l10n.actionEdit,
                icon: const Icon(Icons.edit_outlined),
                onPressed: () =>
                    context.push(AppRoutes.customerEdit(customer.id)),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: maxContentWidth),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.md,
                    0,
                    Space.md,
                    Space.xxl * 2,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Hero(customer: customer, head: state.familyHead),
                      Space.gapMd,
                      _MoneyRow(state: state),
                      _MeasurementsSection(state: state, customer: customer),
                      _OrdersSection(
                        state: state,
                        customer: customer,
                        now: now,
                      ),
                      if (customer.familyHeadId == null)
                        _FamilySection(state: state, customer: customer),
                      if (customer.notes.isNotEmpty ||
                          customer.address.isNotEmpty ||
                          customer.email.isNotEmpty)
                        _AboutSection(customer: customer),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const new({required this.customer, required this.head});

  final Customer customer;
  final Customer? head;

  Future<void> _whatsApp(BuildContext context) async {
    final l10n = context.l10n;
    final shop = context.shopNow;
    final ok = await ContactLauncher.whatsApp(
      customer.contactNumber,
      l10n.customerWhatsAppGreeting(customer.name, shop.profile.name),
      dialCode: CountryPreset.byCode(shop.profile.countryCode)?.dialCode ?? '',
    );
    if (!ok && context.mounted) {
      context.showMessage(l10n.openFailed, isError: true);
    }
  }

  Future<void> _call(BuildContext context) async {
    final ok = await ContactLauncher.call(
      customer.phone.isNotEmpty ? customer.phone : customer.whatsapp,
    );
    if (!ok && context.mounted) {
      context.showMessage(context.l10n.openFailed, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final palette = context.palette;
    final hasNumber = customer.contactNumber.isNotEmpty;
    const onHero = Colors.white;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: Corners.lgBorder,
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [palette.heroStart, palette.heroEnd],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(Space.md + Space.xs),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Hero(
                  tag: 'customer-avatar-${customer.id}',
                  child: CustomerAvatar(
                    name: customer.name,
                    radius: 32,
                    isVip: customer.isVip,
                  ),
                ),
                Space.gapMd,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customer.name,
                        style: context.text.headlineSmall?.copyWith(
                          color: onHero,
                        ),
                      ),
                      const SizedBox(height: Space.xxs),
                      Wrap(
                        spacing: Space.sm,
                        runSpacing: Space.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _HeroTag(customer.code),
                          if (customer.isVip) _HeroTag(l10n.customerVip),
                          if (head != null)
                            _HeroTag(
                              customer.relation.isEmpty
                                  ? l10n.customerFamilyOf(head!.name)
                                  : '${customer.relation} · ${head!.name}',
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (hasNumber) ...[
              Space.gapMd,
              Text(
                customer.contactNumber,
                textDirection: TextDirection.ltr,
                style: context.text.titleMedium?.copyWith(
                  color: onHero.withValues(alpha: 0.9),
                  letterSpacing: 0.5,
                ),
              ),
            ],
            Space.gapMd,
            Row(
              children: [
                _HeroAction(
                  icon: Icons.call_outlined,
                  label: l10n.actionCall,
                  onTap: hasNumber ? () => _call(context) : null,
                ),
                Space.gapSm,
                _HeroAction(
                  icon: Icons.chat_outlined,
                  label: l10n.actionWhatsApp,
                  onTap: hasNumber ? () => _whatsApp(context) : null,
                ),
                Space.gapSm,
                _HeroAction(
                  icon: Icons.straighten,
                  label: l10n.customerMeasure,
                  onTap: () =>
                      context.push(AppRoutes.measurementNew(customer.id)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroTag extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.16),
      borderRadius: const BorderRadius.all(Radius.circular(Corners.lg)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: 2),
      child: Text(
        text,
        style: context.text.labelMedium?.copyWith(color: Colors.white),
      ),
    ),
  );
}

class _HeroAction extends StatelessWidget {
  const new({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Material(
      color: Colors.white.withValues(alpha: onTap == null ? 0.06 : 0.14),
      borderRadius: Corners.mdBorder,
      child: InkWell(
        borderRadius: Corners.mdBorder,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Space.sm + Space.xxs),
          child: Column(
            children: [
              Icon(
                icon,
                color: Colors.white.withValues(alpha: onTap == null ? 0.4 : 1),
              ),
              const SizedBox(height: Space.xxs),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.labelMedium?.copyWith(
                  color: Colors.white.withValues(
                    alpha: onTap == null ? 0.4 : 1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _MoneyRow extends StatelessWidget {
  const new({required this.state});

  final CustomerDetailState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final palette = context.palette;
    return Row(
      children: [
        Expanded(
          child: KpiTile(
            icon: Icons.receipt_long_outlined,
            label: l10n.customerTotalOrdered,
            value: shop.money(state.totalOrdered),
          ),
        ),
        Space.gapSm,
        Expanded(
          child: KpiTile(
            icon: Icons.check_circle_outline,
            label: l10n.commonPaid,
            value: shop.money(state.totalPaid),
            tone: palette.success,
          ),
        ),
        Space.gapSm,
        Expanded(
          child: KpiTile(
            icon: Icons.account_balance_wallet_outlined,
            label: l10n.commonBalance,
            value: shop.money(state.outstanding),
            tone: state.outstanding > 0 ? palette.warning : palette.success,
          ),
        ),
      ],
    );
  }
}

class _MeasurementsSection extends StatelessWidget {
  const new({required this.state, required this.customer});

  final CustomerDetailState state;
  final Customer customer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final records = state.latestMeasurements;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          l10n.customerMeasurements,
          action: l10n.customerMeasure,
          onAction: () => context.push(AppRoutes.measurementNew(customer.id)),
        ),
        if (records.isEmpty)
          _EmptyCard(
            icon: Icons.straighten,
            message: l10n.customerNoMeasurements,
            action: l10n.customerTakeMeasurements,
            onAction: () => context.push(AppRoutes.measurementNew(customer.id)),
          )
        else
          for (final r in records) ...[
            _MeasurementCard(
              record: r,
              versions: state.measurementCounts[r.garmentKey] ?? 1,
            ),
            Space.gapSm,
          ],
      ],
    );
  }
}

class _MeasurementCard extends StatelessWidget {
  const new({required this.record, required this.versions});

  final MeasurementRecord record;
  final int versions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final catalog = shop.catalog;
    final garment = catalog.garment(record.garmentKey);
    final fields = garment == null
        ? [for (final key in record.values.keys) ?catalog.field(key)]
        : catalog.fieldsOf(garment);
    final preview = [
      for (final f in fields)
        if (record.values[f.key] case final v?)
          (f.name.resolve(shop.language), shop.measure(v)),
    ];
    return Card(
      child: InkWell(
        onTap: () => context.push(
          AppRoutes.measurementHistory(record.customerId, record.garmentKey),
        ),
        child: Padding(
          padding: const EdgeInsets.all(Space.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    garment == null
                        ? Icons.checkroom
                        : TailorIcons.category(garment.category),
                    color: context.colors.primary,
                  ),
                  Space.gapSm,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          garment?.name.resolve(shop.language) ??
                              record.garmentKey,
                          style: context.text.titleMedium,
                        ),
                        Text(
                          '${shop.date(record.takenAt)} · '
                          '${l10n.fit(record.fit)} · '
                          '${l10n.customerVersions(versions)}',
                          style: context.text.bodySmall?.copyWith(
                            color: context.colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: l10n.customerUpdateMeasurements,
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => context.push(
                      AppRoutes.measurementNew(
                        record.customerId,
                        garmentKey: record.garmentKey,
                      ),
                    ),
                  ),
                ],
              ),
              if (preview.isNotEmpty) ...[
                Space.gapSm,
                Wrap(
                  spacing: Space.xs,
                  runSpacing: Space.xs,
                  children: [
                    for (final (name, value) in preview.take(8))
                      _ValueChip(name: name, value: '$value${_suffix(shop)}'),
                    if (preview.length > 8)
                      _ValueChip(name: '+${preview.length - 8}', value: ''),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  String _suffix(ShopView shop) => shop.unit == MeasurementUnit.inch ? '"' : '';
}

class _ValueChip extends StatelessWidget {
  const new({required this.name, required this.value});

  final String name;
  final String value;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.colors.surfaceContainerHighest.withValues(alpha: 0.7),
      borderRadius: Corners.smBorder,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.sm,
        vertical: Space.xs,
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: value.isEmpty ? name : '$name  ',
              style: TextStyle(color: context.colors.onSurfaceVariant),
            ),
            if (value.isNotEmpty)
              TextSpan(
                text: value,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
          ],
        ),
        style: context.text.labelMedium,
      ),
    ),
  );
}

class _OrdersSection extends StatelessWidget {
  const new({required this.state, required this.customer, required this.now});

  final CustomerDetailState state;
  final Customer customer;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    final orders = state.orders;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          l10n.customerOrders,
          action: l10n.customerNewOrder,
          onAction: () =>
              context.push(AppRoutes.orderNew(customerId: customer.id)),
        ),
        if (orders.isEmpty)
          _EmptyCard(
            icon: Icons.receipt_long_outlined,
            message: l10n.customerNoOrders,
          )
        else
          Card(
            child: Column(
              children: [
                for (final (i, o) in orders.indexed) ...[
                  if (i > 0) const Divider(height: 1, indent: Space.md),
                  ListTile(
                    onTap: () => context.push(AppRoutes.order(o.id)),
                    title: Row(
                      children: [
                        Text(o.number, style: context.text.titleSmall),
                        Space.gapSm,
                        StatusPill(o.status),
                      ],
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: Space.xs),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            o.items
                                .map(
                                  (item) => item.quantity > 1
                                      ? '${item.garmentName} ×${item.quantity}'
                                      : item.garmentName,
                                )
                                .join(', '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: Space.xxs),
                          DueLabel(
                            dueAt: o.dueAt,
                            now: now,
                            done: !o.status.isOpen,
                          ),
                        ],
                      ),
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          shop.money(o.totals.total),
                          style: context.text.titleSmall,
                        ),
                        if (o.balance > 0 && o.status != OrderStatus.cancelled)
                          Text(
                            '${l10n.commonBalance} ${shop.money(o.balance)}',
                            style: context.text.labelSmall?.copyWith(
                              color: context.palette.warning,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _FamilySection extends StatelessWidget {
  const new({required this.state, required this.customer});

  final CustomerDetailState state;
  final Customer customer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          l10n.customerFamily,
          action: l10n.customerAddFamily,
          onAction: () => context.push(AppRoutes.familyMemberNew(customer.id)),
        ),
        if (state.family.isEmpty)
          _EmptyCard(
            icon: Icons.family_restroom,
            message: l10n.customerNoFamily,
          )
        else
          Card(
            child: Column(
              children: [
                for (final (i, m) in state.family.indexed) ...[
                  if (i > 0) const Divider(height: 1, indent: Space.md),
                  ListTile(
                    leading: CustomerAvatar(name: m.name, radius: 18),
                    title: Text(m.name),
                    subtitle: Text(
                      [
                        m.relation,
                        m.code,
                      ].where((s) => s.isNotEmpty).join(' · '),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push(AppRoutes.customer(m.id)),
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _AboutSection extends StatelessWidget {
  const new({required this.customer});

  final Customer customer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final shop = context.shop;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(l10n.customerAbout),
        Card(
          child: Column(
            children: [
              if (customer.address.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: Text(customer.address),
                ),
              if (customer.email.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.alternate_email),
                  title: Text(customer.email),
                ),
              if (customer.birthday case final birthday?)
                ListTile(
                  leading: const Icon(Icons.cake_outlined),
                  title: Text(shop.date(birthday)),
                ),
              if (customer.notes.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.sticky_note_2_outlined),
                  title: Text(customer.notes),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EmptyCard extends StatelessWidget {
  const new({
    required this.icon,
    required this.message,
    this.action,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(Space.md),
      child: Row(
        children: [
          Icon(icon, color: context.colors.outline),
          Space.gapMd,
          Expanded(
            child: Text(
              message,
              style: context.text.bodyMedium?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
          if (action != null && onAction != null)
            FilledButton.tonal(onPressed: onAction, child: Text(action!)),
        ],
      ),
    ),
  );
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_app/kit_app.dart';
import 'package:kit_core/kit_core.dart';
import 'package:kit_sync/kit_sync.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/presentation/labels.dart';
import '../../../core/presentation/routes.dart';
import '../../../core/presentation/shop/shop_context.dart';
import '../../../core/presentation/theme/tailor_theme.dart';
import '../../../core/presentation/widgets/tab_header.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/presentation/failure_message.dart';
import 'appearance_cubit.dart';
import 'sync_status_cubit.dart';

/// The "More" tab: the shop card, business tools contributed by other
/// modules, appearance, and app sections (backup, lock, about…).
class SettingsPage extends StatelessWidget {
  const new({required this.dataMode, this.sections = const [], super.key});

  final DataMode dataMode;

  /// Blocks contributed by other modules (business, backup…). Settings shows
  /// them without knowing what they are. Sections ordered below
  /// [_earlyOrder] appear above Appearance.
  final List<SettingsSection> sections;

  static const _earlyOrder = 10;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final appearance = context.watch<AppearanceCubit>();
    final early = sections.where((s) => s.order < _earlyOrder);
    final late = sections.where((s) => s.order >= _earlyOrder);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxContentWidth),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                Space.md,
                0,
                Space.md,
                Space.xxl,
              ),
              children: [
                TabHeader(
                  title: l10n.navMore,
                  padding: const EdgeInsetsDirectional.only(
                    top: Space.md,
                    bottom: Space.md,
                  ),
                ),
                const _ShopCard(),
                for (final section in early) ...[
                  Space.gapLg,
                  _SectionTitle(section.title(context)),
                  section.builder(context),
                ],
                Space.gapLg,
                _SectionTitle(l10n.settingsAppearance),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(Space.md),
                    child: Column(
                      children: [
                        _Labelled(
                          icon: Icons.contrast,
                          label: l10n.settingsTheme,
                          child: SegmentedButton<ThemeMode>(
                            showSelectedIcon: false,
                            segments: [
                              ButtonSegment(
                                value: ThemeMode.system,
                                label: Text(l10n.themeSystem),
                              ),
                              ButtonSegment(
                                value: ThemeMode.light,
                                icon: const Icon(Icons.light_mode_outlined),
                                label: Text(l10n.themeLight),
                              ),
                              ButtonSegment(
                                value: ThemeMode.dark,
                                icon: const Icon(Icons.dark_mode_outlined),
                                label: Text(l10n.themeDark),
                              ),
                            ],
                            selected: {appearance.state.themeMode},
                            onSelectionChanged: (modes) =>
                                appearance.setThemeMode(modes.single),
                          ),
                        ),
                        Space.gapMd,
                        _Labelled(
                          icon: Icons.translate,
                          label: l10n.settingsLanguage,
                          child: SegmentedButton<String>(
                            showSelectedIcon: false,
                            segments: [
                              ButtonSegment(
                                value: '',
                                label: Text(l10n.languageSystem),
                              ),
                              const ButtonSegment(
                                value: 'en',
                                label: Text('English'),
                              ),
                              const ButtonSegment(
                                value: 'ur',
                                label: Text('اردو'),
                              ),
                            ],
                            selected: {
                              appearance.state.locale?.languageCode ?? '',
                            },
                            onSelectionChanged: (codes) => appearance.setLocale(
                              codes.single.isEmpty
                                  ? null
                                  : Locale(codes.single),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Space.gapLg,
                _SectionTitle(l10n.settingsData),
                Card(
                  child: ListTile(
                    leading: Icon(switch (dataMode) {
                      DataMode.offline => Icons.phone_android,
                      DataMode.online => Icons.cloud_outlined,
                      DataMode.hybrid => Icons.cloud_sync_outlined,
                    }, color: context.palette.success),
                    title: Text(switch (dataMode) {
                      DataMode.offline => l10n.dataModeOffline,
                      DataMode.online => l10n.dataModeOnline,
                      DataMode.hybrid => l10n.dataModeHybrid,
                    }),
                  ),
                ),
                if (dataMode.usesOutbox) ...[Space.gapSm, const _SyncCard()],
                for (final section in late) ...[
                  Space.gapLg,
                  _SectionTitle(section.title(context)),
                  section.builder(context),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The shop's name and contact on a branded card; tap to edit the profile.
class _ShopCard extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final profile = context.shop.profile;
    final palette = context.palette;
    const onHero = Colors.white;
    final subtitle = [
      profile.ownerName,
      profile.phone,
      '${profile.currencyCode} · ${l10n.unit(profile.unit)}',
    ].where((s) => s.trim().isNotEmpty).join('  ·  ');

    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: Corners.lgBorder,
        onTap: () => context.push(AppRoutes.businessProfile),
        child: Ink(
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
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: onHero.withValues(alpha: 0.16),
                  child: const Icon(Icons.storefront, color: onHero),
                ),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.name.isEmpty ? l10n.appTitle : profile.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.titleLarge?.copyWith(color: onHero),
                      ),
                      if (subtitle.isNotEmpty)
                        Text(
                          subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: context.text.bodySmall?.copyWith(
                            color: onHero.withValues(alpha: 0.8),
                          ),
                        ),
                    ],
                  ),
                ),
                Icon(
                  Icons.edit_outlined,
                  color: onHero.withValues(alpha: 0.9),
                  semanticLabel: l10n.actionEdit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SyncCard extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = context.watch<SyncStatusCubit>().state;

    final subtitle = [
      if (status.isSyncing)
        l10n.syncInProgress
      else if (status.lastSyncedAt case final at?)
        l10n.syncLastAt(at.toLocal())
      else
        l10n.syncNever,
      l10n.syncPending(status.pendingCount),
      if (status.phase == SyncPhase.failed && status.lastFailure != null)
        status.lastFailure!.localized(l10n),
    ].join('\n');

    return Card(
      child: ListTile(
        isThreeLine: true,
        leading: Icon(
          status.phase == SyncPhase.failed ? Icons.sync_problem : Icons.sync,
          color: status.phase == SyncPhase.failed ? context.colors.error : null,
        ),
        title: Text(l10n.syncNow),
        subtitle: Text(subtitle),
        trailing: status.isSyncing
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.chevron_right),
        onTap: status.isSyncing
            ? null
            : context.read<SyncStatusCubit>().syncNow,
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(
      start: Space.xs,
      bottom: Space.sm,
    ),
    child: Text(
      text,
      style: context.text.titleSmall?.copyWith(
        color: context.colors.primary,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

class _Labelled extends StatelessWidget {
  const new({required this.icon, required this.label, required this.child});

  final IconData icon;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Icon(icon, size: 18, color: context.colors.onSurfaceVariant),
          const SizedBox(width: Space.sm),
          Text(label, style: context.text.bodyMedium),
        ],
      ),
      Space.gapSm,
      SizedBox(width: double.infinity, child: child),
    ],
  );
}

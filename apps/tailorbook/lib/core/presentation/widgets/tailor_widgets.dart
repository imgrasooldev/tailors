import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../domain/entities/order.dart';
import '../labels.dart';
import '../theme/tailor_theme.dart';

/// Round initials avatar with a stable colour per name.
class CustomerAvatar extends StatelessWidget {
  const new({
    required this.name,
    this.radius = 22,
    this.isVip = false,
    super.key,
  });

  final String name;
  final double radius;
  final bool isVip;

  String get _initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final letters = parts
        .take(2)
        .map((p) => String.fromCharCode(p.runes.first))
        .join();
    return letters.isEmpty ? '?' : letters.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tones = [
      (colors.primaryContainer, colors.onPrimaryContainer),
      (colors.secondaryContainer, colors.onSecondaryContainer),
      (colors.tertiaryContainer, colors.onTertiaryContainer),
    ];
    final tone = tones[name.hashCode.abs() % tones.length];
    final avatar = CircleAvatar(
      radius: radius,
      backgroundColor: tone.$1,
      foregroundColor: tone.$2,
      child: Text(
        _initials,
        style: TextStyle(fontWeight: FontWeight.w700, fontSize: radius * 0.72),
      ),
    );
    if (!isVip) return avatar;
    return Badge(
      backgroundColor: colors.tertiary,
      label: Icon(Icons.star, size: radius * 0.45, color: colors.onTertiary),
      offset: Offset(radius * 0.1, -radius * 0.1),
      child: avatar,
    );
  }
}

/// Coloured pill with a label, e.g. order status.
class Pill extends StatelessWidget {
  const new({
    required this.label,
    required this.background,
    required this.foreground,
    this.icon,
    super.key,
  });

  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: background,
      borderRadius: const BorderRadius.all(Radius.circular(Corners.lg)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.sm + Space.xxs,
        vertical: Space.xxs + 1,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: Space.xs),
          ],
          Text(
            label,
            style: context.text.labelMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ),
  );
}

/// (background, foreground) for each order status.
(Color, Color) statusColors(BuildContext context, OrderStatus status) {
  final c = context.colors;
  final p = context.palette;
  return switch (status) {
    OrderStatus.booked => (c.secondaryContainer, c.onSecondaryContainer),
    OrderStatus.inProgress => (p.infoContainer, p.info),
    OrderStatus.trial => (c.tertiaryContainer, c.onTertiaryContainer),
    OrderStatus.ready => (p.successContainer, p.success),
    OrderStatus.delivered => (c.surfaceContainerHighest, c.onSurfaceVariant),
    OrderStatus.cancelled => (c.errorContainer, c.onErrorContainer),
  };
}

/// Accent colour for each workshop stage (board column headers, dots).
Color stageColor(BuildContext context, ProductionStage stage) {
  final c = context.colors;
  final p = context.palette;
  return switch (stage) {
    ProductionStage.received => c.secondary,
    ProductionStage.cutting => p.warning,
    ProductionStage.stitching => p.info,
    ProductionStage.finishing => c.primary,
    ProductionStage.trial => c.tertiary,
    ProductionStage.ready => p.success,
    ProductionStage.delivered => c.outline,
  };
}

class StatusPill extends StatelessWidget {
  const new(this.status, {super.key});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = statusColors(context, status);
    return Pill(
      label: context.l10n.status(status),
      background: bg,
      foreground: fg,
    );
  }
}

/// Title above a block of content, with an optional action on the end.
class SectionHeader extends StatelessWidget {
  const new(this.title, {this.action, this.onAction, super.key});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Space.xs, Space.md, 0, Space.sm),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: context.text.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (action != null && onAction != null)
          TextButton(onPressed: onAction, child: Text(action!)),
      ],
    ),
  );
}

/// A number with a label and icon — dashboard and report tiles.
class KpiTile extends StatelessWidget {
  const new({
    required this.icon,
    required this.label,
    required this.value,
    this.tone,
    this.onTap,
    super.key,
  });

  final IconData icon;
  final String label;
  final String value;

  /// Accent colour; defaults to primary.
  final Color? tone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final accent = tone ?? context.colors.primary;
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(Space.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: Corners.mdBorder,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(Space.sm),
                  child: Icon(icon, size: 20, color: accent),
                ),
              ),
              Space.gapMd,
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  value,
                  style: context.text.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Space.gapXs,
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Days until [dueUtc] from [nowUtc], by local calendar day (negative = late).
int daysUntil(DateTime dueUtc, DateTime nowUtc) {
  final due = dueUtc.toLocal();
  final now = nowUtc.toLocal();
  return DateTime(
    due.year,
    due.month,
    due.day,
  ).difference(DateTime(now.year, now.month, now.day)).inDays;
}

/// "Today", "Tomorrow", "In 5 days" or "3 days late", coloured by urgency.
class DueLabel extends StatelessWidget {
  const new({
    required this.dueAt,
    required this.now,
    this.done = false,
    super.key,
  });

  final DateTime dueAt;
  final DateTime now;

  /// Delivered or cancelled: shown plain.
  final bool done;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final days = daysUntil(dueAt, now);
    final late = days < 0 && !done;
    final color = done
        ? context.colors.onSurfaceVariant
        : late
        ? context.colors.error
        : days <= 1
        ? context.palette.warning
        : context.colors.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          late ? Icons.warning_amber_rounded : Icons.event_outlined,
          size: 14,
          color: color,
        ),
        const SizedBox(width: Space.xs),
        Text(
          late ? l10n.commonDaysLate(-days) : l10n.commonInDays(days),
          style: context.text.labelMedium?.copyWith(
            color: color,
            fontWeight: late || days <= 1 ? FontWeight.w700 : null,
          ),
        ),
      ],
    );
  }
}

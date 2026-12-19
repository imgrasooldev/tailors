import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Building blocks for every editor in the app, so all forms share one calm,
/// premium look:
///
/// * [FormSection] — a card with a tinted icon badge, a title and an optional
///   hint, holding the fields of one topic (Contact, Rates, Payment…).
/// * [FormSwitchRow] / [FormPickerRow] — a switch or a "tap to choose" value
///   drawn as a field, so they line up with the text fields around them.
///
/// Text fields themselves get their look from the theme (see `FieldBorder`).
class FormSection extends StatelessWidget {
  const new({
    required this.title,
    required this.children,
    this.icon,
    this.subtitle,
    this.trailing,
    this.gap = Space.md,
    super.key,
  });

  final String title;
  final IconData? icon;
  final String? subtitle;
  final Widget? trailing;
  final List<Widget> children;

  /// Space between children.
  final double gap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surfaceContainerLow,
        borderRadius: Corners.lgBorder,
        border: Border.all(color: c.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Space.md,
          Space.md,
          Space.md,
          Space.md + Space.xxs,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  FormIconBadge(icon!),
                  const SizedBox(width: Space.sm + Space.xxs),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: context.text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (subtitle != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            subtitle!,
                            style: context.text.bodySmall?.copyWith(
                              color: c.onSurfaceVariant,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
            for (final child in children) ...[SizedBox(height: gap), child],
          ],
        ),
      ),
    );
  }
}

/// A small rounded square with a tinted icon, used in section headers.
class FormIconBadge extends StatelessWidget {
  const new(this.icon, {this.size = 36, this.color, super.key});

  final IconData icon;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tone = color ?? context.colors.primary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(icon, size: size * 0.55, color: tone),
    );
  }
}

/// The box every non-text "field" sits in: same fill, ring and radius as a
/// themed text field.
class FieldShell extends StatelessWidget {
  const new({
    required this.child,
    this.onTap,
    this.selected = false,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;

  /// Draws the focus ring (e.g. a switch that is on).
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final light = Theme.of(context).brightness == Brightness.light;
    return Material(
      color: light ? c.surfaceContainerLowest : c.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: selected
              ? c.primary.withValues(alpha: 0.6)
              : c.outlineVariant.withValues(alpha: light ? 0.9 : 0.6),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: child),
    );
  }
}

/// A switch drawn as a field: icon, title, optional hint, switch.
class FormSwitchRow extends StatelessWidget {
  const new({
    required this.title,
    required this.value,
    required this.onChanged,
    this.icon,
    this.subtitle,
    super.key,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return FieldShell(
      selected: value,
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: value ? c.primary : c.onSurfaceVariant),
              const SizedBox(width: Space.md),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.text.bodyLarge),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: context.text.bodySmall?.copyWith(
                        color: c.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: Space.sm),
            Switch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}

/// A tap-to-choose value drawn as a field: small label over the value, with a
/// trailing chevron (dates, country, garment, time…).
class FormPickerRow extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    required this.onTap,
    this.icon,
    this.placeholder = false,
    this.trailing,
    super.key,
  });

  final String label;
  final String value;
  final IconData? icon;
  final VoidCallback? onTap;

  /// Shows [value] dimmed, as a hint ("Not set").
  final bool placeholder;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return FieldShell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: c.onSurfaceVariant),
              const SizedBox(width: Space.md),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: context.text.bodyMedium?.copyWith(
                      color: c.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: context.text.bodyLarge?.copyWith(
                      color: placeholder
                          ? c.onSurfaceVariant.withValues(alpha: 0.7)
                          : c.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            trailing ?? Icon(Icons.expand_more, color: c.onSurfaceVariant),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/services.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/catalog/measurement_fields.dart';
import '../../../../core/presentation/format/measure_format.dart';
import '../../../../core/presentation/theme/tailor_theme.dart';
import '../../../../l10n/l10n.dart';

/// One measurement: name, number input with the unit, and the previous
/// value underneath (highlighted when the new value differs).
class MeasurementFieldTile extends StatelessWidget {
  const new({
    required this.field,
    required this.label,
    required this.controller,
    required this.focusNode,
    required this.format,
    required this.onChanged,
    required this.onSubmitted,
    this.hint,
    this.previous,
    this.current,
    this.isLast = false,
    this.error,
    super.key,
  });

  final MeasurementField field;
  final String label;
  final String? hint;
  final TextEditingController controller;
  final FocusNode focusNode;
  final MeasureFormat format;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;

  /// Previous version's value (inches), if any.
  final double? previous;

  /// Current value (inches), if filled.
  final double? current;
  final bool isLast;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final prev = previous;
    final now = current;
    final delta = prev != null && now != null ? now - prev : null;
    final changed = delta != null && delta.abs() >= 0.01;

    final light = Theme.of(context).brightness == Brightness.light;
    return Semantics(
      label: label,
      child: ListenableBuilder(
        listenable: focusNode,
        builder: (context, child) {
          final focused = focusNode.hasFocus;
          final ring = error != null
              ? colors.error
              : focused
              ? colors.primary
              : changed
              ? context.palette.warning
              : colors.outlineVariant.withValues(alpha: light ? 0.9 : 0.6);
          return AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            decoration: BoxDecoration(
              color: light
                  ? colors.surfaceContainerLowest
                  : colors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: ring,
                width: focused || changed || error != null ? 2 : 1,
              ),
              boxShadow: focused
                  ? [
                      BoxShadow(
                        color: colors.primary.withValues(alpha: 0.12),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            padding: const EdgeInsetsDirectional.fromSTEB(
              Space.sm + Space.xs,
              Space.sm,
              Space.sm,
              Space.xs + Space.xxs,
            ),
            child: child,
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: ListenableBuilder(
                    listenable: focusNode,
                    builder: (context, _) => Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.labelLarge?.copyWith(
                        color: focusNode.hasFocus
                            ? colors.primary
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                if (now != null && error == null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: Space.xxs),
                    child: Icon(
                      Icons.check_circle,
                      size: 16,
                      color: context.palette.success,
                    ),
                  ),
                if (hint != null)
                  Tooltip(
                    message: hint,
                    triggerMode: TooltipTriggerMode.tap,
                    child: Icon(
                      Icons.info_outline,
                      size: 16,
                      color: colors.outline,
                    ),
                  ),
              ],
            ),
            TextField(
              controller: controller,
              focusNode: focusNode,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              textInputAction: isLast
                  ? TextInputAction.done
                  : TextInputAction.next,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp('[0-9.,/ ]')),
              ],
              onChanged: onChanged,
              onSubmitted: (_) => onSubmitted(),
              style: context.text.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: colors.onSurface,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: Space.xs),
                hintText: '—',
                hintStyle: context.text.headlineSmall?.copyWith(
                  color: colors.outlineVariant,
                ),
                suffixText: format.suffix.trim(),
                suffixStyle: context.text.labelLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
            SizedBox(
              height: 16,
              child: error != null
                  ? Text(
                      error!,
                      style: context.text.labelSmall?.copyWith(
                        color: colors.error,
                      ),
                    )
                  : prev == null
                  ? null
                  : Row(
                      children: [
                        Icon(Icons.history, size: 12, color: colors.outline),
                        const SizedBox(width: Space.xxs),
                        Flexible(
                          child: Text(
                            l10n.measureLast(format.format(prev)),
                            overflow: TextOverflow.ellipsis,
                            style: context.text.labelSmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        if (changed) ...[
                          const SizedBox(width: Space.xs),
                          Text(
                            format.formatDelta(delta),
                            style: context.text.labelSmall?.copyWith(
                              color: context.palette.warning,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Quick buttons above the keyboard: set the fraction of the focused value
/// (inches: ⅛ ¼ ½ ¾, centimetres: .5), or step it by one.
class FractionBar extends StatelessWidget {
  const new({
    required this.isInches,
    required this.onFraction,
    required this.onStep,
    required this.onDone,
    super.key,
  });

  final bool isInches;

  /// Replace the fractional part with this value (0–1).
  final ValueChanged<double> onFraction;

  /// Add this many whole units (±1).
  final ValueChanged<int> onStep;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fractions = isInches
        ? const [(0.0, '0'), (0.125, '⅛'), (0.25, '¼'), (0.5, '½'), (0.75, '¾')]
        : const [(0.0, '.0'), (0.5, '.5')];
    return Material(
      color: context.colors.surfaceContainerHigh,
      child: SizedBox(
        height: 52,
        child: Row(
          children: [
            Expanded(
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: Space.sm,
                  vertical: Space.sm - Space.xxs,
                ),
                children: [
                  _Key(
                    label: '−1',
                    tooltip: l10n.measureStepDown,
                    onTap: () => onStep(-1),
                  ),
                  for (final (value, label) in fractions)
                    _Key(
                      label: label,
                      tooltip: l10n.measureSetFraction(label),
                      onTap: () => onFraction(value),
                      emphasized: true,
                    ),
                  _Key(
                    label: '+1',
                    tooltip: l10n.measureStepUp,
                    onTap: () => onStep(1),
                  ),
                ],
              ),
            ),
            TextButton(onPressed: onDone, child: Text(l10n.actionDone)),
          ],
        ),
      ),
    );
  }
}

class _Key extends StatelessWidget {
  const new({
    required this.label,
    required this.tooltip,
    required this.onTap,
    this.emphasized = false,
  });

  final String label;
  final String tooltip;
  final VoidCallback onTap;
  final bool emphasized;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(end: Space.xs + Space.xxs),
    child: Tooltip(
      message: tooltip,
      child: Material(
        color: emphasized
            ? context.colors.primaryContainer
            : context.colors.surfaceContainerHighest,
        borderRadius: Corners.smBorder,
        child: InkWell(
          borderRadius: Corners.smBorder,
          onTap: onTap,
          child: SizedBox(
            width: 48,
            child: Center(
              child: Text(
                label,
                style: context.text.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: emphasized ? context.colors.onPrimaryContainer : null,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

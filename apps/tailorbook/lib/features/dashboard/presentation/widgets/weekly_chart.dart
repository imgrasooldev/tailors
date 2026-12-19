import 'dart:math' as math;

import 'package:intl/intl.dart' show DateFormat;
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Seven rounded bars, today highlighted, value on top of each bar.
/// Painted directly: no chart package, nothing to download.
class WeeklyChart extends StatelessWidget {
  const new({
    required this.values,
    required this.start,
    required this.semanticLabel,
    super.key,
  });

  /// Oldest first; the last value is today.
  final List<int> values;
  final DateTime start;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final labels = [
      for (var i = 0; i < values.length; i++)
        DateFormat.E(locale).format(start.add(Duration(days: i))),
    ];
    return Semantics(
      label: semanticLabel,
      child: SizedBox(
        height: 160,
        child: CustomPaint(
          size: Size.infinite,
          painter: _BarsPainter(
            values: values,
            labels: labels,
            bar: context.colors.primary.withValues(alpha: 0.35),
            today: context.colors.primary,
            track: context.colors.surfaceContainerHighest,
            text: context.text.labelSmall!.copyWith(
              color: context.colors.onSurfaceVariant,
            ),
            valueText: context.text.labelMedium!.copyWith(
              color: context.colors.onSurface,
              fontWeight: FontWeight.w700,
            ),
            textDirection: Directionality.of(context),
          ),
        ),
      ),
    );
  }
}

class _BarsPainter extends CustomPainter {
  const new({
    required this.values,
    required this.labels,
    required this.bar,
    required this.today,
    required this.track,
    required this.text,
    required this.valueText,
    required this.textDirection,
  });

  final List<int> values;
  final List<String> labels;
  final Color bar;
  final Color today;
  final Color track;
  final TextStyle text;
  final TextStyle valueText;
  final TextDirection textDirection;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;
    const labelHeight = 20.0;
    const valueHeight = 18.0;
    final chartHeight = size.height - labelHeight - valueHeight;
    final slot = size.width / values.length;
    final barWidth = math.min(28, slot * 0.56).toDouble();
    final maxValue = math.max(1, values.reduce(math.max));
    final rtl = textDirection == TextDirection.rtl;

    for (var i = 0; i < values.length; i++) {
      final position = rtl ? values.length - 1 - i : i;
      final centerX = slot * position + slot / 2;
      final left = centerX - barWidth / 2;
      final trackRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, valueHeight, barWidth, chartHeight),
        const Radius.circular(Corners.sm),
      );
      canvas.drawRRect(trackRect, Paint()..color = track);

      final h = values[i] == 0
          ? 0.0
          : math.max(6, chartHeight * values[i] / maxValue).toDouble();
      if (h > 0) {
        final barRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(left, valueHeight + chartHeight - h, barWidth, h),
          const Radius.circular(Corners.sm),
        );
        canvas.drawRRect(
          barRect,
          Paint()..color = i == values.length - 1 ? today : bar,
        );
      }

      _text(
        canvas,
        '${values[i]}',
        valueText,
        Offset(centerX, valueHeight + chartHeight - h - valueHeight + 2),
      );
      _text(
        canvas,
        labels[i],
        i == values.length - 1
            ? text.copyWith(color: today, fontWeight: FontWeight.w700)
            : text,
        Offset(centerX, size.height - labelHeight + 4),
      );
    }
  }

  void _text(Canvas canvas, String value, TextStyle style, Offset topCenter) {
    final painter = TextPainter(
      text: TextSpan(text: value, style: style),
      textDirection: textDirection,
    )..layout();
    painter.paint(
      canvas,
      Offset(topCenter.dx - painter.width / 2, topCenter.dy),
    );
  }

  @override
  bool shouldRepaint(_BarsPainter old) =>
      old.values != values ||
      old.labels != labels ||
      old.bar != bar ||
      old.today != today ||
      old.textDirection != textDirection;
}

import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

/// A rounded, fully stroked text-field border that keeps the floating label
/// *inside* the box (like a filled field) instead of cutting a notch into the
/// outline. Calm at rest, a clear coloured ring when focused or in error.
@immutable
class FieldBorder extends InputBorder {
  const new({super.borderSide = const BorderSide(), this.radius = 14});

  final double radius;

  // `false` tells InputDecorator to lay the label out inside the field.
  @override
  bool get isOutline => false;

  @override
  FieldBorder copyWith({BorderSide? borderSide, double? radius}) => FieldBorder(
    borderSide: borderSide ?? this.borderSide,
    radius: radius ?? this.radius,
  );

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(borderSide.width);

  @override
  FieldBorder scale(double t) =>
      FieldBorder(borderSide: borderSide.scale(t), radius: radius * t);

  RRect _rrect(Rect rect) =>
      RRect.fromRectAndRadius(rect, Radius.circular(radius));

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(_rrect(rect).deflate(borderSide.width));

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      Path()..addRRect(_rrect(rect));

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is FieldBorder
      ? FieldBorder(
          borderSide: BorderSide.lerp(a.borderSide, borderSide, t),
          radius: lerpDouble(a.radius, radius, t)!,
        )
      : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) => b is FieldBorder
      ? FieldBorder(
          borderSide: BorderSide.lerp(borderSide, b.borderSide, t),
          radius: lerpDouble(radius, b.radius, t)!,
        )
      : super.lerpTo(b, t);

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0,
    double gapPercentage = 0,
    TextDirection? textDirection,
  }) {
    if (borderSide.style == BorderStyle.none || borderSide.width == 0) return;
    canvas.drawRRect(
      _rrect(rect).deflate(borderSide.width / 2),
      borderSide.toPaint(),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is FieldBorder &&
      other.borderSide == borderSide &&
      other.radius == radius;

  @override
  int get hashCode => Object.hash(borderSide, radius);
}

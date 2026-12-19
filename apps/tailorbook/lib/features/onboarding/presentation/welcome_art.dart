import 'dart:math' as math;

import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Illustration built from shapes and icons only (no image files): a
/// glowing disc with the main icon and smaller icons orbiting it.
class WelcomeArt extends StatelessWidget {
  const new({
    required this.icon,
    required this.orbit,
    required this.start,
    required this.end,
    super.key,
  });

  final IconData icon;
  final List<IconData> orbit;
  final Color start;
  final Color end;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = math
            .min(280, math.min(constraints.maxWidth, constraints.maxHeight))
            .toDouble();
        final disc = size * 0.62;
        final radius = size * 0.43;
        return ExcludeSemantics(
          child: SizedBox.square(
            dimension: size,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Soft halo rings.
                for (final scale in [1.0, 0.82])
                  Container(
                    width: size * scale,
                    height: size * scale,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: start.withValues(alpha: 0.12),
                        width: 1.5,
                      ),
                    ),
                  ),
                Container(
                  width: disc,
                  height: disc,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [start, end],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: start.withValues(alpha: 0.35),
                        blurRadius: 36,
                        offset: const Offset(0, 16),
                      ),
                    ],
                  ),
                  child: Icon(icon, size: disc * 0.46, color: Colors.white),
                ),
                for (final (i, small) in orbit.indexed)
                  Transform.translate(
                    offset: Offset.fromDirection(
                      -math.pi / 2 + i * 2 * math.pi / orbit.length + 0.5,
                      radius,
                    ),
                    child: Container(
                      padding: const EdgeInsets.all(Space.sm + Space.xxs),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerLowest,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: colors.shadow.withValues(alpha: 0.12),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(small, size: 22, color: start),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

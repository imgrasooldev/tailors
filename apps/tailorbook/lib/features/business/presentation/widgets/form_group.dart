import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

/// A titled card of form fields, for long settings forms.
class FormGroup extends StatelessWidget {
  const new({
    required this.title,
    required this.children,
    this.icon,
    super.key,
  });

  final String title;
  final IconData? icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Space.md),
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(Space.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20, color: context.colors.primary),
                  const SizedBox(width: Space.sm),
                ],
                Expanded(
                  child: Text(
                    title,
                    style: context.text.titleSmall?.copyWith(
                      color: context.colors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            Space.gapMd,
            for (final (i, child) in children.indexed) ...[
              if (i > 0) Space.gapMd,
              child,
            ],
          ],
        ),
      ),
    ),
  );
}

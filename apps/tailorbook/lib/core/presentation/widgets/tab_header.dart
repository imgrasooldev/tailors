import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

/// Big title for a top-level tab (Customers, Orders, Workshop, More), with an
/// optional one-line subtitle and trailing actions. Every tab uses it so the
/// app reads as one product.
class TabHeader extends StatelessWidget {
  const new({
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.padding = const EdgeInsetsDirectional.fromSTEB(
      Space.md,
      Space.md,
      Space.sm,
      Space.sm,
    ),
    super.key,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.text.headlineMedium,
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.text.bodyMedium?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ),
        ...actions,
      ],
    ),
  );
}

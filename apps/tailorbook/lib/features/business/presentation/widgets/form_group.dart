import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/widgets/form_widgets.dart';

/// A titled [FormSection] with space below it, for long settings forms.
class FormGroup extends StatelessWidget {
  const new({
    required this.title,
    required this.children,
    this.icon,
    this.subtitle,
    this.trailing,
    super.key,
  });

  final String title;
  final IconData? icon;
  final String? subtitle;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Space.md),
    child: FormSection(
      title: title,
      icon: icon,
      subtitle: subtitle,
      trailing: trailing,
      children: children,
    ),
  );
}

/// A − value + stepper drawn as a field.
class FormStepperRow extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    required this.onMinus,
    required this.onPlus,
    this.icon,
    super.key,
  });

  final String label;
  final String value;
  final IconData? icon;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return FieldShell(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: c.onSurfaceVariant),
              const SizedBox(width: Space.md),
            ],
            Expanded(child: Text(label, style: context.text.bodyLarge)),
            IconButton.filledTonal(
              tooltip: '−',
              onPressed: onMinus,
              icon: const Icon(Icons.remove),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 64),
              child: Text(
                value,
                textAlign: TextAlign.center,
                style: context.text.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton.filledTonal(
              tooltip: '+',
              onPressed: onPlus,
              icon: const Icon(Icons.add),
            ),
          ],
        ),
      ),
    );
  }
}

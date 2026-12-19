import 'package:go_router/go_router.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/routes.dart';
import '../../../../l10n/l10n.dart';

/// The "Learn" block on the More tab.
class GuideSection extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: context.colors.primaryContainer,
          foregroundColor: context.colors.onPrimaryContainer,
          child: const Icon(Icons.school_outlined, size: 20),
        ),
        title: Text(l10n.guideMoreTitle),
        subtitle: Text(l10n.guideMoreHint),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(AppRoutes.guide),
      ),
    );
  }
}

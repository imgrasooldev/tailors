import 'package:go_router/go_router.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/routes.dart';
import '../../../../l10n/l10n.dart';

/// The "Team" block on the More tab.
class WorkersSection extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: context.colors.primaryContainer,
          foregroundColor: context.colors.onPrimaryContainer,
          child: const Icon(Icons.engineering_outlined, size: 20),
        ),
        title: Text(l10n.workersMoreTitle),
        subtitle: Text(l10n.workersMoreHint),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(AppRoutes.workers),
      ),
    );
  }
}

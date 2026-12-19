import 'package:go_router/go_router.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/routes.dart';
import '../../../../l10n/l10n.dart';

/// The "Business" block on the More tab.
class BusinessSection extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final entries = [
      (
        Icons.storefront_outlined,
        l10n.businessProfileTitle,
        l10n.businessProfileHint,
        AppRoutes.businessProfile,
      ),
      (
        Icons.checkroom_outlined,
        l10n.garmentLibraryTitle,
        l10n.garmentLibraryHint,
        AppRoutes.garmentLibrary,
      ),
      (
        Icons.insights_outlined,
        l10n.reportsTitle,
        l10n.reportsHint,
        AppRoutes.reports,
      ),
      (
        Icons.payments_outlined,
        l10n.expensesTitle,
        l10n.expensesHint,
        AppRoutes.expenses,
      ),
      (
        Icons.upload_file_outlined,
        l10n.importTitle,
        l10n.importHint,
        AppRoutes.importRegister,
      ),
    ];
    return Card(
      child: Column(
        children: [
          for (final (i, (icon, title, subtitle, route))
              in entries.indexed) ...[
            if (i > 0) const Divider(height: 1, indent: Space.xxl + Space.md),
            ListTile(
              leading: CircleAvatar(
                backgroundColor: context.colors.primaryContainer,
                foregroundColor: context.colors.onPrimaryContainer,
                child: Icon(icon, size: 20),
              ),
              title: Text(title),
              subtitle: Text(subtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(route),
            ),
          ],
        ],
      ),
    );
  }
}

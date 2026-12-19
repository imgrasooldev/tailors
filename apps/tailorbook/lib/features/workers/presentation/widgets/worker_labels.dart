import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/domain/entities/worker.dart';
import '../../../../core/presentation/theme/tailor_theme.dart';
import '../../../../l10n/l10n.dart';
import '../detail/worker_period.dart';

extension WorkerLabelsX on AppLocalizations {
  String entryKind(WorkerEntryKind kind) => switch (kind) {
    WorkerEntryKind.advance => workerEntryAdvance,
    WorkerEntryKind.payout => workerEntryPayout,
    WorkerEntryKind.bonus => workerEntryBonus,
    WorkerEntryKind.deduction => workerEntryDeduction,
  };

  String period(WorkerPeriod period) => switch (period) {
    WorkerPeriod.thisWeek => workerPeriodThisWeek,
    WorkerPeriod.lastWeek => workerPeriodLastWeek,
    WorkerPeriod.thisMonth => workerPeriodThisMonth,
    WorkerPeriod.all => workerPeriodAll,
  };
}

IconData entryIcon(WorkerEntryKind kind) => switch (kind) {
  WorkerEntryKind.advance => Icons.north_east_rounded,
  WorkerEntryKind.payout => Icons.payments_outlined,
  WorkerEntryKind.bonus => Icons.card_giftcard_outlined,
  WorkerEntryKind.deduction => Icons.remove_circle_outline,
};

/// Bonus is money in the karigar's favour; everything else is money out.
Color entryColor(BuildContext context, WorkerEntryKind kind) => switch (kind) {
  WorkerEntryKind.bonus => context.palette.success,
  WorkerEntryKind.deduction => context.colors.error,
  WorkerEntryKind.advance => context.palette.warning,
  WorkerEntryKind.payout => context.palette.info,
};

/// Colour for a balance: owed (warning), advance (info), settled (success).
Color balanceColor(BuildContext context, int balance) => balance > 0
    ? context.palette.warning
    : balance < 0
    ? context.palette.info
    : context.palette.success;

import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';
import 'package:rxdart/rxdart.dart';

import '../../../../core/domain/repositories/backup_history.dart';
import '../../../../core/domain/repositories/customer_repository.dart';
import '../../../../core/domain/repositories/order_repository.dart';
import 'dashboard_summary.dart';

enum DashboardStatus { loading, ready, failure }

class DashboardState extends Equatable {
  const new({
    this.status = DashboardStatus.loading,
    this.summary = const DashboardSummary(),
    this.customerCount = 0,
    this.now,
    this.backupsEnabled = false,
    this.lastBackup,
    this.backupReminderDismissed = false,
    this.failure,
  });

  /// Days without a backup before Home starts reminding.
  static const backupReminderDays = 7;

  final DashboardStatus status;
  final DashboardSummary summary;
  final int customerCount;

  /// The backup feature is on (offline mode).
  final bool backupsEnabled;

  /// Last backup file saved, UTC; `null` = never.
  final DateTime? lastBackup;

  /// Hidden for this visit after the tailor closed it.
  final bool backupReminderDismissed;

  /// UTC time the summary was computed for (drives "due today").
  final DateTime? now;
  final Failure? failure;

  /// Nothing recorded yet: show the getting-started card.
  bool get isFirstRun =>
      status == DashboardStatus.ready &&
      customerCount == 0 &&
      summary.totalOrders == 0;

  /// There is data worth losing and no recent backup.
  bool get showBackupReminder {
    final at = now;
    if (!backupsEnabled || backupReminderDismissed || at == null) return false;
    if (customerCount == 0) return false;
    final last = lastBackup;
    return last == null ||
        at.difference(last) > const Duration(days: backupReminderDays);
  }

  /// Whole days since the last backup; `null` = never backed up.
  int? get daysSinceBackup {
    final last = lastBackup;
    final at = now;
    return last == null || at == null ? null : at.difference(last).inDays;
  }

  DashboardState copyWith({bool? backupReminderDismissed}) => DashboardState(
    status: status,
    summary: summary,
    customerCount: customerCount,
    now: now,
    backupsEnabled: backupsEnabled,
    lastBackup: lastBackup,
    backupReminderDismissed:
        backupReminderDismissed ?? this.backupReminderDismissed,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    status,
    summary,
    customerCount,
    now,
    backupsEnabled,
    lastBackup,
    backupReminderDismissed,
    failure,
  ];
}

/// The Home tab. Combines live orders, this month's payments and the
/// workshop board, so every change anywhere in the app shows up here.
class DashboardCubit extends Cubit<DashboardState> {
  new({
    required this._orders,
    required this._customers,
    required this._clock,
    this._backups,
  }) : super(const DashboardState());

  final OrderRepository _orders;
  final CustomerRepository _customers;
  final Clock _clock;
  final BackupHistory? _backups;
  bool _reminderDismissed = false;
  StreamSubscription<DashboardState>? _subscription;

  void start() {
    unawaited(_subscription?.cancel());
    final now = _clock.nowUtc();
    final local = now.toLocal();
    final monthStart = DateTime(local.year, local.month);

    _subscription =
        Rx.combineLatest5(
          _orders.watchOrders(),
          _orders.watchPayments(from: monthStart),
          _orders.watchProduction(),
          _customers.watchCustomers().map((c) => c.length),
          _backups?.watchLastBackup() ?? Stream<DateTime?>.value(null),
          (orders, payments, production, customerCount, lastBackup) {
            final at = _clock.nowUtc();
            return DashboardState(
              status: DashboardStatus.ready,
              now: at,
              customerCount: customerCount,
              backupsEnabled: _backups != null,
              lastBackup: lastBackup,
              backupReminderDismissed: _reminderDismissed,
              summary: DashboardSummary.compute(
                orders: orders,
                monthPayments: payments,
                production: production,
                now: at,
              ),
            );
          },
        ).listen(
          emit,
          onError: (Object error, StackTrace stackTrace) => emit(
            DashboardState(
              status: DashboardStatus.failure,
              failure: StorageFailure(cause: error, stackTrace: stackTrace),
            ),
          ),
        );
  }

  /// Hides the backup reminder until Home is opened again.
  void dismissBackupReminder() {
    _reminderDismissed = true;
    emit(state.copyWith(backupReminderDismissed: true));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}

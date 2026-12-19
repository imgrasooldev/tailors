import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';

import '../../../../core/domain/entities/worker.dart';
import '../../../../core/domain/repositories/worker_repository.dart';

enum WorkersStatus { loading, ready, failure }

class WorkersState extends Equatable {
  const new({
    this.status = WorkersStatus.loading,
    this.accounts = const [],
    this.failure,
  });

  final WorkersStatus status;

  /// Active first, then by name (as the repository sorts them).
  final List<WorkerAccount> accounts;
  final Failure? failure;

  /// What the shop owes all karigars together. Advances (negative balances)
  /// are not netted off: one karigar's advance is not another's pay.
  int get totalPayable =>
      accounts.fold(0, (sum, a) => a.balance > 0 ? sum + a.balance : sum);

  /// Money out as advances, across karigars (a positive number).
  int get totalAdvance =>
      accounts.fold(0, (sum, a) => a.balance < 0 ? sum - a.balance : sum);

  @override
  List<Object?> get props => [status, accounts, failure];
}

/// Every karigar with their running balance.
class WorkersCubit extends Cubit<WorkersState> {
  new(this._workers) : super(const WorkersState());

  final WorkerRepository _workers;
  StreamSubscription<List<WorkerAccount>>? _subscription;

  void start() {
    unawaited(_subscription?.cancel());
    _subscription = _workers.watchAccounts().listen(
      (accounts) =>
          emit(WorkersState(status: WorkersStatus.ready, accounts: accounts)),
      onError: (Object error, StackTrace stackTrace) => emit(
        WorkersState(
          status: WorkersStatus.failure,
          accounts: state.accounts,
          failure: StorageFailure(cause: error, stackTrace: stackTrace),
        ),
      ),
    );
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}

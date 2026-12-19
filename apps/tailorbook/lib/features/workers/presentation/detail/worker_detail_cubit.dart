import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:kit_core/kit_core.dart';

import '../../../../core/domain/entities/worker.dart';
import '../../../../core/domain/repositories/worker_repository.dart';
import 'worker_period.dart';

enum WorkerDetailStatus { loading, ready, notFound, failure }

/// Money for one period, as the slip and the summary card show it.
class PeriodSummary extends Equatable {
  const new({
    this.pieces = 0,
    this.earned = 0,
    this.advances = 0,
    this.payouts = 0,
    this.bonus = 0,
    this.deductions = 0,
  });

  factory from(List<WorkerJob> jobs, List<WorkerEntry> entries) {
    var pieces = 0;
    var earned = 0;
    for (final job in jobs.where((j) => j.isStitched)) {
      pieces += job.quantity;
      earned += job.amount;
    }
    int sum(WorkerEntryKind kind) => entries
        .where((e) => e.kind == kind)
        .fold(0, (total, e) => total + e.amount);
    return PeriodSummary(
      pieces: pieces,
      earned: earned,
      advances: sum(WorkerEntryKind.advance),
      payouts: sum(WorkerEntryKind.payout),
      bonus: sum(WorkerEntryKind.bonus),
      deductions: sum(WorkerEntryKind.deduction),
    );
  }

  final int pieces;
  final int earned;
  final int advances;
  final int payouts;
  final int bonus;
  final int deductions;

  /// What the period adds to (or takes from) the balance.
  int get net => earned + bonus - advances - payouts - deductions;

  @override
  List<Object?> get props => [
    pieces,
    earned,
    advances,
    payouts,
    bonus,
    deductions,
  ];
}

/// Stitched pieces of one garment at one rate: "Shalwar kameez 6 × Rs 600".
class SlipLine extends Equatable {
  const new({
    required this.garmentKey,
    required this.garmentName,
    required this.quantity,
    required this.rate,
  });

  final String garmentKey;
  final String garmentName;
  final int quantity;
  final int rate;

  int get amount => quantity * rate;

  @override
  List<Object?> get props => [garmentKey, garmentName, quantity, rate];
}

class WorkerDetailState extends Equatable {
  const new({
    this.status = WorkerDetailStatus.loading,
    this.account,
    this.period = WorkerPeriod.thisWeek,
    this.from,
    this.to,
    this.jobs = const [],
    this.entries = const [],
    this.failure,
  });

  final WorkerDetailStatus status;
  final WorkerAccount? account;
  final WorkerPeriod period;

  /// The period's `[from, to)` in UTC; null for "all time".
  final DateTime? from;
  final DateTime? to;

  /// In-hand pieces (any date), then pieces stitched in the period.
  final List<WorkerJob> jobs;

  /// Entries in the period, newest first.
  final List<WorkerEntry> entries;
  final Failure? failure;

  Worker? get worker => account?.worker;
  int get balance => account?.balance ?? 0;

  List<WorkerJob> get inHand => jobs.where((j) => !j.isStitched).toList();
  List<WorkerJob> get done => jobs.where((j) => j.isStitched).toList();

  PeriodSummary get summary => PeriodSummary.from(jobs, entries);

  /// Stitched pieces grouped by garment and rate, largest amount first.
  List<SlipLine> get slipLines {
    final groups = <(String, int), SlipLine>{};
    for (final job in done) {
      final key = (job.garmentKey, job.rate);
      final line = groups[key];
      groups[key] = SlipLine(
        garmentKey: job.garmentKey,
        garmentName: job.garmentName,
        quantity: (line?.quantity ?? 0) + job.quantity,
        rate: job.rate,
      );
    }
    return groups.values.toList()..sort((a, b) => b.amount.compareTo(a.amount));
  }

  WorkerDetailState copyWith({
    WorkerDetailStatus? status,
    WorkerAccount? account,
    WorkerPeriod? period,
    (DateTime?, DateTime?)? range,
    List<WorkerJob>? jobs,
    List<WorkerEntry>? entries,
    Failure? failure,
  }) => WorkerDetailState(
    status: status ?? this.status,
    account: account ?? this.account,
    period: period ?? this.period,
    from: range == null ? from : range.$1,
    to: range == null ? to : range.$2,
    jobs: jobs ?? this.jobs,
    entries: entries ?? this.entries,
    failure: failure,
  );

  @override
  List<Object?> get props => [
    status,
    account,
    period,
    from,
    to,
    jobs,
    entries,
    failure,
  ];
}

/// One karigar's sheet: balance, work in hand, work done and payments for a
/// chosen period.
class WorkerDetailCubit extends Cubit<WorkerDetailState> {
  new(this._workers, this._clock) : super(const WorkerDetailState());

  final WorkerRepository _workers;
  final Clock _clock;
  late String _id;
  StreamSubscription<WorkerAccount?>? _account;
  StreamSubscription<List<WorkerJob>>? _jobs;
  StreamSubscription<List<WorkerEntry>>? _entries;
  bool _jobsLoaded = false;
  bool _entriesLoaded = false;

  DateTime get now => _clock.nowUtc();

  void start(String workerId, {WorkerPeriod period = WorkerPeriod.thisWeek}) {
    _id = workerId;
    unawaited(_account?.cancel());
    _account = _workers
        .watchAccount(workerId)
        .listen(
          (account) => account == null
              ? emit(state.copyWith(status: WorkerDetailStatus.notFound))
              : _emitReady(state.copyWith(account: account)),
          onError: _onError,
        );
    selectPeriod(period);
  }

  void selectPeriod(WorkerPeriod period) {
    final range = period.range(now);
    unawaited(_jobs?.cancel());
    unawaited(_entries?.cancel());
    _jobsLoaded = false;
    _entriesLoaded = false;
    emit(state.copyWith(period: period, range: range));
    _jobs = _workers.watchJobs(_id, from: range.$1, to: range.$2).listen((
      jobs,
    ) {
      _jobsLoaded = true;
      _emitReady(state.copyWith(jobs: jobs));
    }, onError: _onError);
    _entries = _workers.watchEntries(_id, from: range.$1, to: range.$2).listen((
      entries,
    ) {
      _entriesLoaded = true;
      _emitReady(state.copyWith(entries: entries));
    }, onError: _onError);
  }

  void _emitReady(WorkerDetailState next) {
    final ready =
        next.account != null &&
        _jobsLoaded &&
        _entriesLoaded &&
        next.status != WorkerDetailStatus.notFound;
    emit(ready ? next.copyWith(status: WorkerDetailStatus.ready) : next);
  }

  void _onError(Object error, StackTrace stackTrace) => emit(
    state.copyWith(
      status: WorkerDetailStatus.failure,
      failure: StorageFailure(cause: error, stackTrace: stackTrace),
    ),
  );

  /// Returns the failure, if any, so the sheet can show it.
  Future<Failure?> addEntry(WorkerEntryDraft draft) async {
    final result = await _workers.addEntry(draft);
    return result.failureOrNull;
  }

  Future<void> deleteEntry(String id) async {
    if (await _workers.deleteEntry(id) case Err(:final failure)) {
      emit(state.copyWith(failure: failure));
    }
  }

  @override
  Future<void> close() async {
    await _account?.cancel();
    await _jobs?.cancel();
    await _entries?.cancel();
    await super.close();
  }
}

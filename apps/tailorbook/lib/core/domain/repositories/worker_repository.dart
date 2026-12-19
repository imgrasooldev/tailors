import 'package:kit_core/kit_core.dart';

import '../entities/worker.dart';

/// Karigars, the pieces assigned to them and the money paid to them.
abstract interface class WorkerRepository {
  /// Every karigar with their running balance, active first, by name.
  Stream<List<WorkerAccount>> watchAccounts();

  Stream<WorkerAccount?> watchAccount(String workerId);

  Future<Result<Worker>> getWorker(String id);

  Future<Result<Worker>> saveWorker(WorkerDraft draft);

  /// Soft delete. Pieces keep their history; unstitched pieces are
  /// unassigned.
  Future<Result<void>> deleteWorker(String id);

  /// Assigns a piece to [workerId] at [rate] per piece (minor units), or
  /// unassigns it when [workerId] is null.
  Future<Result<void>> assign(String itemId, String? workerId, {int rate = 0});

  /// Pieces of [workerId], newest first. With [from]/[to], only pieces
  /// stitched in that range (plus, when [includeOpen], those still in hand).
  Stream<List<WorkerJob>> watchJobs(
    String workerId, {
    DateTime? from,
    DateTime? to,
    bool includeOpen = true,
  });

  Stream<List<WorkerEntry>> watchEntries(
    String workerId, {
    DateTime? from,
    DateTime? to,
  });

  Future<Result<WorkerEntry>> addEntry(WorkerEntryDraft draft);

  Future<Result<void>> deleteEntry(String id);
}

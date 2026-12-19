/// When the shop last saved a backup file.
///
/// The app is the only copy of the shop's data, so Home reminds the tailor
/// when the last backup is old. Implemented by the backup feature; absent
/// (not registered) when backups are switched off.
abstract interface class BackupHistory {
  /// The last successful backup, UTC; `null` when there has never been one.
  Stream<DateTime?> watchLastBackup();

  Future<void> recordBackup(DateTime atUtc);
}

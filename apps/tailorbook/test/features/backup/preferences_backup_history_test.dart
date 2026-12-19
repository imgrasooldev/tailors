import 'package:flutter_test/flutter_test.dart';
import 'package:kit_core/kit_core.dart';
import 'package:tailorbook/features/backup/data/preferences_backup_history.dart';

void main() {
  test('never backed up reads as null', () async {
    final history = PreferencesBackupHistory(InMemoryPreferencesStore());
    expect(await history.watchLastBackup().first, isNull);
    await history.dispose();
  });

  test('a recorded backup is remembered and survives a restart', () async {
    final prefs = InMemoryPreferencesStore();
    final at = DateTime.utc(2026, 12, 10, 8, 30);
    final history = PreferencesBackupHistory(prefs);
    final seen = history.watchLastBackup().take(2).toList();
    await Future<void>.delayed(Duration.zero);
    await history.recordBackup(at);
    expect(await seen, [null, at]);
    await history.dispose();

    final reopened = PreferencesBackupHistory(prefs);
    expect(await reopened.watchLastBackup().first, at);
    await reopened.dispose();
  });
}

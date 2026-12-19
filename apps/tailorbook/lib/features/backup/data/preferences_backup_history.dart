import 'dart:async';

import 'package:kit_core/kit_core.dart';
import 'package:rxdart/rxdart.dart';

import '../../../core/domain/repositories/backup_history.dart';

/// [BackupHistory] kept in the preferences store.
class PreferencesBackupHistory implements BackupHistory {
  new(this._prefs);

  static const key = 'backup.last_at';

  final PreferencesStore _prefs;
  BehaviorSubject<DateTime?>? _subject;

  BehaviorSubject<DateTime?> get _last {
    final existing = _subject;
    if (existing != null) return existing;
    final subject = BehaviorSubject<DateTime?>();
    _subject = subject;
    unawaited(
      _prefs.getString(key).then((raw) {
        if (!subject.hasValue) {
          subject.add(raw == null ? null : DateTime.tryParse(raw)?.toUtc());
        }
      }, onError: (Object _) => subject.add(null)),
    );
    return subject;
  }

  @override
  Stream<DateTime?> watchLastBackup() => _last.stream;

  @override
  Future<void> recordBackup(DateTime atUtc) async {
    await _prefs.setString(key, atUtc.toUtc().toIso8601String());
    _last.add(atUtc.toUtc());
  }

  Future<void> dispose() async => await _subject?.close();
}

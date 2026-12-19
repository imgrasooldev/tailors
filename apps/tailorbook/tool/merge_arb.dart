// Builds lib/l10n/arb/app_<lang>.arb from lib/l10n/parts/*.<lang>.json.
//
// Each feature keeps its strings in its own part file, so several people can
// add text at once without editing one huge file. Run, then `flutter gen-l10n`:
//
//   dart run tool/merge_arb.dart && flutter gen-l10n
import 'dart:convert';
import 'dart:io';

void main() {
  final parts =
      Directory('lib/l10n/parts')
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.json'))
          .toList()
        ..sort((a, b) {
          // base first, then alphabetical.
          String name(File f) => f.uri.pathSegments.last;
          if (name(a).startsWith('base.')) return -1;
          if (name(b).startsWith('base.')) return 1;
          return name(a).compareTo(name(b));
        });

  final byLang = <String, Map<String, Object?>>{};
  var failed = false;
  for (final file in parts) {
    final name = file.uri.pathSegments.last; // e.g. orders.en.json
    final segments = name.split('.');
    final lang = segments[segments.length - 2];
    final merged = byLang.putIfAbsent(lang, () => {'@@locale': lang});
    final content = jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
    for (final entry in content.entries) {
      if (entry.key == '@@locale') continue;
      if (merged.containsKey(entry.key)) {
        stderr.writeln('Duplicate key "${entry.key}" in $name');
        failed = true;
      }
      merged[entry.key] = entry.value;
    }
  }

  final english = byLang['en'] ?? {};
  for (final MapEntry(key: lang, value: strings) in byLang.entries) {
    if (lang != 'en') {
      final missing = english.keys
          .where((k) => !k.startsWith('@') && !strings.containsKey(k))
          .toList();
      if (missing.isNotEmpty) {
        stdout.writeln('[$lang] ${missing.length} keys fall back to English');
      }
    }
    File('lib/l10n/arb/app_$lang.arb').writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(strings)}\n',
    );
  }
  if (failed) exit(1);
  stdout.writeln(
    'Merged ${parts.length} parts into ${byLang.length} ARB files.',
  );
}

/// A small, forgiving CSV reader for registers saved from Excel, Google
/// Sheets or a phone spreadsheet app.
///
/// Handles quoted cells (with commas, line breaks and doubled `""`
/// inside), CRLF / LF / CR line ends and a UTF-8 byte-order mark. The
/// separator is guessed from the first line: comma, semicolon (Excel in
/// many European locales) or tab. Rows with only blank cells are dropped.
abstract final class CsvParser {
  static const _bom = '﻿';

  static List<List<String>> parse(String text) {
    var input = text;
    if (input.startsWith(_bom)) input = input.substring(1);
    final separator = detectSeparator(input);
    final rows = <List<String>>[];
    var row = <String>[];
    final cell = StringBuffer();
    var quoted = false;
    var i = 0;

    void endCell() {
      row.add(cell.toString());
      cell.clear();
    }

    void endRow() {
      endCell();
      if (row.any((c) => c.trim().isNotEmpty)) rows.add(row);
      row = <String>[];
    }

    while (i < input.length) {
      final c = input[i];
      if (quoted) {
        if (c == '"') {
          if (i + 1 < input.length && input[i + 1] == '"') {
            cell.write('"');
            i += 2;
            continue;
          }
          quoted = false;
        } else {
          cell.write(c);
        }
        i++;
        continue;
      }
      if (c == '"' && cell.toString().trim().isEmpty) {
        // A quote opens a quoted cell only at its start.
        cell.clear();
        quoted = true;
      } else if (c == separator) {
        endCell();
      } else if (c == '\r' || c == '\n') {
        endRow();
        if (c == '\r' && i + 1 < input.length && input[i + 1] == '\n') i++;
      } else {
        cell.write(c);
      }
      i++;
    }
    if (cell.isNotEmpty || row.isNotEmpty) endRow();
    return rows;
  }

  /// The separator used most on the first line, outside quotes.
  static String detectSeparator(String text) {
    final counts = {',': 0, ';': 0, '\t': 0};
    var quoted = false;
    for (var i = 0; i < text.length; i++) {
      final c = text[i];
      if (c == '"') quoted = !quoted;
      if (quoted) continue;
      if (c == '\n' || c == '\r') break;
      counts.update(c, (n) => n + 1, ifAbsent: () => 0);
    }
    var best = ',';
    for (final s in const [';', '\t']) {
      if (counts[s]! > counts[best]!) best = s;
    }
    return best;
  }

  /// Rows → CSV text (comma separated, quoted where needed, CRLF).
  static String encode(List<List<String>> rows) =>
      rows.map((r) => r.map(_quote).join(',')).join('\r\n');

  static String _quote(String cell) => cell.contains(RegExp('[",\r\n]'))
      ? '"${cell.replaceAll('"', '""')}"'
      : cell;
}

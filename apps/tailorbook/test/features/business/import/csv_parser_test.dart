import 'package:flutter_test/flutter_test.dart';
import 'package:tailorbook/features/business/domain/import/csv_parser.dart';

void main() {
  test('plain rows, CRLF, trailing newline', () {
    expect(CsvParser.parse('Name,Phone\r\nAli,0300\r\nSara,0321\r\n'), [
      ['Name', 'Phone'],
      ['Ali', '0300'],
      ['Sara', '0321'],
    ]);
  });

  test('UTF-8 BOM is dropped and Urdu kept', () {
    expect(CsvParser.parse('﻿نام,فون\nاحمد,0300'), [
      ['نام', 'فون'],
      ['احمد', '0300'],
    ]);
  });

  test('quoted cells keep commas, quotes and line breaks', () {
    const text =
        'Name,Address,Notes\n'
        '"Raza, Ali","House 5, Street ""A""","line one\r\nline two"\n';
    expect(CsvParser.parse(text), [
      ['Name', 'Address', 'Notes'],
      ['Raza, Ali', 'House 5, Street "A"', 'line one\r\nline two'],
    ]);
  });

  test('empty cells and blank lines', () {
    expect(CsvParser.parse('a,,c\n\n,,\n1,2,\r'), [
      ['a', '', 'c'],
      ['1', '2', ''],
    ]);
  });

  test('old Mac CR line ends', () {
    expect(CsvParser.parse('a,b\rc,d'), [
      ['a', 'b'],
      ['c', 'd'],
    ]);
  });

  test('semicolon and tab separators are detected', () {
    expect(CsvParser.parse('Name;Chest\nAli;38,5'), [
      ['Name', 'Chest'],
      ['Ali', '38,5'],
    ]);
    expect(CsvParser.parse('Name\tPhone\nAli\t0300'), [
      ['Name', 'Phone'],
      ['Ali', '0300'],
    ]);
  });

  test('encode round-trips', () {
    final rows = [
      ['Name', 'Notes'],
      ['Raza, Ali', 'says "hi"\nthanks'],
    ];
    expect(CsvParser.parse(CsvParser.encode(rows)), rows);
  });
}

import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../core/domain/catalog/measurement_fields.dart';
import '../../../../core/domain/entities/business_profile.dart';
import '../../../../core/domain/entities/customer.dart';
import '../../../../core/domain/entities/measurement.dart';
import '../../../../core/presentation/format/measure_format.dart';
import '../../../../core/presentation/labels.dart';
import '../../../../core/presentation/pdf/pdf_kit.dart';
import '../../../../l10n/l10n.dart';

/// One measurement version, ready to share as WhatsApp text or a printed
/// sheet. Everything the output needs is resolved up front.
class MeasurementSheet {
  const new({
    required this.shop,
    required this.customer,
    required this.garmentName,
    required this.fields,
    required this.record,
    required this.language,
    required this.l10n,
    this.previous,
  });

  final BusinessProfile shop;
  final Customer customer;
  final String garmentName;

  /// Fields in the garment's order; values missing from [record] are skipped.
  final List<MeasurementField> fields;
  final MeasurementRecord record;
  final MeasurementRecord? previous;
  final String language;
  final AppLocalizations l10n;

  MeasureFormat get _format => MeasureFormat(shop.unit);

  String get _date =>
      DateFormat.yMMMd(language).format(record.takenAt.toLocal());

  List<(MeasurementField, double)> get _rows => [
    for (final f in fields)
      if (record.values[f.key] case final v?) (f, v),
  ];

  /// WhatsApp-formatted text (`*bold*` headings, one field per line).
  String toText() {
    final unit = _format.suffix.trim();
    final buffer = StringBuffer()
      ..writeln('*${shop.name}*')
      ..writeln(l10n.measureShareHeading(garmentName))
      ..writeln('${customer.name} (${customer.code})')
      ..writeln('$_date · ${l10n.fit(record.fit)}')
      ..writeln();
    for (final (field, value) in _rows) {
      buffer.writeln(
        '▪ ${field.name.resolve(language)}: ${_format.format(value)} $unit',
      );
    }
    if (record.notes.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('${l10n.commonNotes}: ${record.notes}');
    }
    return buffer.toString().trimRight();
  }

  /// Printable sheet for A4, A5 or an 80 mm thermal printer.
  Future<Uint8List> toPdf(PaperSize size) async {
    final kit = await PdfKit.load();
    final compact = size == PaperSize.thermal80;
    final rtl = (language == 'ur' || language == 'ar') && kit.hasUnicode;
    final doc = pw.Document(
      theme: kit.theme,
      title: '$garmentName — ${customer.name}',
    );
    final fontSize = compact ? 8.0 : 11.0;
    final rows = _rows;

    pw.Widget infoLine(String label, String value) => pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 2),
      child: pw.Row(
        children: [
          pw.SizedBox(
            width: compact ? 50 : 90,
            child: pw.Text(
              label,
              style: pw.TextStyle(fontSize: fontSize - 1, color: PdfKit.muted),
            ),
          ),
          pw.Expanded(
            child: pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: fontSize,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    final unit = _format.suffix.trim();
    final table = pw.TableHelper.fromTextArray(
      headers: [
        l10n.measureField,
        '${l10n.measureValue} ($unit)',
        if (previous != null && !compact) l10n.measurePrevious,
      ],
      data: [
        for (final (field, value) in rows)
          [
            field.name.resolve(language),
            _format.format(value),
            if (previous != null && !compact)
              switch (previous!.values[field.key]) {
                final old? => _format.format(old),
                null => '—',
              },
          ],
      ],
      border: const pw.TableBorder(
        horizontalInside: pw.BorderSide(color: PdfKit.line, width: 0.5),
        bottom: pw.BorderSide(color: PdfKit.line, width: 0.5),
      ),
      headerStyle: pw.TextStyle(
        fontSize: fontSize - 1,
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.white,
      ),
      headerDecoration: const pw.BoxDecoration(color: PdfKit.ink),
      cellStyle: pw.TextStyle(fontSize: fontSize),
      cellAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.centerRight,
        2: pw.Alignment.centerRight,
      },
      oddRowDecoration: const pw.BoxDecoration(color: PdfKit.soft),
      cellPadding: pw.EdgeInsets.symmetric(
        horizontal: compact ? 3 : 8,
        vertical: compact ? 2 : 5,
      ),
    );

    doc.addPage(
      pw.Page(
        pageFormat: PdfKit.format(size).copyWith(
          marginLeft: compact ? null : 32,
          marginRight: compact ? null : 32,
          marginTop: compact ? null : 32,
          marginBottom: compact ? null : 32,
        ),
        textDirection: rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            kit.header(
              shop,
              title: l10n.measureSheetTitle,
              subtitle: _date,
              compact: compact,
            ),
            infoLine(
              l10n.measureSheetCustomer,
              '${customer.name} (${customer.code})',
            ),
            if (customer.contactNumber.isNotEmpty)
              infoLine(l10n.measureSheetPhone, customer.contactNumber),
            infoLine(l10n.measureSheetGarment, garmentName),
            infoLine(l10n.measureFit, l10n.fit(record.fit)),
            pw.SizedBox(height: compact ? 6 : 12),
            table,
            if (record.notes.isNotEmpty) ...[
              pw.SizedBox(height: compact ? 6 : 12),
              pw.Container(
                padding: const pw.EdgeInsets.all(6),
                decoration: const pw.BoxDecoration(color: PdfKit.soft),
                child: pw.Text(
                  '${l10n.commonNotes}: ${record.notes}',
                  style: pw.TextStyle(fontSize: fontSize - 1),
                ),
              ),
            ],
          ],
        ),
      ),
    );
    return await doc.save();
  }
}

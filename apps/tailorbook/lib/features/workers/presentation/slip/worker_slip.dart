import 'dart:typed_data';

import 'package:pdf/widgets.dart' as pw;

import '../../../../core/domain/entities/business_profile.dart';
import '../../../../core/presentation/pdf/pdf_kit.dart';

/// Translated, formatted text for a wage slip, prepared by the page (the
/// slip builders have no widget tree to read l10n or money format from).
typedef WorkerSlipContent = ({
  String title,
  String heading,
  String periodLabel,
  String period,
  String piecesTitle,
  String garmentHeader,
  String qtyHeader,
  String rateHeader,
  String amountHeader,

  /// (garment, qty, rate, amount)
  List<(String, String, String, String)> lines,

  /// (label, amount) for earned, advances, payouts…, in order.
  List<(String, String)> totals,
  (String, String) net,
  String paymentsTitle,

  /// (date, kind + note, signed amount)
  List<(String, String, String)> payments,
  (String, String) balance,
  String footer,
});

/// The slip as a WhatsApp message: short lines, no tables.
String buildWorkerSlipText(String shopName, WorkerSlipContent c) {
  final b = StringBuffer()
    ..writeln('*${c.heading}*')
    ..writeln(shopName)
    ..writeln('${c.periodLabel}: ${c.period}')
    ..writeln();
  if (c.lines.isNotEmpty) {
    b.writeln('*${c.piecesTitle}*');
    for (final (garment, qty, rate, amount) in c.lines) {
      b.writeln('• $garment: $qty × $rate = $amount');
    }
    b.writeln();
  }
  for (final (label, amount) in c.totals) {
    b.writeln('$label: $amount');
  }
  b
    ..writeln('*${c.net.$1}: ${c.net.$2}*')
    ..writeln();
  if (c.payments.isNotEmpty) {
    b.writeln('*${c.paymentsTitle}*');
    for (final (date, what, amount) in c.payments) {
      b.writeln('• $date  $what  $amount');
    }
    b.writeln();
  }
  b
    ..writeln('*${c.balance.$1}: ${c.balance.$2}*')
    ..writeln()
    ..write(c.footer);
  return b.toString();
}

/// A one-page A5 wage slip.
Future<Uint8List> buildWorkerSlipPdf(
  BusinessProfile shop,
  WorkerSlipContent c,
) async {
  final kit = await PdfKit.load();
  final doc = pw.Document(theme: kit.theme);

  const small = pw.TextStyle(fontSize: 9, color: PdfKit.muted);
  const body = pw.TextStyle(fontSize: 10);
  const bold = pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold);

  pw.Widget row(String label, String value, {bool strong = false}) =>
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 2),
        child: pw.Row(
          children: [
            pw.Expanded(child: pw.Text(label, style: strong ? bold : body)),
            pw.Text(value, style: strong ? bold : body),
          ],
        ),
      );

  pw.Widget title(String text) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 12, bottom: 4),
    child: pw.Text(
      text,
      style: const pw.TextStyle(
        fontSize: 11,
        fontWeight: pw.FontWeight.bold,
        color: PdfKit.ink,
      ),
    ),
  );

  doc.addPage(
    pw.Page(
      pageFormat: PdfKit.format(PaperSize.a5),
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          kit.header(shop, title: c.title, subtitle: c.period),
          pw.Text(
            c.heading,
            style: const pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.Text('${c.periodLabel}: ${c.period}', style: small),
          if (c.lines.isNotEmpty) ...[
            title(c.piecesTitle),
            pw.TableHelper.fromTextArray(
              headers: [
                c.garmentHeader,
                c.qtyHeader,
                c.rateHeader,
                c.amountHeader,
              ],
              data: [
                for (final (g, q, r, a) in c.lines) [g, q, r, a],
              ],
              border: null,
              headerStyle: const pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: PdfKit.ink,
              ),
              headerDecoration: const pw.BoxDecoration(color: PdfKit.soft),
              cellStyle: body,
              cellAlignments: {
                0: pw.Alignment.centerLeft,
                1: pw.Alignment.centerRight,
                2: pw.Alignment.centerRight,
                3: pw.Alignment.centerRight,
              },
              rowDecoration: const pw.BoxDecoration(
                border: pw.Border(
                  bottom: pw.BorderSide(color: PdfKit.line, width: 0.5),
                ),
              ),
            ),
          ],
          pw.SizedBox(height: 10),
          for (final (label, value) in c.totals) row(label, value),
          pw.Divider(color: PdfKit.line),
          row(c.net.$1, c.net.$2, strong: true),
          if (c.payments.isNotEmpty) ...[
            title(c.paymentsTitle),
            for (final (date, what, amount) in c.payments)
              row('$date   $what', amount),
          ],
          pw.SizedBox(height: 12),
          pw.Container(
            padding: const pw.EdgeInsets.all(8),
            decoration: const pw.BoxDecoration(
              color: PdfKit.soft,
              borderRadius: pw.BorderRadius.all(pw.Radius.circular(4)),
            ),
            child: row(c.balance.$1, c.balance.$2, strong: true),
          ),
          pw.Spacer(),
          pw.Center(child: pw.Text(c.footer, style: small)),
        ],
      ),
    ),
  );
  return await doc.save();
}

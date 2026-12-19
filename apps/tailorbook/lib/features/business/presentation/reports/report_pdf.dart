import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../core/domain/entities/business_profile.dart';
import '../../../../core/presentation/pdf/pdf_kit.dart';

/// Translated text and formatted numbers for the PDF, prepared by the page
/// (the PDF code has no access to the widget tree).
typedef ReportPdfContent = ({
  String title,
  String periodLabel,
  List<(String, String)> headline,
  String garmentsTitle,
  List<(String, String, String)> garments,
  String methodsTitle,
  List<(String, String)> methods,
  String expensesTitle,
  List<(String, String)> expenses,
  String footer,
});

/// Builds the one-page business report.
Future<Uint8List> buildReportPdf(
  BusinessProfile shop,
  ReportPdfContent c,
) async {
  final kit = await PdfKit.load();
  final doc = pw.Document(theme: kit.theme);

  pw.Widget section(String title, List<pw.Widget> rows) => pw.Padding(
    padding: const pw.EdgeInsets.only(top: 16),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.Text(
          title,
          style: const pw.TextStyle(
            fontWeight: pw.FontWeight.bold,
            color: PdfKit.ink,
            fontSize: 12,
          ),
        ),
        pw.SizedBox(height: 6),
        ...rows,
      ],
    ),
  );

  pw.Widget row(List<String> cells, {bool shaded = false}) => pw.Container(
    color: shaded ? PdfKit.soft : null,
    padding: const pw.EdgeInsets.symmetric(vertical: 4, horizontal: 6),
    child: pw.Row(
      children: [
        for (final (i, cell) in cells.indexed)
          pw.Expanded(
            flex: i == 0 ? 3 : 2,
            child: pw.Text(
              cell,
              textAlign: i == 0 ? pw.TextAlign.left : pw.TextAlign.right,
              style: const pw.TextStyle(fontSize: 10),
            ),
          ),
      ],
    ),
  );

  doc.addPage(
    pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          kit.header(shop, title: c.title, subtitle: c.periodLabel),
          pw.Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (label, value) in c.headline)
                pw.Container(
                  width: 160,
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfKit.line),
                    borderRadius: pw.BorderRadius.circular(6),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        label,
                        style: const pw.TextStyle(
                          fontSize: 9,
                          color: PdfKit.muted,
                        ),
                      ),
                      pw.SizedBox(height: 2),
                      pw.Text(
                        value,
                        style: const pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          if (c.garments.isNotEmpty)
            section(c.garmentsTitle, [
              for (final (i, (a, b, d)) in c.garments.indexed)
                row([a, b, d], shaded: i.isEven),
            ]),
          if (c.methods.isNotEmpty)
            section(c.methodsTitle, [
              for (final (i, (a, b)) in c.methods.indexed)
                row([a, b], shaded: i.isEven),
            ]),
          if (c.expenses.isNotEmpty)
            section(c.expensesTitle, [
              for (final (i, (a, b)) in c.expenses.indexed)
                row([a, b], shaded: i.isEven),
            ]),
          pw.Spacer(),
          pw.Text(
            c.footer,
            style: const pw.TextStyle(fontSize: 8, color: PdfKit.muted),
          ),
        ],
      ),
    ),
  );
  return await doc.save();
}

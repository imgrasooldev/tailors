import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../domain/entities/business_profile.dart';

/// Shared building blocks for every PDF the app prints (invoice,
/// measurement sheet, reports): fonts, colours, the shop header.
///
/// Fonts are bundled (`assets/fonts/`), so PDFs work with no internet and
/// show Urdu / Arabic names. If a font file is missing the built-in
/// Helvetica is used (Latin only).
class PdfKit {
  const new _(this.theme, {required this.hasUnicode});

  static const ink = PdfColor.fromInt(0xFF1E3A5F);
  static const brass = PdfColor.fromInt(0xFFB8893B);
  static const muted = PdfColor.fromInt(0xFF5F6B7A);
  static const line = PdfColor.fromInt(0xFFD9DEE5);
  static const soft = PdfColor.fromInt(0xFFF3F5F8);

  final pw.ThemeData theme;
  final bool hasUnicode;

  static PdfKit? _cached;

  static Future<PdfKit> load() async {
    if (_cached case final kit?) return kit;
    final regular = await _font('assets/fonts/NotoSans-Regular.ttf');
    final bold = await _font('assets/fonts/NotoSans-Bold.ttf');
    final arabic = await _font('assets/fonts/NotoNaskhArabic-Regular.ttf');
    final theme = regular == null
        ? pw.ThemeData.withFont()
        : pw.ThemeData.withFont(
            base: regular,
            bold: bold ?? regular,
            fontFallback: [?arabic],
          );
    return _cached = PdfKit._(theme, hasUnicode: regular != null);
  }

  static Future<pw.Font?> _font(String asset) async {
    try {
      return pw.Font.ttf(await rootBundle.load(asset));
    } on Object {
      return null;
    }
  }

  /// Shop name, address and contact, with a brass rule under it.
  pw.Widget header(
    BusinessProfile shop, {
    required String title,
    String? subtitle,
    bool compact = false,
  }) => pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
    children: [
      pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  shop.name,
                  style: pw.TextStyle(
                    fontSize: compact ? 13 : 20,
                    fontWeight: pw.FontWeight.bold,
                    color: ink,
                  ),
                ),
                if (shop.address.isNotEmpty)
                  pw.Text(
                    shop.address,
                    style: pw.TextStyle(
                      fontSize: compact ? 7 : 9,
                      color: muted,
                    ),
                  ),
                if (shop.phone.isNotEmpty || shop.whatsapp.isNotEmpty)
                  pw.Text(
                    [
                      shop.phone,
                      shop.whatsapp,
                    ].where((p) => p.isNotEmpty).toSet().join(' · '),
                    style: pw.TextStyle(
                      fontSize: compact ? 7 : 9,
                      color: muted,
                    ),
                  ),
              ],
            ),
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text(
                title.toUpperCase(),
                style: pw.TextStyle(
                  fontSize: compact ? 10 : 16,
                  fontWeight: pw.FontWeight.bold,
                  color: brass,
                  letterSpacing: 1.2,
                ),
              ),
              if (subtitle != null)
                pw.Text(
                  subtitle,
                  style: pw.TextStyle(fontSize: compact ? 8 : 10, color: muted),
                ),
            ],
          ),
        ],
      ),
      pw.SizedBox(height: compact ? 4 : 10),
      pw.Container(height: 2, color: brass),
      pw.SizedBox(height: compact ? 6 : 14),
    ],
  );

  /// Paper sizes offered in the print / share sheet.
  static PdfPageFormat format(PaperSize size) => switch (size) {
    PaperSize.a4 => PdfPageFormat.a4,
    PaperSize.a5 => PdfPageFormat.a5,
    // 80 mm thermal roll, height grows with content.
    PaperSize.thermal80 => const PdfPageFormat(
      80 * PdfPageFormat.mm,
      double.infinity,
      marginAll: 4 * PdfPageFormat.mm,
    ),
  };
}

enum PaperSize { a4, a5, thermal80 }

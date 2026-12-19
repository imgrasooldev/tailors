import 'dart:typed_data';

import 'package:pdf/widgets.dart' as pw;

import '../../../../core/domain/catalog/style_options.dart';
import '../../../../core/domain/entities/business_profile.dart';
import '../../../../core/domain/entities/order.dart';
import '../../../../core/domain/entities/payment.dart';
import '../../../../core/presentation/labels.dart';
import '../../../../core/presentation/pdf/pdf_kit.dart';
import '../../../../l10n/l10n.dart';

/// Everything the invoice needs that depends on the app's language and
/// the shop's formats.
class InvoiceFormat {
  const new({
    required this.l10n,
    required this.money,
    required this.date,
    required this.language,
  });

  final AppLocalizations l10n;
  final String Function(int minor) money;
  final String Function(DateTime utc) date;
  final String language;

  bool get isRtl => language == 'ur' || language == 'ar';
}

/// The customer's invoice: shop header, pieces, totals, payments, terms and
/// a tear-off pickup token. Fits A4, A5 or an 80 mm thermal roll.
Future<Uint8List> buildInvoicePdf({
  required Order order,
  required List<Payment> payments,
  required BusinessProfile shop,
  required InvoiceFormat format,
  PaperSize size = PaperSize.a4,
}) async {
  final kit = await PdfKit.load();
  final l10n = format.l10n;
  final thermal = size == PaperSize.thermal80;
  final base = thermal ? 7.5 : (size == PaperSize.a5 ? 8.5 : 10.0);
  final small = pw.TextStyle(fontSize: base - 1.5, color: PdfKit.muted);
  final normal = pw.TextStyle(fontSize: base);
  final bold = pw.TextStyle(fontSize: base, fontWeight: pw.FontWeight.bold);
  final totals = order.totals;

  pw.Widget row(String label, String value, {bool strong = false}) =>
      pw.Padding(
        padding: const pw.EdgeInsets.symmetric(vertical: 1.5),
        child: pw.Row(
          children: [
            pw.Expanded(child: pw.Text(label, style: strong ? bold : normal)),
            pw.Text(value, style: strong ? bold : normal),
          ],
        ),
      );

  String styleLine(OrderItem item) => [
    for (final e in item.styles.entries)
      if (StyleGroups.byKey[e.key] case final group?)
        [
          group.name.resolve(format.language),
          group.option(e.value)?.name.resolve(format.language) ?? e.value,
        ].join(': '),
  ].join(' · ');

  final info = pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.start,
    children: [
      pw.Expanded(
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(l10n.invoiceBillTo, style: small),
            pw.Text(order.customerName, style: bold),
            if (order.customerPhone.isNotEmpty)
              pw.Text(order.customerPhone, style: normal),
          ],
        ),
      ),
      pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          pw.Text(
            '${l10n.invoiceBooked}: ${format.date(order.bookedAt)}',
            style: normal,
          ),
          if (order.trialAt case final trial?)
            pw.Text(
              '${l10n.invoiceTrial}: ${format.date(trial)}',
              style: normal,
            ),
          pw.Text(
            '${l10n.invoiceDelivery}: ${format.date(order.dueAt)}',
            style: bold,
          ),
          pw.Text(l10n.status(order.status), style: small),
        ],
      ),
    ],
  );

  final items = thermal
      ? pw.Column(
          children: [
            for (final item in order.items)
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                  children: [
                    row(
                      '${item.garmentName} × ${item.quantity}',
                      format.money(item.total),
                    ),
                    if (item.styles.isNotEmpty)
                      pw.Text(styleLine(item), style: small),
                  ],
                ),
              ),
          ],
        )
      : pw.TableHelper.fromTextArray(
          border: null,
          headerDecoration: const pw.BoxDecoration(color: PdfKit.soft),
          headerStyle: bold.copyWith(color: PdfKit.ink),
          cellStyle: normal,
          cellPadding: const pw.EdgeInsets.symmetric(
            horizontal: 6,
            vertical: 5,
          ),
          rowDecoration: const pw.BoxDecoration(
            border: pw.Border(
              bottom: pw.BorderSide(color: PdfKit.line, width: 0.5),
            ),
          ),
          columnWidths: {
            0: const pw.FlexColumnWidth(5),
            1: const pw.FlexColumnWidth(1.2),
            2: const pw.FlexColumnWidth(2),
            3: const pw.FlexColumnWidth(2),
          },
          cellAlignments: {
            1: pw.Alignment.center,
            2: pw.Alignment.centerRight,
            3: pw.Alignment.centerRight,
          },
          headers: [
            l10n.invoiceItem,
            l10n.invoiceQty,
            l10n.invoiceRate,
            l10n.invoiceAmount,
          ],
          data: [
            for (final item in order.items)
              [
                if (item.styles.isEmpty)
                  item.garmentName
                else
                  '${item.garmentName}\n${styleLine(item)}',
                '${item.quantity}',
                format.money(item.unitPrice),
                format.money(item.total),
              ],
          ],
        );

  final money = pw.Container(
    width: thermal ? double.infinity : 220,
    child: pw.Column(
      children: [
        row(l10n.orderSubtotal, format.money(totals.subtotal)),
        if (totals.discount > 0)
          row(l10n.orderDiscount, '− ${format.money(totals.discount)}'),
        if (totals.surcharge > 0)
          row(l10n.orderSurcharge, format.money(totals.surcharge)),
        if (totals.tax > 0)
          row(
            l10n.orderTaxLine(totals.taxPercent.toStringAsFixed(1)),
            format.money(totals.tax),
          ),
        pw.Divider(color: PdfKit.line, thickness: 0.8),
        row(l10n.commonTotal, format.money(totals.total), strong: true),
        row(l10n.commonPaid, format.money(order.paid)),
        row(
          l10n.commonBalance,
          format.money(order.balance.clamp(0, 1 << 52)),
          strong: true,
        ),
      ],
    ),
  );

  final paymentList = payments.isEmpty
      ? pw.SizedBox()
      : pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.SizedBox(height: 8),
            pw.Text(l10n.invoicePayments, style: bold),
            for (final p in payments)
              row(
                '${format.date(p.paidAt)} · ${l10n.paymentKind(p.kind)} · '
                '${l10n.method(p.method)}',
                (p.kind == PaymentKind.refund ? '− ' : '') +
                    format.money(p.amount),
              ),
          ],
        );

  final token = pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
    children: [
      pw.SizedBox(height: thermal ? 8 : 16),
      pw.Row(
        children: [
          pw.Text('✂', style: small),
          pw.SizedBox(width: 4),
          pw.Expanded(
            child: pw.Container(
              height: 0.6,
              decoration: const pw.BoxDecoration(
                border: pw.Border(
                  top: pw.BorderSide(
                    color: PdfKit.muted,
                    width: 0.6,
                    style: pw.BorderStyle.dashed,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      pw.SizedBox(height: 6),
      pw.Container(
        padding: const pw.EdgeInsets.all(8),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: PdfKit.ink, width: 1),
          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
        ),
        child: pw.Row(
          children: [
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(l10n.invoiceToken, style: small),
                  pw.Text(
                    order.number,
                    style: pw.TextStyle(
                      fontSize: base + 8,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfKit.ink,
                    ),
                  ),
                  pw.Text(order.customerName, style: normal),
                ],
              ),
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(l10n.invoiceDelivery, style: small),
                pw.Text(format.date(order.dueAt), style: bold),
                pw.Text(
                  '${l10n.commonBalance}: '
                  '${format.money(order.balance.clamp(0, 1 << 52))}',
                  style: normal,
                ),
              ],
            ),
            pw.SizedBox(width: 8),
            pw.BarcodeWidget(
              barcode: pw.Barcode.qrCode(),
              data: order.number,
              width: thermal ? 40 : 54,
              height: thermal ? 40 : 54,
            ),
          ],
        ),
      ),
    ],
  );

  final children = <pw.Widget>[
    kit.header(
      shop,
      title: l10n.invoiceTitle,
      subtitle: order.number,
      compact: thermal,
    ),
    info,
    pw.SizedBox(height: thermal ? 6 : 14),
    items,
    pw.SizedBox(height: 8),
    pw.Align(alignment: pw.Alignment.centerRight, child: money),
    paymentList,
    if (order.notes.isNotEmpty) ...[
      pw.SizedBox(height: 8),
      pw.Text(order.notes, style: small),
    ],
    if (shop.invoiceTerms.isNotEmpty) ...[
      pw.SizedBox(height: 10),
      pw.Text(l10n.invoiceTerms, style: bold),
      pw.Text(shop.invoiceTerms, style: small),
    ],
    pw.SizedBox(height: 8),
    pw.Center(child: pw.Text(l10n.invoiceThanks, style: small)),
    token,
  ];

  final doc = pw.Document(theme: kit.theme, title: order.number);
  final direction = format.isRtl && kit.hasUnicode
      ? pw.TextDirection.rtl
      : pw.TextDirection.ltr;
  if (thermal) {
    doc.addPage(
      pw.Page(
        pageFormat: PdfKit.format(size),
        textDirection: direction,
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  } else {
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfKit.format(size),
        margin: const pw.EdgeInsets.all(28),
        textDirection: direction,
        build: (_) => children,
      ),
    );
  }
  return await doc.save();
}

import 'package:flutter/services.dart';
import 'package:kit_ui/kit_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../../../core/domain/entities/business_profile.dart';
import '../../../../core/presentation/pdf/pdf_kit.dart';
import '../../../../core/presentation/util/contact_launcher.dart';
import '../../../../l10n/l10n.dart';
import 'measurement_sheet.dart';

/// Bottom sheet: send on WhatsApp, copy, print or share as PDF.
Future<void> showMeasurementShareSheet(
  BuildContext context,
  MeasurementSheet sheet,
) => showModalBottomSheet<void>(
  context: context,
  useSafeArea: true,
  builder: (sheetContext) => _ShareSheet(sheet: sheet, host: context),
);

class _ShareSheet extends StatelessWidget {
  const new({required this.sheet, required this.host});

  final MeasurementSheet sheet;

  /// The page behind the sheet, for messages after the sheet closes.
  final BuildContext host;

  String get _fileName => '${sheet.customer.code}-${sheet.garmentName}'
      .replaceAll(RegExp(r'[^\w\-]+'), '_');

  Future<void> _whatsApp(BuildContext context) async {
    final l10n = context.l10n;
    Navigator.pop(context);
    final number = sheet.customer.contactNumber;
    if (number.isEmpty) {
      host.showMessage(l10n.whatsAppMissing, isError: true);
      return;
    }
    final ok = await ContactLauncher.whatsApp(
      number,
      sheet.toText(),
      dialCode: CountryPreset.byCode(sheet.shop.countryCode)?.dialCode ?? '',
    );
    if (!ok && host.mounted) host.showMessage(l10n.openFailed, isError: true);
  }

  Future<void> _copy(BuildContext context) async {
    final l10n = context.l10n;
    Navigator.pop(context);
    await Clipboard.setData(ClipboardData(text: sheet.toText()));
    if (host.mounted) host.showMessage(l10n.measureCopied);
  }

  Future<void> _print(BuildContext context, PaperSize size) async {
    Navigator.pop(context);
    await Printing.layoutPdf(
      name: _fileName,
      format: PdfKit.format(size),
      onLayout: (_) => sheet.toPdf(size),
    );
  }

  Future<void> _sharePdf(BuildContext context) async {
    Navigator.pop(context);
    final bytes = await sheet.toPdf(PaperSize.a4);
    await Printing.sharePdf(bytes: bytes, filename: '$_fileName.pdf');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: Space.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              Space.lg,
              0,
              Space.lg,
              Space.sm,
            ),
            child: Text(l10n.measureShareTitle, style: context.text.titleLarge),
          ),
          ListTile(
            leading: const Icon(Icons.chat_outlined),
            title: Text(l10n.measureShareWhatsApp),
            subtitle: Text(l10n.measureShareWhatsAppHint),
            onTap: () => _whatsApp(context),
          ),
          ListTile(
            leading: const Icon(Icons.copy_all_outlined),
            title: Text(l10n.measureShareCopy),
            onTap: () => _copy(context),
          ),
          ListTile(
            leading: const Icon(Icons.picture_as_pdf_outlined),
            title: Text(l10n.measureSharePdf),
            onTap: () => _sharePdf(context),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              Space.lg,
              Space.sm,
              Space.lg,
              Space.sm,
            ),
            child: Text(
              l10n.measurePrintOn,
              style: context.text.labelLarge?.copyWith(
                color: context.colors.onSurfaceVariant,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.md),
            child: Wrap(
              spacing: Space.sm,
              runSpacing: Space.sm,
              children: [
                for (final (size, label, icon) in [
                  (
                    PaperSize.a4,
                    l10n.measurePaperA4,
                    Icons.description_outlined,
                  ),
                  (PaperSize.a5, l10n.measurePaperA5, Icons.note_outlined),
                  (
                    PaperSize.thermal80,
                    l10n.measurePaperThermal,
                    Icons.receipt_outlined,
                  ),
                ])
                  ActionChip(
                    avatar: Icon(icon, size: 18),
                    label: Text(label),
                    onPressed: () => _print(context, size),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

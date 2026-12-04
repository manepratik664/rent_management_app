import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';
import 'package:rent_management_app/l10n/app_localizations.dart';
import 'package:rent_management_app/services/export_platform_helper.dart';
import 'package:rent_management_app/services/pdf_export_service.dart';
import 'package:share_plus/share_plus.dart';

/// Displays an interactive PDF receipt preview with Share and Save/Print controls.
class ReceiptPreviewScreen extends StatelessWidget {
  const ReceiptPreviewScreen({super.key, required this.receiptData});

  final RentReceiptData receiptData;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('${l10n.receiptPreviewTitle} · ${receiptData.receiptNumber}'),
        actions: [
          IconButton(
            tooltip: l10n.shareAction,
            icon: const Icon(Icons.share_outlined),
            onPressed: () async {
              final theme = await ExportPlatformHelper.loadOfflinePdfTheme();
              final bytes = await PdfExportService.buildRentReceiptBytes(
                receiptData,
                theme: theme,
              );
              final file = await ExportPlatformHelper.saveTempFile(
                bytes,
                '${receiptData.receiptNumber}.pdf',
              );
              await SharePlus.instance.share(
                ShareParams(
                  files: <XFile>[XFile(file.path)],
                  subject:
                      '${l10n.receiptPreviewTitle} ${receiptData.receiptNumber}',
                ),
              );
            },
          ),
        ],
      ),
      body: PdfPreview(
        canChangeOrientation: false,
        canChangePageFormat: false,
        pdfFileName: '${receiptData.receiptNumber}.pdf',
        build: (_) async {
          final theme = await ExportPlatformHelper.loadOfflinePdfTheme();
          return PdfExportService.buildRentReceiptBytes(
            receiptData,
            theme: theme,
          );
        },
      ),
    );
  }
}

import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:rent_management_app/core/utils/money_utils.dart';
import 'package:rent_management_app/features/reports/data/reports_repository.dart';

class RentReceiptData {
  const RentReceiptData({
    required this.receiptNumber,
    required this.ownerName,
    required this.propertyName,
    required this.propertyAddress,
    required this.tenantName,
    required this.tenantMobile,
    required this.roomNumber,
    required this.paymentDateEpochMs,
    required this.billingMonthLabel,
    required this.amountPaidPaise,
    required this.paymentMethodLabel,
    this.transactionRef,
    required this.remainingBalancePaise,
  });

  final String receiptNumber;
  final String ownerName;
  final String propertyName;
  final String propertyAddress;
  final String tenantName;
  final String tenantMobile;
  final String roomNumber;
  final int paymentDateEpochMs;
  final String billingMonthLabel;
  final int amountPaidPaise;
  final String paymentMethodLabel;
  final String? transactionRef;
  final int remainingBalancePaise;
}

/// Pure-Dart PDF generator for rent receipts and all 16 business reports.
abstract final class PdfExportService {
  static Future<Uint8List> buildRentReceiptBytes(
    RentReceiptData data, {
    pw.ThemeData? theme,
  }) async {
    final doc = pw.Document(theme: theme ?? pw.ThemeData.base());
    final payDate = DateFormat.yMMMd().format(
      DateTime.fromMillisecondsSinceEpoch(data.paymentDateEpochMs),
    );

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(24),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey400, width: 1.2),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'RENT PAYMENT RECEIPT',
                          style: pw.TextStyle(
                            fontSize: 18,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.blue900,
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          data.propertyName,
                          style: pw.TextStyle(
                            fontSize: 13,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.Text(
                          data.propertyAddress,
                          style: const pw.TextStyle(
                            fontSize: 10,
                            color: PdfColors.grey700,
                          ),
                        ),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(
                          'Receipt #: ${data.receiptNumber}',
                          style: pw.TextStyle(
                            fontSize: 11,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text('Date: $payDate'),
                      ],
                    ),
                  ],
                ),
                pw.Divider(height: 28, color: PdfColors.grey400),
                _pdfRow('Owner / Landlord', data.ownerName),
                _pdfRow('Tenant Name', data.tenantName),
                _pdfRow('Tenant Mobile', data.tenantMobile),
                _pdfRow('Room Number', data.roomNumber),
                _pdfRow('Billing Period', data.billingMonthLabel),
                _pdfRow('Payment Method', data.paymentMethodLabel),
                if (data.transactionRef != null &&
                    data.transactionRef!.isNotEmpty)
                  _pdfRow('Transaction Reference', data.transactionRef!),
                pw.Divider(height: 24, color: PdfColors.grey400),
                pw.Container(
                  padding: const pw.EdgeInsets.all(14),
                  color: PdfColors.blue50,
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text(
                        'Amount Paid',
                        style: pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.Text(
                        MoneyUtils.formatPaise(data.amountPaidPaise),
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.blue900,
                        ),
                      ),
                    ],
                  ),
                ),
                pw.SizedBox(height: 12),
                _pdfRow(
                  'Remaining Pending Balance',
                  MoneyUtils.formatPaise(data.remainingBalancePaise),
                ),
                pw.Spacer(),
                pw.Text(
                  'Generated offline by Rent Management System',
                  style: const pw.TextStyle(
                    fontSize: 9,
                    color: PdfColors.grey600,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );

    return doc.save();
  }

  static Future<Uint8List> buildReportPdfBytes({
    required String title,
    required ReportTableData data,
    pw.ThemeData? theme,
  }) async {
    final doc = pw.Document(theme: theme ?? pw.ThemeData.base());
    final generatedAt = DateFormat.yMMMd().add_jm().format(DateTime.now());

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(24),
        build: (context) => [
          pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.blue900,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'Generated: $generatedAt',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 12),
          if (data.summaryTotals.isNotEmpty) ...[
            pw.Wrap(
              spacing: 16,
              children: data.summaryTotals.entries
                  .map(
                    (e) => pw.Text(
                      '${e.key}: ${e.value}',
                      style: pw.TextStyle(
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  )
                  .toList(),
            ),
            pw.SizedBox(height: 12),
          ],
          pw.TableHelper.fromTextArray(
            headers: data.columns,
            data: data.rows,
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 9,
              color: PdfColors.white,
            ),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.blue800),
            cellStyle: const pw.TextStyle(fontSize: 8.5),
            cellPadding: const pw.EdgeInsets.symmetric(
              horizontal: 6,
              vertical: 5,
            ),
          ),
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _pdfRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            label,
            style: const pw.TextStyle(color: PdfColors.grey700, fontSize: 11),
          ),
          pw.Text(
            value,
            style: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

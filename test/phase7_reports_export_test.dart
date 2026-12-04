import 'dart:convert';

import 'package:excel/excel.dart';
import 'package:rent_management_app/core/constants/app_enums.dart';
import 'package:rent_management_app/features/reports/data/reports_repository.dart';
import 'package:rent_management_app/models/expense_model.dart';
import 'package:rent_management_app/services/excel_export_service.dart';
import 'package:rent_management_app/services/pdf_export_service.dart';
import 'package:test/test.dart';

void main() {
  group('Reports & Export Services', () {
    test('covers all 16 required report types', () {
      expect(ReportType.values.length, 16);
    });

    test('ExcelExportService builds a readable .xlsx workbook with rows & totals', () {
      const table = ReportTableData(
        reportType: ReportType.monthlyRentCollection,
        columns: <String>['Tenant', 'Room', 'Expected', 'Received', 'Pending'],
        rows: <List<String>>[
          <String>['Amit', '101', '₹3,000', '₹3,000', '₹0'],
          <String>['Rahul', '101', '₹3,000', '₹1,500', '₹1,500'],
        ],
        summaryTotals: <String, String>{
          'Expected': '₹6,000',
          'Received': '₹4,500',
          'Pending': '₹1,500',
        },
      );

      final bytes = ExcelExportService.buildReportExcelBytes(
        sheetTitle: 'Monthly Rent',
        data: table,
      );
      expect(bytes, isNotEmpty);

      final decoded = Excel.decodeBytes(bytes);
      final sheet = decoded.tables['Monthly Rent'];
      expect(sheet, isNotNull);
      expect(sheet!.maxRows, greaterThanOrEqualTo(6));
      expect(sheet.rows.first.first?.value.toString(), 'Tenant');
    });

    test('ExpenseModel serializes and deserializes cleanly', () {
      const now = 1700000000000;
      const exp = ExpenseModel(
        expenseId: 'e1',
        ownerId: 'o1',
        propertyId: 'p1',
        roomId: 'r1',
        title: 'Water pump repair',
        category: ExpenseCategory.plumbing,
        amountPaise: 120000,
        expenseDate: now,
        paymentMethod: PaymentMethod.upi,
        createdAt: now,
        updatedAt: now,
      );
      final decoded = ExpenseModel.fromMap(exp.toMap());
      expect(decoded.title, 'Water pump repair');
      expect(decoded.category, ExpenseCategory.plumbing);
      expect(decoded.amountPaise, 120000);
    });

    test('PdfExportService generates valid PDF bytes for receipts and reports', () async {
      final receiptBytes = await PdfExportService.buildRentReceiptBytes(
        const RentReceiptData(
          receiptNumber: 'RCP-202612-ABCDEF',
          ownerName: 'Ramesh Kulkarni',
          propertyName: 'Sai Krupa PG',
          propertyAddress: '12 MG Road, Pune',
          tenantName: 'Amit Deshmukh',
          tenantMobile: '9876543210',
          roomNumber: '101',
          paymentDateEpochMs: 1700000000000,
          billingMonthLabel: 'Dec 2026',
          amountPaidPaise: 300000,
          paymentMethodLabel: 'UPI',
          transactionRef: 'UPI-123456',
          remainingBalancePaise: 0,
        ),
      );
      expect(receiptBytes.length, greaterThan(100));
      expect(utf8.decode(receiptBytes.sublist(0, 5)), '%PDF-');

      const table = ReportTableData(
        reportType: ReportType.monthlyRentCollection,
        columns: <String>['Tenant', 'Expected', 'Received'],
        rows: <List<String>>[
          <String>['Amit', '3000', '3000'],
        ],
        summaryTotals: <String, String>{'Received': '3000'},
      );
      final reportBytes = await PdfExportService.buildReportPdfBytes(
        title: 'Monthly Rent Collection',
        data: table,
      );
      expect(reportBytes.length, greaterThan(100));
      expect(utf8.decode(reportBytes.sublist(0, 5)), '%PDF-');
    });
  });
}

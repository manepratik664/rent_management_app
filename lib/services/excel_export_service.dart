import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:rent_management_app/features/reports/data/reports_repository.dart';

/// Pure-Dart Excel (.xlsx) workbook generator for all 16 reports.
abstract final class ExcelExportService {
  static Uint8List buildReportExcelBytes({
    required String sheetTitle,
    required ReportTableData data,
  }) {
    final excel = Excel.createExcel();
    final defaultSheet = excel.getDefaultSheet() ?? 'Sheet1';
    final safeName =
        sheetTitle.length > 30 ? sheetTitle.substring(0, 30) : sheetTitle;
    if (defaultSheet != safeName) {
      excel.rename(defaultSheet, safeName);
    }

    final sheet = excel[safeName];
    sheet.appendRow(data.columns.map((c) => TextCellValue(c)).toList());

    for (final row in data.rows) {
      sheet.appendRow(row.map((v) => TextCellValue(v)).toList());
    }

    if (data.summaryTotals.isNotEmpty) {
      sheet.appendRow(<CellValue?>[TextCellValue('')]);
      for (final entry in data.summaryTotals.entries) {
        sheet.appendRow(<CellValue?>[
          TextCellValue(entry.key),
          TextCellValue(entry.value),
        ]);
      }
    }

    final encoded = excel.encode();
    if (encoded == null) {
      return Uint8List(0);
    }
    return Uint8List.fromList(encoded);
  }
}

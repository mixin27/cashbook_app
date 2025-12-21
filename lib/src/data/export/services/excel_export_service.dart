import 'dart:io';

import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';

import '../../../config/constants/app_constants.dart';
import '../../../utils/date_formatter.dart';
import '../../transactions/models/transaction_model.dart';
import '../models/export_config.dart';

class ExcelExportService {
  Future<File> generateTransactionReport({
    required String bookName,
    required List<TransactionWithDetails> transactions,
    required ExportConfig config,
    required Map<String, double> summary,
  }) async {
    final excel = Excel.createExcel();
    final sheet = excel['Transactions'];

    // Set sheet name
    excel.rename('Sheet1', 'Transactions');

    int currentRow = 0;

    // Title
    _addTitle(sheet, currentRow, bookName);
    currentRow += 2;

    // Date Range & Filters
    if (config.startDate != null || config.endDate != null) {
      _addDateRange(sheet, currentRow, config);
      currentRow++;
    }
    currentRow++;

    // Summary
    if (config.includeSummary) {
      _addSummary(sheet, currentRow, summary);
      currentRow += 3;
    }

    // Headers
    _addHeaders(sheet, currentRow, config);
    currentRow++;

    // Data Rows
    for (final item in transactions) {
      _addDataRow(sheet, currentRow, item, config);
      currentRow++;
    }

    // Auto-size columns
    _autoSizeColumns(sheet, config);

    // Save to file
    final output = await getTemporaryDirectory();
    final file = File(
      '${output.path}/transaction_report_${DateTime.now().millisecondsSinceEpoch}.xlsx',
    );

    final bytes = excel.encode();
    if (bytes != null) {
      await file.writeAsBytes(bytes);
    }

    return file;
  }

  void _addTitle(Sheet sheet, int row, String bookName) {
    final cell = sheet.cell(
      CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row),
    );
    cell.value = TextCellValue('CashBook Report - $bookName');
    cell.cellStyle = CellStyle(bold: true, fontSize: 16);
  }

  void _addDateRange(Sheet sheet, int row, ExportConfig config) {
    String dateRange = '';
    if (config.startDate != null && config.endDate != null) {
      dateRange =
          'Period: ${DateFormatter.format(config.startDate!)} - ${DateFormatter.format(config.endDate!)}';
    } else if (config.startDate != null) {
      dateRange = 'From: ${DateFormatter.format(config.startDate!)}';
    } else if (config.endDate != null) {
      dateRange = 'Until: ${DateFormatter.format(config.endDate!)}';
    }

    final cell = sheet.cell(
      CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row),
    );
    cell.value = TextCellValue(dateRange);
  }

  void _addSummary(Sheet sheet, int row, Map<String, double> summary) {
    final totalIncome = summary['income'] ?? 0;
    final totalExpense = summary['expense'] ?? 0;
    final balance = summary['balance'] ?? 0;

    // Labels
    sheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row))
        .value = TextCellValue(
      'Total Income:',
    );
    sheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row + 1))
        .value = TextCellValue(
      'Total Expense:',
    );
    sheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row + 2))
        .value = TextCellValue(
      'Balance:',
    );

    // Values
    sheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row))
        .value = DoubleCellValue(
      totalIncome,
    );
    sheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row + 1))
        .value = DoubleCellValue(
      totalExpense,
    );
    sheet
        .cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row + 2))
        .value = DoubleCellValue(
      balance,
    );

    // Bold labels
    for (int i = 0; i < 3; i++) {
      sheet
          .cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row + i))
          .cellStyle = CellStyle(
        bold: true,
      );
    }
  }

  void _addHeaders(Sheet sheet, int row, ExportConfig config) {
    for (int i = 0; i < config.selectedFields.length; i++) {
      final field = config.selectedFields[i];
      final cell = sheet.cell(
        CellIndex.indexByColumnRow(columnIndex: i, rowIndex: row),
      );
      cell.value = TextCellValue(ExportFieldLabels.getLabel(field));
      cell.cellStyle = CellStyle(
        bold: true,
        backgroundColorHex: ExcelColor.fromHexString('#E0E0E0'),
      );
    }
  }

  void _addDataRow(
    Sheet sheet,
    int row,
    TransactionWithDetails item,
    ExportConfig config,
  ) {
    for (int i = 0; i < config.selectedFields.length; i++) {
      final field = config.selectedFields[i];
      final cell = sheet.cell(
        CellIndex.indexByColumnRow(columnIndex: i, rowIndex: row),
      );

      switch (field) {
        case 'date':
          cell.value = TextCellValue(
            DateFormatter.format(item.transaction.date),
          );
          break;
        case 'type':
          cell.value = TextCellValue(
            item.transaction.type == AppConstants.transactionTypeIncome
                ? 'Income'
                : 'Expense',
          );
          break;
        case 'amount':
          cell.value = DoubleCellValue(item.transaction.amount);
          break;
        case 'category':
          cell.value = TextCellValue(item.category.name);
          break;
        case 'paymentMode':
          cell.value = TextCellValue(item.paymentMode.name);
          break;
        case 'contact':
          cell.value = TextCellValue(item.contact?.name ?? '-');
          break;
        case 'description':
          cell.value = TextCellValue(item.transaction.description);
          break;
        case 'remarks':
          cell.value = TextCellValue(item.transaction.remarks ?? '-');
          break;
      }
    }
  }

  void _autoSizeColumns(Sheet sheet, ExportConfig config) {
    // Set column widths based on field type
    for (int i = 0; i < config.selectedFields.length; i++) {
      final field = config.selectedFields[i];
      double width = 15; // Default width

      switch (field) {
        case 'date':
          width = 12;
          break;
        case 'type':
          width = 10;
          break;
        case 'amount':
          width = 12;
          break;
        case 'description':
          width = 30;
          break;
        case 'remarks':
          width = 25;
          break;
        default:
          width = 15;
      }

      sheet.setColumnWidth(i, width);
    }
  }
}

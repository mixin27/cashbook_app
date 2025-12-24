import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../../config/constants/app_constants.dart';
import '../../../utils/date_formatter.dart';
import '../../transactions/models/transaction_model.dart';
import '../models/export_config.dart';

class PdfExportService {
  Future<File> generateTransactionReport({
    required String bookName,
    required List<TransactionWithDetails> transactions,
    required ExportConfig config,
    required Map<String, double> summary,
  }) async {
    final pdf = pw.Document();

    // Calculate totals
    final totalIncome = summary['income'] ?? 0;
    final totalExpense = summary['expense'] ?? 0;
    final balance = summary['balance'] ?? 0;

    // Add pages
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          // Header
          _buildHeader(bookName, config),
          pw.SizedBox(height: 20),

          // Summary Section
          if (config.includeSummary) ...[
            _buildSummary(totalIncome, totalExpense, balance),
            pw.SizedBox(height: 20),
          ],

          // Transactions Table
          _buildTransactionsTable(transactions, config),
        ],
        footer: (context) => _buildFooter(context),
      ),
    );

    // Save to file
    final output = await getTemporaryDirectory();
    final file = File(
      '${output.path}/transaction_report_${DateTime.now().millisecondsSinceEpoch}.pdf',
    );
    await file.writeAsBytes(await pdf.save());

    return file;
  }

  pw.Widget _buildHeader(String bookName, ExportConfig config) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'CashBook Report',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  bookName,
                  style: const pw.TextStyle(
                    fontSize: 16,
                    color: PdfColors.grey700,
                  ),
                ),
              ],
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  'Generated on',
                  style: const pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey600,
                  ),
                ),
                pw.Text(
                  DateFormatter.formatDateTime(DateTime.now()),
                  style: const pw.TextStyle(fontSize: 10),
                ),
              ],
            ),
          ],
        ),
        pw.SizedBox(height: 8),
        pw.Divider(thickness: 2),
        pw.SizedBox(height: 8),

        // Date Range
        if (config.startDate != null || config.endDate != null)
          pw.Text(
            _getDateRangeText(config),
            style: const pw.TextStyle(fontSize: 12),
          ),

        // Filters
        if (config.transactionType != null)
          pw.Text(
            'Type: ${config.transactionType == AppConstants.transactionTypeIncome ? "Income" : "Expense"}',
            style: const pw.TextStyle(fontSize: 12),
          ),
      ],
    );
  }

  pw.Widget _buildSummary(
    double totalIncome,
    double totalExpense,
    double balance,
  ) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(16),
      decoration: pw.BoxDecoration(
        color: PdfColors.grey100,
        borderRadius: pw.BorderRadius.circular(8),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
        children: [
          _buildSummaryItem('Total Income', totalIncome, PdfColors.green700),
          _buildSummaryItem('Total Expense', totalExpense, PdfColors.red700),
          _buildSummaryItem(
            'Balance',
            balance,
            balance >= 0 ? PdfColors.green700 : PdfColors.red700,
          ),
        ],
      ),
    );
  }

  pw.Widget _buildSummaryItem(String label, double amount, PdfColor color) {
    return pw.Column(
      children: [
        pw.Text(
          label,
          style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          amount.toStringAsFixed(2),
          style: pw.TextStyle(
            fontSize: 16,
            fontWeight: pw.FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  pw.Widget _buildTransactionsTable(
    List<TransactionWithDetails> transactions,
    ExportConfig config,
  ) {
    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300),
      columnWidths: _getColumnWidths(config),
      children: [
        // Header Row
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey200),
          children: _buildHeaderCells(config),
        ),

        // Data Rows
        ...transactions.map(
          (item) => pw.TableRow(children: _buildDataCells(item, config)),
        ),
      ],
    );
  }

  Map<int, pw.TableColumnWidth> _getColumnWidths(ExportConfig config) {
    final widths = <int, pw.TableColumnWidth>{};
    int index = 0;

    for (final field in config.selectedFields) {
      switch (field) {
        case 'date':
          widths[index] = const pw.FlexColumnWidth(1.5);
          break;
        case 'type':
          widths[index] = const pw.FlexColumnWidth(1);
          break;
        case 'amount':
          widths[index] = const pw.FlexColumnWidth(1.5);
          break;
        case 'description':
          widths[index] = const pw.FlexColumnWidth(2);
          break;
        default:
          widths[index] = const pw.FlexColumnWidth(1.5);
      }
      index++;
    }

    return widths;
  }

  List<pw.Widget> _buildHeaderCells(ExportConfig config) {
    return config.selectedFields.map((field) {
      return pw.Padding(
        padding: const pw.EdgeInsets.all(8),
        child: pw.Text(
          ExportFieldLabels.getLabel(field),
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
        ),
      );
    }).toList();
  }

  List<pw.Widget> _buildDataCells(
    TransactionWithDetails item,
    ExportConfig config,
  ) {
    return config.selectedFields.map((field) {
      String value = _getFieldValue(item, field);

      return pw.Padding(
        padding: const pw.EdgeInsets.all(8),
        child: pw.Text(value, style: const pw.TextStyle(fontSize: 9)),
      );
    }).toList();
  }

  String _getFieldValue(TransactionWithDetails item, String field) {
    switch (field) {
      case 'date':
        return DateFormatter.format(item.transaction.date);
      case 'type':
        return item.transaction.type == AppConstants.transactionTypeIncome
            ? 'Income'
            : 'Expense';
      case 'amount':
        return item.transaction.amount.toStringAsFixed(2);
      case 'category':
        return item.category.name;
      case 'paymentMode':
        return item.paymentMode.name;
      case 'contact':
        return item.contact?.name ?? '-';
      case 'description':
        return item.transaction.description;
      case 'remarks':
        return item.transaction.remarks ?? '-';
      default:
        return '-';
    }
  }

  pw.Widget _buildFooter(pw.Context context) {
    return pw.Container(
      alignment: pw.Alignment.centerRight,
      margin: const pw.EdgeInsets.only(top: 16),
      child: pw.Text(
        'Page ${context.pageNumber} of ${context.pagesCount}',
        style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
      ),
    );
  }

  String _getDateRangeText(ExportConfig config) {
    if (config.startDate != null && config.endDate != null) {
      return 'Period: ${DateFormatter.format(config.startDate!)} - ${DateFormatter.format(config.endDate!)}';
    } else if (config.startDate != null) {
      return 'From: ${DateFormatter.format(config.startDate!)}';
    } else if (config.endDate != null) {
      return 'Until: ${DateFormatter.format(config.endDate!)}';
    }
    return '';
  }

  // Share or save PDF
  Future<void> sharePdf(File file) async {
    await Printing.sharePdf(
      bytes: await file.readAsBytes(),
      filename: 'transaction_report.pdf',
    );
  }

  Future<void> printPdf(File file) async {
    await Printing.layoutPdf(onLayout: (format) async => file.readAsBytes());
  }
}

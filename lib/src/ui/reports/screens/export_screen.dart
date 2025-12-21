import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../config/constants/app_constants.dart';
import '../../../data/export/models/export_config.dart';
import '../../../data/export/services/excel_export_service.dart';
import '../../../data/export/services/pdf_export_service.dart';
import '../../../data/transactions/repositories/transactions_repository.dart';
import '../../../utils/date_formatter.dart';

class ExportScreen extends StatefulWidget {
  final String bookId;
  final String bookName;

  const ExportScreen({super.key, required this.bookId, required this.bookName});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  DateTime? _startDate;
  DateTime? _endDate;
  String? _selectedType;
  final List<String> _selectedFields = List.from(ExportConfig.defaultFields);
  bool _includeSummary = true;
  bool _isExporting = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Export Report')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Export Type Selection
            Text(
              'Export As',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _ExportTypeCard(
                    icon: Icons.picture_as_pdf,
                    label: 'PDF',
                    onTap: _isExporting ? null : () => _export(ExportType.pdf),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _ExportTypeCard(
                    icon: Icons.table_chart,
                    label: 'Excel',
                    onTap: _isExporting
                        ? null
                        : () => _export(ExportType.excel),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Date Range
            Text(
              'Date Range (Optional)',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildDateRangePicker(),
            const SizedBox(height: 24),

            // Transaction Type Filter
            Text(
              'Transaction Type',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _selectedType == null,
                  onSelected: (selected) {
                    setState(() => _selectedType = null);
                  },
                ),
                ChoiceChip(
                  label: const Text('Income'),
                  selected: _selectedType == AppConstants.transactionTypeIncome,
                  onSelected: (selected) {
                    setState(() {
                      _selectedType = selected
                          ? AppConstants.transactionTypeIncome
                          : null;
                    });
                  },
                ),
                ChoiceChip(
                  label: const Text('Expense'),
                  selected:
                      _selectedType == AppConstants.transactionTypeExpense,
                  onSelected: (selected) {
                    setState(() {
                      _selectedType = selected
                          ? AppConstants.transactionTypeExpense
                          : null;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Fields Selection
            Text(
              'Include Fields',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...ExportConfig.allFields.map((field) {
              return CheckboxListTile(
                title: Text(ExportFieldLabels.getLabel(field)),
                value: _selectedFields.contains(field),
                onChanged: (value) {
                  setState(() {
                    if (value == true) {
                      _selectedFields.add(field);
                    } else {
                      _selectedFields.remove(field);
                    }
                  });
                },
                dense: true,
                contentPadding: EdgeInsets.zero,
              );
            }),
            const SizedBox(height: 16),

            // Options
            SwitchListTile(
              title: const Text('Include Summary'),
              subtitle: const Text('Total income, expense, and balance'),
              value: _includeSummary,
              onChanged: (value) {
                setState(() => _includeSummary = value);
              },
              contentPadding: EdgeInsets.zero,
            ),

            if (_isExporting) ...[
              const SizedBox(height: 24),
              const Center(child: CircularProgressIndicator()),
              const SizedBox(height: 12),
              const Center(child: Text('Generating report...')),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDateRangePicker() {
    return Column(
      children: [
        InkWell(
          onTap: () => _selectDate(isStartDate: true),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Theme.of(context).colorScheme.outline),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _startDate != null
                        ? 'From: ${DateFormatter.format(_startDate!)}'
                        : 'Start Date',
                  ),
                ),
                if (_startDate != null)
                  IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(() => _startDate = null),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: () => _selectDate(isStartDate: false),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Theme.of(context).colorScheme.outline),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _endDate != null
                        ? 'To: ${DateFormatter.format(_endDate!)}'
                        : 'End Date',
                  ),
                ),
                if (_endDate != null)
                  IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(() => _endDate = null),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _selectDate({required bool isStartDate}) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate
          ? (_startDate ?? DateTime.now())
          : (_endDate ?? DateTime.now()),
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _export(ExportType type) async {
    if (_selectedFields.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one field')),
      );
      return;
    }

    setState(() => _isExporting = true);

    try {
      final repository = context.read<TransactionsRepository>();

      // Fetch transactions
      final transactions = await repository
          .filterTransactions(
            bookId: widget.bookId,
            type: _selectedType,
            startDate: _startDate,
            endDate: _endDate,
          )
          .first;

      if (transactions.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No transactions to export')),
          );
        }
        setState(() => _isExporting = false);
        return;
      }

      // Calculate summary
      double totalIncome = 0;
      double totalExpense = 0;
      for (var item in transactions) {
        if (item.transaction.type == AppConstants.transactionTypeIncome) {
          totalIncome += item.transaction.amount;
        } else {
          totalExpense += item.transaction.amount;
        }
      }

      final summary = {
        'income': totalIncome,
        'expense': totalExpense,
        'balance': totalIncome - totalExpense,
      };

      final config = ExportConfig(
        startDate: _startDate,
        endDate: _endDate,
        transactionType: _selectedType,
        selectedFields: _selectedFields,
        includeSummary: _includeSummary,
      );

      File file;
      if (type == ExportType.pdf) {
        final pdfService = PdfExportService();
        file = await pdfService.generateTransactionReport(
          bookName: widget.bookName,
          transactions: transactions,
          config: config,
          summary: summary,
        );
      } else {
        final excelService = ExcelExportService();
        file = await excelService.generateTransactionReport(
          bookName: widget.bookName,
          transactions: transactions,
          config: config,
          summary: summary,
        );
      }

      if (mounted) {
        // Share file
        await SharePlus.instance.share(
          ShareParams(
            files: [XFile(file.path)],
            subject: 'Transaction Report - ${widget.bookName}',
          ),
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '${type == ExportType.pdf ? "PDF" : "Excel"} exported successfully',
              ),
              action: SnackBarAction(
                label: 'Open',
                onPressed: () async {
                  // Open file
                  await SharePlus.instance.share(
                    ShareParams(files: [XFile(file.path)]),
                  );
                },
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Export failed: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }
}

class _ExportTypeCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _ExportTypeCard({required this.icon, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(
                icon,
                size: 48,
                color: onTap != null
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.3),
              ),
              const SizedBox(height: 12),
              Text(label, style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
        ),
      ),
    );
  }
}

enum ExportType { pdf, excel }

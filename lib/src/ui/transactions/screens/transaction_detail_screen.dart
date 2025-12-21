import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../config/constants/app_constants.dart';
import '../../../data/transactions/repositories/transactions_repository.dart';
import '../../../utils/date_formatter.dart';
import '../../core/theme/app_theme.dart';
import '../view_models/transaction_detial_view_model.dart';

class TransactionDetailScreen extends StatefulWidget {
  final String transactionId;

  const TransactionDetailScreen({super.key, required this.transactionId});

  @override
  State<TransactionDetailScreen> createState() =>
      _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen> {
  late TransactionDetailViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    final transactionsRepository = context.read<TransactionsRepository>();
    _viewModel = TransactionDetailViewModel(
      transactionsRepository: transactionsRepository,
      transactionId: widget.transactionId,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction Details'),
        actions: [
          IconButton(icon: const Icon(Icons.edit), onPressed: _editTransaction),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _deleteTransaction,
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          if (_viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (_viewModel.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 48,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _viewModel.errorMessage!,
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => _viewModel.refresh(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final transaction = _viewModel.transaction;
          if (transaction == null) {
            return const Center(child: Text('Transaction not found'));
          }

          final isIncome =
              transaction.transaction.type ==
              AppConstants.transactionTypeIncome;
          final color = isIncome ? AppTheme.incomeColor : AppTheme.expenseColor;

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Amount Header
                Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        color.withValues(alpha: 0.2),
                        color.withValues(alpha: 0.1),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        isIncome ? Icons.arrow_upward : Icons.arrow_downward,
                        size: 48,
                        color: color,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '${isIncome ? '+' : '-'}${transaction.transaction.amount.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.headlineLarge
                            ?.copyWith(
                              color: color,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isIncome ? 'Income' : 'Expense',
                        style: Theme.of(
                          context,
                        ).textTheme.titleMedium?.copyWith(color: color),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Transaction Details
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Description
                      _buildDetailCard(
                        icon: Icons.description,
                        title: 'Description',
                        content: transaction.transaction.description,
                      ),

                      // Date
                      _buildDetailCard(
                        icon: Icons.calendar_today,
                        title: 'Date',
                        content: DateFormatter.format(
                          transaction.transaction.date,
                        ),
                      ),

                      // Category
                      _buildDetailCard(
                        icon: Icons.category,
                        title: 'Category',
                        content: transaction.category.name,
                        emoji: transaction.category.icon,
                        color: Color(transaction.category.color),
                      ),

                      // Payment Mode
                      _buildDetailCard(
                        icon: Icons.payment,
                        title: 'Payment Mode',
                        content: transaction.paymentMode.name,
                        emoji: transaction.paymentMode.icon,
                      ),

                      // Contact (if available)
                      if (transaction.contact != null)
                        _buildDetailCard(
                          icon: Icons.person,
                          title: 'Contact',
                          content: transaction.contact!.name,
                          subtitle: transaction.contact!.phone,
                        ),

                      // Remarks (if available)
                      if (transaction.transaction.remarks != null &&
                          transaction.transaction.remarks!.isNotEmpty)
                        _buildDetailCard(
                          icon: Icons.note,
                          title: 'Remarks',
                          content: transaction.transaction.remarks!,
                        ),

                      const SizedBox(height: 8),

                      // Metadata
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Metadata',
                                style: Theme.of(context).textTheme.titleSmall
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurfaceVariant,
                                    ),
                              ),
                              const SizedBox(height: 12),
                              _buildMetadataRow(
                                'Created',
                                DateFormatter.formatDateTime(
                                  transaction.transaction.createdAt,
                                ),
                              ),
                              const SizedBox(height: 8),
                              _buildMetadataRow(
                                'Last Updated',
                                DateFormatter.formatDateTime(
                                  transaction.transaction.updatedAt,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDetailCard({
    required IconData icon,
    required String title,
    required String content,
    String? subtitle,
    String? emoji,
    Color? color,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: (color ?? Theme.of(context).colorScheme.primaryContainer)
                    .withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: emoji != null
                    ? Text(emoji, style: const TextStyle(fontSize: 24))
                    : Icon(
                        icon,
                        color: color ?? Theme.of(context).colorScheme.primary,
                      ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    content,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetadataRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        Text(value, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  void _editTransaction() {
    // Navigate to edit screen
    context.push('/transactions/${widget.transactionId}/edit');
  }

  Future<void> _deleteTransaction() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: const Text(
          'Are you sure you want to delete this transaction? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await _viewModel.deleteTransaction();
        if (mounted) {
          context.pop(); // Go back to list
          // The list will auto-update via stream
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to delete: $e'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      }
    }
  }
}

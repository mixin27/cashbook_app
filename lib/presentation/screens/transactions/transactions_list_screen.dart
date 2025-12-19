import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/transaction_filter.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/transactions_repository.dart';
import '../../widgets/transaction_filter_sheet.dart';
import 'transactions_list_view_model.dart';

class TransactionsListScreen extends StatefulWidget {
  final String bookId;

  const TransactionsListScreen({super.key, required this.bookId});

  @override
  State<TransactionsListScreen> createState() => _TransactionsListScreenState();
}

class _TransactionsListScreenState extends State<TransactionsListScreen> {
  late TransactionsListViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    final transactionsRepository = context.read<TransactionsRepository>();
    _viewModel = TransactionsListViewModel(
      transactionsRepository: transactionsRepository,
      bookId: widget.bookId,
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
        // title: const Text('Transactions'),
        actions: [
          ListenableBuilder(
            listenable: _viewModel,
            builder: (context, _) {
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.filter_list),
                    tooltip: 'Filter',
                    onPressed: _showFilterSheet,
                  ),
                  if (_viewModel.hasActiveFilters)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.error,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          '${_viewModel.activeFilterCount}',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onError,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          if (_viewModel.transactionsStream == null) {
            return const Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              // Active Filters Chip Bar
              if (_viewModel.hasActiveFilters) _buildActiveFiltersBar(),

              // Transactions List
              Expanded(
                child: StreamBuilder<List<TransactionWithDetails>>(
                  stream: _viewModel.transactionsStream,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline, size: 48),
                            const SizedBox(height: 16),
                            Text('Error: ${snapshot.error}'),
                          ],
                        ),
                      );
                    }

                    final transactions = snapshot.data ?? [];

                    if (transactions.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.receipt_long_outlined,
                              size: 64,
                              color: Theme.of(
                                context,
                              ).colorScheme.primary.withValues(alpha: 0.5),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _viewModel.hasActiveFilters
                                  ? 'No transactions match filters'
                                  : 'No transactions yet',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _viewModel.hasActiveFilters
                                  ? 'Try adjusting your filters'
                                  : 'Add your first transaction to get started',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            if (!_viewModel.hasActiveFilters) ...[
                              const SizedBox(height: 24),
                              ElevatedButton.icon(
                                onPressed: _navigateToAddTransaction,
                                icon: const Icon(Icons.add),
                                label: const Text('Add Transaction'),
                              ),
                            ],
                          ],
                        ),
                      );
                    }

                    final totals = _viewModel.calculateTotals(transactions);

                    return Column(
                      children: [
                        _buildSummaryCard(totals),
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: transactions.length,
                            itemBuilder: (context, index) {
                              final item = transactions[index];
                              return _TransactionCard(
                                transaction: item,
                                onTap: () => _navigateToTransactionDetail(item),
                                onDelete: () => _deleteTransaction(item),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAddTransaction,
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
    );
  }

  Widget _buildActiveFiltersBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  const Icon(Icons.filter_alt, size: 16),
                  const SizedBox(width: 8),
                  ..._buildFilterChips(),
                ],
              ),
            ),
          ),
          TextButton(
            onPressed: _viewModel.clearFilters,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildFilterChips() {
    final chips = <Widget>[];
    final filters = _viewModel.filters;

    if (filters.type != null) {
      chips.add(
        _buildChip(
          filters.type == AppConstants.transactionTypeIncome
              ? 'Income'
              : 'Expense',
          () => _viewModel.applyFilters(filters.copyWith(clearType: true)),
        ),
      );
    }

    if (filters.categoryId != null) {
      final categoryName = _viewModel.getCategoryName(filters.categoryId!);
      if (categoryName != null) {
        chips.add(
          _buildChip(
            categoryName,
            () =>
                _viewModel.applyFilters(filters.copyWith(clearCategory: true)),
          ),
        );
      }
    }

    if (filters.paymentModeId != null) {
      final modeName = _viewModel.getPaymentModeName(filters.paymentModeId!);
      if (modeName != null) {
        chips.add(
          _buildChip(
            modeName,
            () => _viewModel.applyFilters(
              filters.copyWith(clearPaymentMode: true),
            ),
          ),
        );
      }
    }

    if (filters.startDate != null || filters.endDate != null) {
      final dateText = filters.startDate != null && filters.endDate != null
          ? '${DateFormatter.format(filters.startDate!)} - ${DateFormatter.format(filters.endDate!)}'
          : filters.startDate != null
          ? 'From ${DateFormatter.format(filters.startDate!)}'
          : 'To ${DateFormatter.format(filters.endDate!)}';
      chips.add(
        _buildChip(
          dateText,
          () => _viewModel.applyFilters(filters.copyWith(clearDateRange: true)),
        ),
      );
    }

    return chips;
  }

  Widget _buildChip(String label, VoidCallback onDeleted) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Chip(
        label: Text(label),
        onDeleted: onDeleted,
        deleteIcon: const Icon(Icons.close, size: 16),
      ),
    );
  }

  Widget _buildSummaryCard(Map<String, double> totals) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: _buildTotalItem(
                'Income',
                totals['income']!,
                AppTheme.incomeColor,
                Icons.arrow_upward,
              ),
            ),
            Container(
              width: 1,
              height: 40,
              color: Theme.of(context).dividerColor,
            ),
            Expanded(
              child: _buildTotalItem(
                'Expense',
                totals['expense']!,
                AppTheme.expenseColor,
                Icons.arrow_downward,
              ),
            ),
            Container(
              width: 1,
              height: 40,
              color: Theme.of(context).dividerColor,
            ),
            Expanded(
              child: _buildTotalItem(
                'Balance',
                totals['balance']!,
                totals['balance']! >= 0
                    ? AppTheme.incomeColor
                    : AppTheme.expenseColor,
                totals['balance']! >= 0
                    ? Icons.trending_up
                    : Icons.trending_down,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalItem(
    String label,
    double amount,
    Color color,
    IconData icon,
  ) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          amount.toStringAsFixed(2),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  void _navigateToAddTransaction() {
    context.push('/book/${widget.bookId}/transactions/add');
  }

  void _navigateToTransactionDetail(TransactionWithDetails item) {
    context.push('/book/${widget.bookId}/transactions/${item.transaction.id}');
  }

  Future<void> _deleteTransaction(TransactionWithDetails item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Transaction'),
        content: Text(
          'Are you sure you want to delete this ${item.transaction.type}?',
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
        await _viewModel.deleteTransaction(item.transaction.id);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Transaction deleted')));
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

  Future<void> _showFilterSheet() async {
    final result = await showModalBottomSheet<TransactionFilters>(
      context: context,
      isScrollControlled: true,
      builder: (context) => TransactionFilterSheet(
        currentFilters: _viewModel.filters,
        categories: _viewModel.allCategories,
        paymentModes: _viewModel.allPaymentModes,
      ),
    );

    if (result != null) {
      _viewModel.applyFilters(result);
    }
  }
}

// Transaction Card Widget (same as before)
class _TransactionCard extends StatelessWidget {
  final TransactionWithDetails transaction;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _TransactionCard({
    required this.transaction,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome =
        transaction.transaction.type == AppConstants.transactionTypeIncome;
    final color = isIncome ? AppTheme.incomeColor : AppTheme.expenseColor;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Color(
                    transaction.category.color,
                  ).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    transaction.category.icon,
                    style: const TextStyle(fontSize: 24),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.transaction.description,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          transaction.category.name,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),

                        // const Text(' • '),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      spacing: 2,
                      children: [
                        Text(
                          transaction.paymentMode.icon,
                          style: const TextStyle(fontSize: 12),
                        ),
                        Text(
                          ' ${transaction.paymentMode.name}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      DateFormatter.formatRelative(
                        transaction.transaction.date,
                      ),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${isIncome ? '+' : '-'}${transaction.transaction.amount.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, size: 20),
                    onSelected: (value) {
                      if (value == 'delete') {
                        onDelete();
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete, size: 20),
                            SizedBox(width: 12),
                            Text('Delete'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

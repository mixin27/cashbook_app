import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../config/constants/app_constants.dart';
import '../../../data/search/repositories/search_repository.dart';
import '../../../data/transactions/models/transaction_model.dart';
import '../../../data/transactions/repositories/transactions_repository.dart';
import '../../../domain/models/transaction/transaction_filter.dart';
import '../../core/ui/transaction/transaction_cards.dart';
import '../../core/ui/transaction/transaction_filter_bottom_sheet.dart';
import '../view_models/transactions_list_view_model.dart';
import '../../core/theme/app_theme.dart';

class TransactionsListScreen extends StatelessWidget {
  final String bookId;

  const TransactionsListScreen({super.key, required this.bookId});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => TransactionsListViewModel(
            repository: context.read<TransactionsRepository>(),
            searchRepository: context.read<SearchRepository>(),
            bookId: bookId,
          ),
        ),
      ],
      child: const _TransactionsListView(),
    );
  }
}

class _TransactionsListView extends StatefulWidget {
  const _TransactionsListView();

  @override
  State<_TransactionsListView> createState() => _TransactionsListViewState();
}

class _TransactionsListViewState extends State<_TransactionsListView> {
  final _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TransactionsListViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      body: Column(
        children: [
          // Search and filter bar
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Search field
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search transactions...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _isSearching
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                viewModel.clearSearch();
                                setState(() {
                                  _isSearching = false;
                                });
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _isSearching = value.isNotEmpty;
                      });
                      viewModel.setSearchQuery(value);
                    },
                  ),
                ),
                const SizedBox(width: 8),

                // Filter button
                Badge(
                  label: Text('${viewModel.filters.activeFilterCount}'),
                  isLabelVisible: viewModel.filters.hasActiveFilters,
                  child: IconButton.filledTonal(
                    icon: const Icon(Icons.filter_list),
                    onPressed: () => _showFilterSheet(context),
                  ),
                ),
              ],
            ),
          ),

          // Active filters chips
          if (viewModel.filters.hasActiveFilters)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    if (viewModel.filters.type != null)
                      _FilterChip(
                        label:
                            viewModel.filters.type ==
                                AppConstants.transactionTypeIncome
                            ? 'Income'
                            : 'Expense',
                        onDeleted: () {
                          viewModel.setFilters(
                            viewModel.filters.copyWith(clearType: true),
                          );
                        },
                      ),
                    if (viewModel.filters.categoryIds?.isNotEmpty == true)
                      _FilterChip(
                        label:
                            '${viewModel.filters.categoryIds!.length} Categories',
                        onDeleted: () {
                          viewModel.setFilters(
                            viewModel.filters.copyWith(clearCategories: true),
                          );
                        },
                      ),
                    if (viewModel.filters.paymentModeIds?.isNotEmpty == true)
                      _FilterChip(
                        label:
                            '${viewModel.filters.paymentModeIds!.length} Payment Modes',
                        onDeleted: () {
                          viewModel.setFilters(
                            viewModel.filters.copyWith(clearPaymentModes: true),
                          );
                        },
                      ),
                    if (viewModel.filters.contactIds?.isNotEmpty == true)
                      _FilterChip(
                        label:
                            '${viewModel.filters.contactIds!.length} Contacts',
                        onDeleted: () {
                          viewModel.setFilters(
                            viewModel.filters.copyWith(clearContacts: true),
                          );
                        },
                      ),
                    if (viewModel.filters.startDate != null ||
                        viewModel.filters.endDate != null)
                      _FilterChip(
                        label: 'Date Range',
                        onDeleted: () {
                          viewModel.setFilters(
                            viewModel.filters.copyWith(clearDateRange: true),
                          );
                        },
                      ),
                    if (viewModel.filters.minAmount != null ||
                        viewModel.filters.maxAmount != null)
                      _FilterChip(
                        label: 'Amount Range',
                        onDeleted: () {
                          viewModel.setFilters(
                            viewModel.filters.copyWith(clearAmountRange: true),
                          );
                        },
                      ),
                    TextButton.icon(
                      icon: const Icon(Icons.clear_all, size: 18),
                      label: const Text('Clear All'),
                      onPressed: () => viewModel.clearFilters(),
                    ),
                  ],
                ),
              ),
            ),

          // Transactions list
          Expanded(
            child: StreamBuilder<List<TransactionWithDetails>>(
              stream: viewModel.watchTransactions(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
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
                          _isSearching || viewModel.filters.hasActiveFilters
                              ? Icons.search_off
                              : Icons.receipt_long_outlined,
                          size: 64,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _isSearching || viewModel.filters.hasActiveFilters
                              ? 'No transactions found'
                              : 'No transactions yet',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _isSearching || viewModel.filters.hasActiveFilters
                              ? 'Try adjusting your filters'
                              : 'Tap + to add a transaction',
                          style: TextStyle(
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: [
                    // Summary card
                    FutureBuilder<Map<String, double>>(
                      future: viewModel.calculateSummary(transactions),
                      builder: (context, summarySnapshot) {
                        if (!summarySnapshot.hasData) {
                          return const SizedBox.shrink();
                        }

                        final summary = summarySnapshot.data!;
                        return Container(
                          margin: const EdgeInsets.all(16),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _SummaryItem(
                                label: 'Income',
                                amount: summary['income']!,
                                color: AppTheme.incomeColor,
                              ),
                              Container(
                                width: 1,
                                height: 40,
                                color: Theme.of(
                                  context,
                                ).colorScheme.surfaceContainerHighest,
                              ),
                              _SummaryItem(
                                label: 'Expense',
                                amount: summary['expense']!,
                                color: AppTheme.expenseColor,
                              ),
                              Container(
                                width: 1,
                                height: 40,
                                color: Theme.of(
                                  context,
                                ).colorScheme.surfaceContainerHighest,
                              ),
                              _SummaryItem(
                                label: 'Balance',
                                amount: summary['balance']!,
                                color: summary['balance']! >= 0
                                    ? AppTheme.incomeColor
                                    : AppTheme.expenseColor,
                              ),
                            ],
                          ),
                        );
                      },
                    ),

                    // Transaction count
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Text(
                            '${transactions.length} transactions',
                            style: TextStyle(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                              fontSize: 14,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            _getSortLabel(viewModel.filters.sortBy),
                            style: TextStyle(
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                              fontSize: 14,
                            ),
                          ),
                          Icon(
                            viewModel.filters.sortOrder == SortOrder.descending
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                            size: 16,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Transactions list
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: transactions.length,
                        itemBuilder: (context, index) {
                          final transaction = transactions[index];
                          return TransactionCardTwoLine(
                            transaction: transaction,
                            bookId: viewModel.bookId,
                            onTap: () {
                              context.pushNamed(
                                'transaction-detail',
                                pathParameters: {
                                  'bookId': viewModel.bookId,
                                  'transactionId': transaction.transaction.id,
                                },
                              );
                            },
                          );
                          // return _TransactionCard(
                          //   transaction: transaction,
                          //   bookId: viewModel.bookId,
                          //   searchQuery: viewModel.searchQuery,
                          // );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddTransactionOptions(context, viewModel.bookId);
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  String _getSortLabel(TransactionSortBy sortBy) {
    switch (sortBy) {
      case TransactionSortBy.date:
        return 'By Date';
      case TransactionSortBy.amount:
        return 'By Amount';
      case TransactionSortBy.description:
        return 'By Description';
      case TransactionSortBy.category:
        return 'By Category';
    }
  }

  void _showAddTransactionOptions(BuildContext context, String bookId) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppTheme.incomeColor,
                child: Icon(Icons.add, color: Colors.white),
              ),
              title: const Text('Add Income'),
              onTap: () {
                context.pop();
                context.pushNamed(
                  'transaction-add',
                  pathParameters: {'bookId': bookId},
                  queryParameters: {'type': AppConstants.transactionTypeIncome},
                );
              },
            ),
            ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppTheme.expenseColor,
                child: Icon(Icons.remove, color: Colors.white),
              ),
              title: const Text('Add Expense'),
              onTap: () {
                context.pop();
                context.pushNamed(
                  'transaction-add',
                  pathParameters: {'bookId': bookId},
                  queryParameters: {
                    'type': AppConstants.transactionTypeExpense,
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showFilterSheet(BuildContext context) async {
    final viewModel = context.read<TransactionsListViewModel>();

    final result = await showModalBottomSheet<AdvancedTransactionFilters>(
      context: context,
      isScrollControlled: true,
      builder: (context) => TransactionFilterBottomSheet(
        bookId: viewModel.bookId,
        currentFilters: viewModel.filters,
      ),
    );

    if (result != null) {
      viewModel.setFilters(result);
    }
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final VoidCallback onDeleted;

  const _FilterChip({required this.label, required this.onDeleted});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Chip(
        label: Text(label),
        deleteIcon: const Icon(Icons.close, size: 18),
        onDeleted: onDeleted,
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;

  const _SummaryItem({
    required this.label,
    required this.amount,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 4),
        Text(
          amount.toStringAsFixed(2),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}

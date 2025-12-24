import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../data/books/repositories/book_repository.dart';
import '../../../data/transactions/models/transaction_model.dart';
import '../../core/ui/transaction/transaction_cards.dart';
import '../view_models/book_dashboard_view_model.dart';
import '../widgets/category_pie_chart.dart';
import '../widgets/date_range_selector.dart';
import '../widgets/quick_actions.dart';
import '../widgets/transaction_chart.dart';
import '../../core/theme/app_theme.dart';

class BookDashboardScreen extends StatelessWidget {
  final String bookId;
  final String bookName;

  const BookDashboardScreen({
    super.key,
    required this.bookId,
    required this.bookName,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => BookDashboardViewModel(
        booksRepository: context.read(),
        transactionsRepository: context.read(),
        // categoriesRepository: context.read<CategoriesRepository>(),
        bookId: bookId,
        bookName: bookName,
      ),
      child: const _DashboardView(),
    );
  }
}

class _DashboardView extends StatelessWidget {
  const _DashboardView();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<BookDashboardViewModel>();

    if (viewModel.isLoading) {
      return Scaffold(body: const Center(child: CircularProgressIndicator()));
    }

    if (viewModel.error != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 48,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(viewModel.error!),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => viewModel.refresh(),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(viewModel.bookName),
        actions: [
          IconButton(
            onPressed: () {
              context.push('/books/${viewModel.bookId}/search');
            },
            icon: const Icon(Icons.search_outlined),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => viewModel.loadDataCommand.execute(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Date range selector
            DateRangeSelector(
              selectedRange: viewModel.selectedRange,
              onRangeChanged: viewModel.changeRange,
            ),
            const SizedBox(height: 16),

            // Summary cards
            _SummaryCards(stats: viewModel.stats),
            const SizedBox(height: 24),

            // Line chart
            TransactionChart(
              dailyTransactions: viewModel.last7Days,
              range: viewModel.selectedRange,
            ),
            const SizedBox(height: 24),

            // Quick actions
            QuickActions(
              bookId: viewModel.bookId,
              bookName: viewModel.bookName,
            ),
            const SizedBox(height: 24),

            // Category breakdown
            if (viewModel.categoryExpenses.isNotEmpty)
              CategoryPieChart(
                title: 'Expense by Category',
                categoryData: viewModel.categoryExpenses,
                isExpense: true,
              ),
            const SizedBox(height: 24),

            if (viewModel.categoryIncome.isNotEmpty)
              CategoryPieChart(
                title: 'Income by Category',
                categoryData: viewModel.categoryIncome,
                isExpense: false,
              ),
            const SizedBox(height: 24),

            // Recent transactions
            _RecentTransactions(
              transactions: viewModel.recentTransactions,
              bookId: viewModel.bookId,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCards extends StatelessWidget {
  final BookStats? stats;

  const _SummaryCards({required this.stats});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                title: 'Income',
                amount: stats?.totalIncome ?? 0,
                icon: Icons.arrow_downward,
                color: AppTheme.incomeColor,
                count: stats?.incomeCount ?? 0,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SummaryCard(
                title: 'Expense',
                amount: stats?.totalExpense ?? 0,
                icon: Icons.arrow_upward,
                color: AppTheme.expenseColor,
                count: stats?.expenseCount ?? 0,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Balance',
                      style: TextStyle(
                        fontSize: 14,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${stats?.totalTransactions ?? 0} transactions',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                Text(
                  (stats?.balance ?? 0).toStringAsFixed(2),
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: (stats?.balance ?? 0) >= 0
                        ? AppTheme.incomeColor
                        : AppTheme.expenseColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final double amount;
  final IconData icon;
  final Color color;
  final int count;

  const _SummaryCard({
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: color.withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              amount.toStringAsFixed(2),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '$count entries',
              style: TextStyle(
                fontSize: 11,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentTransactions extends StatelessWidget {
  final List<TransactionWithDetails> transactions;
  final String bookId;

  const _RecentTransactions({required this.transactions, required this.bookId});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Transactions',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                TextButton(
                  onPressed: () {
                    context.push('/books/$bookId/transactions');
                  },
                  child: const Text('View All'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          if (transactions.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 48,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 8),
                    const Text('No transactions yet'),
                  ],
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: transactions.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = transactions[index];
                return TransactionCardMaterial3(
                  transaction: item,
                  bookId: bookId,
                  onTap: () {
                    context.pushNamed(
                      'transaction-detail',
                      pathParameters: {
                        'bookId': item.transaction.bookId,
                        'transactionId': item.transaction.id,
                      },
                    );
                  },
                );
              },
            ),
        ],
      ),
    );
  }
}

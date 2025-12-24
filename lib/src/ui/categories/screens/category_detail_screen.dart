import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../config/constants/app_constants.dart';
import '../../../data/categories/repositories/category_repository.dart';
import '../../../utils/command.dart';
import '../../../utils/date_formatter.dart';
import '../view_models/category_detail_view_model.dart';
import '../../core/theme/app_theme.dart';

class CategoryDetailScreen extends StatefulWidget {
  final String categoryId;

  const CategoryDetailScreen({super.key, required this.categoryId});

  @override
  State<CategoryDetailScreen> createState() => _CategoryDetailScreenState();
}

class _CategoryDetailScreenState extends State<CategoryDetailScreen> {
  late CategoryDetailViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    final categoriesRepository = context.read<CategoriesRepository>();
    _viewModel = CategoryDetailViewModel(
      repository: categoriesRepository,
      categoryId: widget.categoryId,
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CommandListener(
      command: _viewModel.deleteCategoryCommand,
      onSuccess: (_) {
        if (mounted) {
          context.pop();
        }
      },
      onError: (error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete: $error'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Category Details'),
          actions: [
            ListenableBuilder(
              listenable: _viewModel,
              builder: (context, _) {
                if (_viewModel.category != null &&
                    !_viewModel.category!.isDefault) {
                  return IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: _editCategory,
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            ListenableBuilder(
              listenable: _viewModel,
              builder: (context, _) {
                if (_viewModel.category != null &&
                    !_viewModel.category!.isDefault) {
                  return IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: _deleteCategory,
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
        body: ListenableBuilder(
          listenable: _viewModel.loadCategoryCommand,
          builder: (context, _) {
            if (_viewModel.loadCategoryCommand.running) {
              return const Center(child: CircularProgressIndicator());
            }

            if (_viewModel.loadCategoryCommand.error) {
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
                      'Failed to load category',
                      style: Theme.of(context).textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => _viewModel.loadCategoryCommand.execute(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            final category = _viewModel.category;
            if (category == null) {
              return const Center(child: Text('Category not found'));
            }

            final isIncome =
                category.type == AppConstants.transactionTypeIncome;
            final categoryColor = Color(category.color);

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Category Header
                  Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          categoryColor.withValues(alpha: 0.2),
                          categoryColor.withValues(alpha: 0.1),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: categoryColor.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              category.icon,
                              style: const TextStyle(fontSize: 40),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          category.name,
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isIncome ? 'Income Category' : 'Expense Category',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(color: categoryColor),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Statistics
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            title: 'Transactions',
                            value: _viewModel.transactionCount.toString(),
                            icon: Icons.receipt_long,
                            color: categoryColor,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _StatCard(
                            title: 'Total Amount',
                            value: _viewModel.totalAmount.toStringAsFixed(2),
                            icon: Icons.attach_money,
                            color: categoryColor,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Transactions List
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Transactions',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        if (_viewModel.transactions.isNotEmpty)
                          TextButton(
                            onPressed: () {
                              // Navigate to filtered transactions list
                              context.push(
                                '/books/${category.bookId}/transactions',
                              );
                            },
                            child: const Text('View All'),
                          ),
                      ],
                    ),
                  ),

                  if (_viewModel.transactions.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(32),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.receipt_long_outlined,
                              size: 64,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No transactions yet',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Transactions using this category will appear here',
                              style: TextStyle(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _viewModel.transactions.length > 10
                          ? 10
                          : _viewModel.transactions.length,
                      itemBuilder: (context, index) {
                        final item = _viewModel.transactions[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor:
                                  item.transaction.type ==
                                      AppConstants.transactionTypeIncome
                                  ? AppTheme.incomeColor.withValues(alpha: 0.2)
                                  : AppTheme.expenseColor.withValues(
                                      alpha: 0.2,
                                    ),
                              child: Text(
                                item.category.icon,
                                style: const TextStyle(fontSize: 20),
                              ),
                            ),
                            title: Text(item.transaction.description),
                            subtitle: Text(
                              '${item.paymentMode.name} • ${DateFormatter.format(item.transaction.date)}',
                            ),
                            trailing: Text(
                              item.transaction.amount.toStringAsFixed(2),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color:
                                    item.transaction.type ==
                                        AppConstants.transactionTypeIncome
                                    ? AppTheme.incomeColor
                                    : AppTheme.expenseColor,
                              ),
                            ),
                            onTap: () {
                              context.pushNamed(
                                'transaction-detail',
                                pathParameters: {
                                  'bookId': item.transaction.bookId,
                                  'transactionId': item.transaction.id,
                                },
                              );
                            },
                          ),
                        );
                      },
                    ),

                  if (_viewModel.transactions.length > 10)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: TextButton(
                          onPressed: () {
                            context.push(
                              '/books/${category.bookId}/transactions',
                            );
                          },
                          child: Text(
                            'View all ${_viewModel.transactions.length} transactions',
                          ),
                        ),
                      ),
                    ),

                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _editCategory() async {
    final category = _viewModel.category;
    if (category != null) {
      await context.push(
        '/books/${category.bookId}/categories/${category.id}/edit',
      );
      // Reload category data after returning from edit
      if (mounted) {
        _viewModel.loadCategoryCommand.execute();
      }
    }
  }

  Future<void> _deleteCategory() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Category'),
        content: const Text(
          'Are you sure you want to delete this category? This action cannot be undone.',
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

    if (confirmed == true) {
      _viewModel.deleteCategoryCommand.execute();
    }
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: color),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

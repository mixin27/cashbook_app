import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../config/constants/app_constants.dart';
import '../../../data/categories/models/category_model.dart';
import '../../../data/categories/repositories/category_repository.dart';
import '../../../utils/result.dart' as res;
import '../view_models/categories_list_view_model.dart';

class CategoriesListScreen extends StatefulWidget {
  final String bookId;

  const CategoriesListScreen({super.key, required this.bookId});

  @override
  State<CategoriesListScreen> createState() => _CategoriesListScreenState();
}

class _CategoriesListScreenState extends State<CategoriesListScreen> {
  late CategoriesListViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    final categoriesRepository = context.read<CategoriesRepository>();
    _viewModel = CategoriesListViewModel(
      categoriesRepository: categoriesRepository,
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
      appBar: AppBar(title: const Text('Categories')),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          return Column(
            children: [
              // Type Selector
              _buildTypeSelector(),

              // Categories List
              Expanded(
                child: _viewModel.currentCategories.isEmpty
                    ? _buildEmptyState()
                    : _buildCategoriesList(),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAddCategory,
        icon: const Icon(Icons.add),
        label: const Text('Add Category'),
      ),
    );
  }

  Widget _buildTypeSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: SegmentedButton<String>(
        segments: const [
          ButtonSegment(
            value: AppConstants.transactionTypeIncome,
            label: Text('Income'),
            icon: Icon(Icons.arrow_upward),
          ),
          ButtonSegment(
            value: AppConstants.transactionTypeExpense,
            label: Text('Expense'),
            icon: Icon(Icons.arrow_downward),
          ),
        ],
        selected: {_viewModel.selectedType},
        onSelectionChanged: (Set<String> newSelection) {
          _viewModel.setSelectedType(newSelection.first);
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.category_outlined,
            size: 64,
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No categories yet',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Add your first ${_viewModel.selectedType} category',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _navigateToAddCategory,
            icon: const Icon(Icons.add),
            label: const Text('Add Category'),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _viewModel.currentCategories.length,
      itemBuilder: (context, index) {
        final category = _viewModel.currentCategories[index];
        return _CategoryCard(
          category: category,
          onTap: () => _navigateToEditCategory(category),
          onDelete: () => _deleteCategory(category),
        );
      },
    );
  }

  void _navigateToAddCategory() {
    context.push(
      '/books/${widget.bookId}/categories/add?type=${_viewModel.selectedType}',
    );
  }

  void _navigateToEditCategory(CategoryModel category) {
    // context.push('/books/${widget.bookId}/categories/${category.id}/edit');
    context.push('/books/${category.bookId}/categories/${category.id}');
  }

  Future<void> _deleteCategory(CategoryModel category) async {
    if (category.isDefault) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot delete default categories')),
      );
      return;
    }

    // Get stats first
    final statsResult = await _viewModel.getCategoryStats(category.id);

    // Check if we got stats successfully
    if (statsResult case res.Ok(value: final stats)) {
      if (stats.transactionCount > 0) {
        if (!mounted) return;

        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Cannot Delete'),
            content: Text(
              'This category is used in ${stats.transactionCount} transaction(s). '
              'Please delete or reassign those transactions first.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        );
        return;
      }
    } else if (statsResult case res.Error(error: final error)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to check category usage: $error'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      // ignore: use_build_context_synchronously
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text('Are you sure you want to delete "${category.name}"?'),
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
      await _viewModel.deleteCategoryCommand.execute(category.id);

      if (!mounted) return;

      if (_viewModel.deleteCategoryCommand.completed) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('${category.name} deleted')));
      } else if (_viewModel.deleteCategoryCommand.result case res.Error(
        error: final error,
      )) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete category: $error'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }
}

class _CategoryCard extends StatelessWidget {
  final CategoryModel category;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _CategoryCard({
    required this.category,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Category Icon with Color
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Color(category.color).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    category.icon,
                    style: const TextStyle(fontSize: 28),
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Category Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            category.name,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ),
                        if (category.isDefault)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'Default',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onPrimaryContainer,
                                  ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: Color(category.color),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          category.type == AppConstants.transactionTypeIncome
                              ? 'Income'
                              : 'Expense',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Actions
              if (!category.isDefault)
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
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
                )
              else
                const SizedBox(width: 48), // Spacing for alignment
            ],
          ),
        ),
      ),
    );
  }
}

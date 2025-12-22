import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../config/constants/app_constants.dart';
import '../../../config/constants/category_icons_colors.dart';
import '../../../data/categories/repositories/category_repository.dart';
import '../../../utils/result.dart' as res;
import '../view_models/edit_category_view_model.dart';

class EditCategoryScreen extends StatelessWidget {
  final String categoryId;

  const EditCategoryScreen({super.key, required this.categoryId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => EditCategoryViewModel(
        categoriesRepository: context.read<CategoriesRepository>(),
        bookId: '', // Will be loaded from category
        categoryId: categoryId,
      )..loadCategoryCommand.execute(),
      child: const _EditCategoryScreenContent(),
    );
  }
}

class _EditCategoryScreenContent extends StatefulWidget {
  const _EditCategoryScreenContent();

  @override
  State<_EditCategoryScreenContent> createState() =>
      _EditCategoryScreenContentState();
}

class _EditCategoryScreenContentState
    extends State<_EditCategoryScreenContent> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  EditCategoryViewModel? _viewModel;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Store ViewModel reference for safe disposal
    if (_viewModel == null) {
      _viewModel = context.read<EditCategoryViewModel>();
      _viewModel!.addListener(_onViewModelChanged);

      // Set initial value if already loaded
      if (_viewModel!.name.isNotEmpty) {
        _nameController.text = _viewModel!.name;
      }
    }
  }

  void _onViewModelChanged() {
    if (!mounted || _viewModel == null) return;

    // Update controller when category data is loaded
    if (_viewModel!.name.isNotEmpty &&
        _nameController.text != _viewModel!.name) {
      _nameController.text = _viewModel!.name;
    }
  }

  @override
  void dispose() {
    _viewModel?.removeListener(_onViewModelChanged);
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<EditCategoryViewModel>();

    if (viewModel.loadCategoryCommand.running) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (viewModel.loadCategoryCommand.error) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Category')),
        body: Center(child: Text('Error loading category')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Category')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Preview
              Center(
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: Color(viewModel.color).withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      viewModel.icon,
                      style: const TextStyle(fontSize: 50),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Name Field
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Category Name *',
                  hintText: 'e.g., Groceries',
                  prefixIcon: Icon(Icons.label),
                ),
                textCapitalization: TextCapitalization.words,
                onChanged: viewModel.setName,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a category name';
                  }
                  if (value.trim().length < 2) {
                    return 'Name must be at least 2 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Type Selector
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Type',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 12),
                      SegmentedButton<String>(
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
                        selected: {viewModel.type},
                        // Disabled for editing if logic requires it, but usually editable?
                        // If standard allows changing type, allow it.
                        onSelectionChanged: (Set<String> newSelection) {
                          viewModel.setType(newSelection.first);
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Icon Selector
              Card(
                child: InkWell(
                  onTap: () => _selectIcon(context, viewModel),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.emoji_emotions),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Icon',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Tap to select',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          viewModel.icon,
                          style: const TextStyle(fontSize: 32),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Color Selector
              Card(
                child: InkWell(
                  onTap: () => _selectColor(context, viewModel),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.palette),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Color',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Tap to select',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Color(viewModel.color),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Theme.of(context).colorScheme.outline,
                              width: 2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Save Button
              ListenableBuilder(
                listenable: viewModel.saveCategoryCommand,
                builder: (context, _) {
                  return ElevatedButton(
                    onPressed: viewModel.saveCategoryCommand.running
                        ? null
                        : () => _saveCategory(context, viewModel),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: viewModel.saveCategoryCommand.running
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Update Category'),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectIcon(
    BuildContext context,
    EditCategoryViewModel viewModel,
  ) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('Select Icon', style: Theme.of(context).textTheme.titleLarge),
            const Divider(),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 6,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemCount: CategoryIconsColors.icons.length,
                itemBuilder: (context, index) {
                  final icon = CategoryIconsColors.icons[index];
                  return InkWell(
                    onTap: () => Navigator.pop(context, icon),
                    child: Container(
                      decoration: BoxDecoration(
                        color: viewModel.icon == icon
                            ? Theme.of(context).colorScheme.primaryContainer
                            : null,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(icon, style: const TextStyle(fontSize: 32)),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );

    if (selected != null) {
      viewModel.setIcon(selected);
    }
  }

  Future<void> _selectColor(
    BuildContext context,
    EditCategoryViewModel viewModel,
  ) async {
    final selected = await showModalBottomSheet<Color>(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Select Color', style: Theme.of(context).textTheme.titleLarge),
            const Divider(),
            GridView.builder(
              shrinkWrap: true,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 6,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: CategoryIconsColors.colors.length,
              itemBuilder: (context, index) {
                final color = CategoryIconsColors.colors[index];
                return InkWell(
                  onTap: () => Navigator.pop(context, color),
                  child: Container(
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Color(viewModel.color) == color
                            ? Colors.white
                            : Colors.transparent,
                        width: 3,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );

    if (selected != null) {
      viewModel.setColor(selected.toARGB32());
    }
  }

  Future<void> _saveCategory(
    BuildContext context,
    EditCategoryViewModel viewModel,
  ) async {
    if (!_formKey.currentState!.validate()) return;

    await viewModel.saveCategoryCommand.execute();

    if (!context.mounted) return;

    if (viewModel.saveCategoryCommand.completed) {
      Navigator.pop(context, true);
    } else if (viewModel.saveCategoryCommand.result case res.Error(
      error: final error,
    )) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to save: $error'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    }
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../config/constants/app_constants.dart';
import '../../../data/transactions/repositories/transactions_repository.dart';
import '../../core/theme/app_theme.dart';
import '../view_models/add_transaction_view_model.dart';

class AddTransactionScreen extends StatefulWidget {
  final String bookId;
  final String? transactionType;

  const AddTransactionScreen({
    super.key,
    required this.bookId,
    this.transactionType,
  });

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  late AddTransactionViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    final transactionsRepository = context.read<TransactionsRepository>();
    _viewModel = AddTransactionViewModel(
      transactionsRepository: transactionsRepository,
      bookId: widget.bookId,
      initialType: widget.transactionType,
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
      appBar: AppBar(title: const Text('Add Transaction')),
      body: ListenableBuilder(
        listenable: _viewModel,
        builder: (context, _) {
          if (_viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _viewModel.formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Transaction Type Selector
                  _buildTransactionTypeSelector(),
                  const SizedBox(height: 24),

                  // Amount Field
                  TextFormField(
                    controller: _viewModel.amountController,
                    decoration: InputDecoration(
                      labelText: 'Amount *',
                      // prefixText: '₹ ',
                      prefixIcon: const Icon(Icons.attach_money),
                      hintText: '0.00',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'^\d+\.?\d{0,2}'),
                      ),
                    ],
                    validator: _viewModel.validateAmount,
                    enabled: !_viewModel.isSaving,
                  ),
                  const SizedBox(height: 16),

                  // Description Field
                  TextFormField(
                    controller: _viewModel.descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Description *',
                      prefixIcon: Icon(Icons.description),
                      hintText: 'Enter transaction description',
                    ),
                    textCapitalization: TextCapitalization.sentences,
                    validator: _viewModel.validateDescription,
                    enabled: !_viewModel.isSaving,
                  ),
                  const SizedBox(height: 16),

                  // Date Picker
                  _buildDatePicker(),
                  const SizedBox(height: 16),

                  // Category Selector
                  _buildCategorySelector(),
                  const SizedBox(height: 16),

                  // Payment Mode Selector
                  _buildPaymentModeSelector(),
                  const SizedBox(height: 16),

                  // Contact Selector (Optional)
                  _buildContactSelector(),
                  const SizedBox(height: 16),

                  // Remarks Field (Optional)
                  TextFormField(
                    controller: _viewModel.remarksController,
                    decoration: const InputDecoration(
                      labelText: 'Remarks (Optional)',
                      prefixIcon: Icon(Icons.note),
                      hintText: 'Add additional notes',
                      alignLabelWithHint: true,
                    ),
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                    enabled: !_viewModel.isSaving,
                  ),
                  const SizedBox(height: 24),

                  // Error Message
                  if (_viewModel.errorMessage != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: Theme.of(
                              context,
                            ).colorScheme.onErrorContainer,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _viewModel.errorMessage!,
                              style: TextStyle(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onErrorContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Save Button
                  ElevatedButton(
                    onPressed: _viewModel.isSaving ? null : _saveTransaction,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: _viewModel.isSaving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Save Transaction'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTransactionTypeSelector() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Transaction Type',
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
              selected: {_viewModel.transactionType},
              onSelectionChanged: (Set<String> newSelection) {
                _viewModel.setTransactionType(newSelection.first);
              },
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.selected)) {
                    return _viewModel.transactionType ==
                            AppConstants.transactionTypeIncome
                        ? AppTheme.incomeColor.withValues(alpha: 0.2)
                        : AppTheme.expenseColor.withValues(alpha: 0.2);
                  }
                  return null;
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDatePicker() {
    return InkWell(
      onTap: _viewModel.isSaving ? null : _selectDate,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Date *',
          prefixIcon: Icon(Icons.calendar_today),
        ),
        child: Text(
          DateFormat(AppConstants.dateFormat).format(_viewModel.selectedDate),
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      ),
    );
  }

  Widget _buildCategorySelector() {
    return InkWell(
      onTap: _viewModel.isSaving ? null : _selectCategory,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Category *',
          prefixIcon: Icon(Icons.category),
        ),
        child: _viewModel.selectedCategory != null
            ? Row(
                children: [
                  Text(
                    _viewModel.selectedCategory!.icon,
                    style: const TextStyle(fontSize: 20),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _viewModel.selectedCategory!.name,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const Spacer(),
                  const Icon(Icons.arrow_drop_down),
                ],
              )
            : Row(
                children: [
                  Text(
                    'Select category',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
      ),
    );
  }

  Widget _buildPaymentModeSelector() {
    return InkWell(
      onTap: _viewModel.isSaving ? null : _selectPaymentMode,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Payment Mode *',
          prefixIcon: Icon(Icons.payment),
        ),
        child: _viewModel.selectedPaymentMode != null
            ? Row(
                children: [
                  Text(
                    _viewModel.selectedPaymentMode!.icon,
                    style: const TextStyle(fontSize: 20),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _viewModel.selectedPaymentMode!.name,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const Spacer(),
                  const Icon(Icons.arrow_drop_down),
                ],
              )
            : Row(
                children: [
                  Text(
                    'Select payment mode',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
      ),
    );
  }

  Widget _buildContactSelector() {
    return InkWell(
      onTap: _viewModel.isSaving ? null : _selectContact,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Contact (Optional)',
          prefixIcon: Icon(Icons.person),
        ),
        child: _viewModel.selectedContact != null
            ? Row(
                children: [
                  Text(
                    _viewModel.selectedContact!.name,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => _viewModel.setContact(null),
                  ),
                ],
              )
            : Row(
                children: [
                  Text(
                    'Select contact (optional)',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
      ),
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _viewModel.selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      _viewModel.setDate(picked);
    }
  }

  Future<void> _selectCategory() async {
    final selected = await showModalBottomSheet<int>(
      context: context,
      builder: (context) => _CategorySelectorSheet(
        categories: _viewModel.categories,
        selectedIndex: _viewModel.categories.indexOf(
          _viewModel.selectedCategory!,
        ),
      ),
    );

    if (selected != null) {
      _viewModel.setCategory(_viewModel.categories[selected]);
    }
  }

  Future<void> _selectPaymentMode() async {
    final selected = await showModalBottomSheet<int>(
      context: context,
      builder: (context) => _PaymentModeSelectorSheet(
        paymentModes: _viewModel.paymentModes,
        selectedIndex: _viewModel.paymentModes.indexOf(
          _viewModel.selectedPaymentMode!,
        ),
      ),
    );

    if (selected != null) {
      _viewModel.setPaymentMode(_viewModel.paymentModes[selected]);
    }
  }

  Future<void> _selectContact() async {
    final selected = await showModalBottomSheet<int>(
      context: context,
      builder: (context) =>
          _ContactSelectorSheet(contacts: _viewModel.contacts),
    );

    if (selected != null && selected >= 0) {
      _viewModel.setContact(_viewModel.contacts[selected]);
    }
  }

  Future<void> _saveTransaction() async {
    final success = await _viewModel.saveTransaction();
    if (success && mounted) {
      Navigator.pop(context, true);
    }
  }
}

// Bottom sheets for selectors
class _CategorySelectorSheet extends StatelessWidget {
  final List categories;
  final int selectedIndex;

  const _CategorySelectorSheet({
    required this.categories,
    required this.selectedIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Select Category',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const Divider(),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                return ListTile(
                  leading: Text(
                    category.icon,
                    style: const TextStyle(fontSize: 24),
                  ),
                  title: Text(category.name),
                  selected: index == selectedIndex,
                  onTap: () => Navigator.pop(context, index),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentModeSelectorSheet extends StatelessWidget {
  final List paymentModes;
  final int selectedIndex;

  const _PaymentModeSelectorSheet({
    required this.paymentModes,
    required this.selectedIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Select Payment Mode',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const Divider(),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: paymentModes.length,
              itemBuilder: (context, index) {
                final mode = paymentModes[index];
                return ListTile(
                  leading: Text(
                    mode.icon,
                    style: const TextStyle(fontSize: 24),
                  ),
                  title: Text(mode.name),
                  selected: index == selectedIndex,
                  onTap: () => Navigator.pop(context, index),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactSelectorSheet extends StatelessWidget {
  final List contacts;

  const _ContactSelectorSheet({required this.contacts});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Select Contact',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const Divider(),
          if (contacts.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Text('No contacts available'),
            )
          else
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: contacts.length,
                itemBuilder: (context, index) {
                  final contact = contacts[index];
                  return ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person)),
                    title: Text(contact.name),
                    subtitle: contact.phone != null
                        ? Text(contact.phone!)
                        : null,
                    onTap: () => Navigator.pop(context, index),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

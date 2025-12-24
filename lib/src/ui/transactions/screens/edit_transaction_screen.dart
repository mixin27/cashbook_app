import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../config/constants/app_constants.dart';
import '../../../data/categories/models/category_model.dart';
import '../../../data/categories/repositories/category_repository.dart';
import '../../../data/contacts/models/contact_model.dart';
import '../../../data/contacts/repositories/contacts_repository.dart';
import '../../../data/payment_methods/models/payment_mode_model.dart';
import '../../../data/payment_methods/repositories/payment_modes_repository.dart';
import '../../../data/transactions/repositories/transactions_repository.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';
import '../../core/theme/app_theme.dart';
import '../view_models/edit_transaction_view_model.dart';

class EditTransactionScreen extends StatefulWidget {
  final String bookId;
  final String? transactionId;
  final String? initialType;

  const EditTransactionScreen({
    super.key,
    required this.bookId,
    this.transactionId,
    this.initialType,
  });

  @override
  State<EditTransactionScreen> createState() => _EditTransactionScreenState();
}

class _EditTransactionScreenState extends State<EditTransactionScreen> {
  late EditTransactionViewModel _viewModel;
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amountController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _remarksController;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController();
    _descriptionController = TextEditingController();
    _remarksController = TextEditingController();

    _viewModel = EditTransactionViewModel(
      repository: context.read<TransactionsRepository>(),
      categoriesRepository: context.read<CategoriesRepository>(),
      paymentModesRepository: context.read<PaymentModesRepository>(),
      contactsRepository: context.read<ContactsRepository>(),
      bookId: widget.bookId,
      transactionId: widget.transactionId,
      initialType: widget.initialType,
    );

    _viewModel.loadDataCommand.addListener(_onDataLoaded);
    _amountController.addListener(
      () => _viewModel.setAmount(_amountController.text),
    );
    _descriptionController.addListener(
      () => _viewModel.setDescription(_descriptionController.text),
    );
    _remarksController.addListener(
      () => _viewModel.setRemarks(_remarksController.text),
    );
  }

  void _onDataLoaded() {
    if (_viewModel.loadDataCommand.completed) {
      final result = _viewModel.loadDataCommand.result;
      if (result is Ok) {
        if (_amountController.text.isEmpty && _viewModel.amount.isNotEmpty) {
          _amountController.text = _viewModel.amount;
        }
        if (_descriptionController.text.isEmpty &&
            _viewModel.description.isNotEmpty) {
          _descriptionController.text = _viewModel.description;
        }
        if (_remarksController.text.isEmpty && _viewModel.remarks.isNotEmpty) {
          _remarksController.text = _viewModel.remarks;
        }
      }
    }
  }

  @override
  void dispose() {
    _viewModel.loadDataCommand.removeListener(_onDataLoaded);
    _amountController.dispose();
    _descriptionController.dispose();
    _remarksController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.transactionId == null ? 'Add Transaction' : 'Edit Transaction',
        ),
      ),
      body: CommandListener(
        command: _viewModel.saveTransactionCommand,
        onSuccess: (_) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Transaction saved successfully')),
          );
          context.pop();
        },
        onError: (error) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(error.toString())));
        },
        child: ListenableBuilder(
          listenable: _viewModel.loadDataCommand,
          builder: (context, _) {
            if (_viewModel.loadDataCommand.running) {
              return const Center(child: CircularProgressIndicator());
            }
            if (_viewModel.loadDataCommand.error) {
              return Center(
                child: Text(
                  'Error loading data: ${_viewModel.loadDataCommand.result?.toString()}',
                ),
              );
            }

            return ListenableBuilder(
              listenable: _viewModel,
              builder: (context, _) {
                // Double check if data loaded but empty lists (edge case handling)
                if (_viewModel.categories.isEmpty &&
                    !_viewModel.loadDataCommand.running &&
                    _viewModel.loadDataCommand.completed) {
                  // Maybe show a message that categories are needed
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildTransactionTypeSelector(),
                        const SizedBox(height: 24),
                        TextFormField(
                          controller: _amountController,
                          decoration: const InputDecoration(
                            labelText: 'Amount *',
                            prefixIcon: Icon(Icons.currency_rupee),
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
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter amount';
                            }
                            if (double.tryParse(value) == null) {
                              return 'Invalid amount';
                            }
                            return null;
                          },
                          enabled: !_viewModel.saveTransactionCommand.running,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _descriptionController,
                          decoration: const InputDecoration(
                            labelText: 'Description *',
                            prefixIcon: Icon(Icons.description),
                            hintText: 'Enter transaction description',
                          ),
                          textCapitalization: TextCapitalization.sentences,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter description';
                            }
                            return null;
                          },
                          enabled: !_viewModel.saveTransactionCommand.running,
                        ),
                        const SizedBox(height: 16),
                        _buildDatePicker(),
                        const SizedBox(height: 16),
                        _buildCategorySelector(),
                        const SizedBox(height: 16),
                        _buildPaymentModeSelector(),
                        const SizedBox(height: 16),
                        _buildContactSelector(),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _remarksController,
                          decoration: const InputDecoration(
                            labelText: 'Remarks (Optional)',
                            prefixIcon: Icon(Icons.note),
                            hintText: 'Add additional notes',
                          ),
                          maxLines: 3,
                          textCapitalization: TextCapitalization.sentences,
                          enabled: !_viewModel.saveTransactionCommand.running,
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: _viewModel.saveTransactionCommand.running
                              ? null
                              : () {
                                  if (_formKey.currentState!.validate()) {
                                    _viewModel.saveTransactionCommand.execute();
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: _viewModel.saveTransactionCommand.running
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text('Save Changes'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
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
                if (!_viewModel.saveTransactionCommand.running) {
                  _viewModel.setTransactionType(newSelection.first);
                }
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
      onTap: _viewModel.saveTransactionCommand.running ? null : _selectDate,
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
      onTap: _viewModel.saveTransactionCommand.running ? null : _selectCategory,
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
            : const Text('Select category'),
      ),
    );
  }

  Widget _buildPaymentModeSelector() {
    return InkWell(
      onTap: _viewModel.saveTransactionCommand.running
          ? null
          : _selectPaymentMode,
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
            : const Text('Select payment mode'),
      ),
    );
  }

  Widget _buildContactSelector() {
    return InkWell(
      onTap: _viewModel.saveTransactionCommand.running ? null : _selectContact,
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
            : const Text('Select contact (optional)'),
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
        selectedIndex: _viewModel.selectedCategory != null
            ? _viewModel.categories.indexOf(_viewModel.selectedCategory!)
            : 0,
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
        selectedIndex: _viewModel.selectedPaymentMode != null
            ? _viewModel.paymentModes.indexOf(_viewModel.selectedPaymentMode!)
            : 0,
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
    if (selected != null) {
      _viewModel.setContact(_viewModel.contacts[selected]);
    }
  }
}

class _CategorySelectorSheet extends StatelessWidget {
  final List<CategoryModel> categories;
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
  final List<PaymentModeModel> paymentModes;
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
  final List<ContactModel> contacts;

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

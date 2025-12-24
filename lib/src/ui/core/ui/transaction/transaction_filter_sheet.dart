import 'package:flutter/material.dart';

import '../../../../config/constants/app_constants.dart';
import '../../../../data/categories/models/category_model.dart';
import '../../../../data/payment_methods/models/payment_mode_model.dart';
import '../../../../domain/models/transaction/transaction_filter.dart';
import '../../../../utils/date_formatter.dart';

class TransactionFilterSheet extends StatefulWidget {
  final TransactionFilters currentFilters;
  final List<CategoryModel> categories;
  final List<PaymentModeModel> paymentModes;

  const TransactionFilterSheet({
    super.key,
    required this.currentFilters,
    required this.categories,
    required this.paymentModes,
  });

  @override
  State<TransactionFilterSheet> createState() => _TransactionFilterSheetState();
}

class _TransactionFilterSheetState extends State<TransactionFilterSheet> {
  late String? _selectedType;
  late String? _selectedCategoryId;
  late String? _selectedPaymentModeId;
  late DateTime? _startDate;
  late DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.currentFilters.type;
    _selectedCategoryId = widget.currentFilters.categoryId;
    _selectedPaymentModeId = widget.currentFilters.paymentModeId;
    _startDate = widget.currentFilters.startDate;
    _endDate = widget.currentFilters.endDate;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filter Transactions',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: _clearAll,
                  child: const Text('Clear All'),
                ),
              ],
            ),
          ),
          const Divider(),

          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Transaction Type
                  _buildSectionTitle('Transaction Type'),
                  const SizedBox(height: 8),
                  _buildTypeChips(),
                  const SizedBox(height: 24),

                  // Category
                  _buildSectionTitle('Category'),
                  const SizedBox(height: 8),
                  _buildCategorySelector(),
                  const SizedBox(height: 24),

                  // Payment Mode
                  _buildSectionTitle('Payment Mode'),
                  const SizedBox(height: 8),
                  _buildPaymentModeSelector(),
                  const SizedBox(height: 24),

                  // Date Range
                  _buildSectionTitle('Date Range'),
                  const SizedBox(height: 8),
                  _buildDateRangePicker(),
                ],
              ),
            ),
          ),

          // Action Buttons
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _applyFilters,
                    child: const Text('Apply Filters'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(
        context,
      ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
    );
  }

  Widget _buildTypeChips() {
    return Wrap(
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
          label: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.arrow_upward, size: 16),
              SizedBox(width: 4),
              Text('Income'),
            ],
          ),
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
          label: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.arrow_downward, size: 16),
              SizedBox(width: 4),
              Text('Expense'),
            ],
          ),
          selected: _selectedType == AppConstants.transactionTypeExpense,
          onSelected: (selected) {
            setState(() {
              _selectedType = selected
                  ? AppConstants.transactionTypeExpense
                  : null;
            });
          },
        ),
      ],
    );
  }

  Widget _buildCategorySelector() {
    return InkWell(
      onTap: _selectCategory,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).colorScheme.outline),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.category),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _getCategoryDisplay(),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            if (_selectedCategoryId != null)
              IconButton(
                icon: const Icon(Icons.clear, size: 20),
                onPressed: () {
                  setState(() => _selectedCategoryId = null);
                },
              )
            else
              const Icon(Icons.arrow_drop_down),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentModeSelector() {
    return InkWell(
      onTap: _selectPaymentMode,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).colorScheme.outline),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.payment),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _getPaymentModeDisplay(),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
            if (_selectedPaymentModeId != null)
              IconButton(
                icon: const Icon(Icons.clear, size: 20),
                onPressed: () {
                  setState(() => _selectedPaymentModeId = null);
                },
              )
            else
              const Icon(Icons.arrow_drop_down),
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
          borderRadius: BorderRadius.circular(12),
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
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                if (_startDate != null)
                  IconButton(
                    icon: const Icon(Icons.clear, size: 20),
                    onPressed: () {
                      setState(() {
                        _startDate = null;
                        if (_endDate != null && _startDate == null) {
                          _endDate = null;
                        }
                      });
                    },
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: () => _selectDate(isStartDate: false),
          borderRadius: BorderRadius.circular(12),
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
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
                if (_endDate != null)
                  IconButton(
                    icon: const Icon(Icons.clear, size: 20),
                    onPressed: () {
                      setState(() => _endDate = null);
                    },
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _getCategoryDisplay() {
    if (_selectedCategoryId == null) return 'All Categories';

    try {
      final category = widget.categories.firstWhere(
        (c) => c.id == _selectedCategoryId,
      );
      return '${category.icon} ${category.name}';
    } catch (e) {
      return 'All Categories';
    }
  }

  String _getPaymentModeDisplay() {
    if (_selectedPaymentModeId == null) return 'All Payment Modes';

    try {
      final mode = widget.paymentModes.firstWhere(
        (p) => p.id == _selectedPaymentModeId,
      );
      return '${mode.icon} ${mode.name}';
    } catch (e) {
      return 'All Payment Modes';
    }
  }

  Future<void> _selectCategory() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Select Category',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  ListTile(
                    title: const Text('All Categories'),
                    selected: _selectedCategoryId == null,
                    onTap: () => Navigator.pop(context, 'clear'),
                  ),
                  ...widget.categories.map((category) {
                    return ListTile(
                      leading: Text(
                        category.icon,
                        style: const TextStyle(fontSize: 24),
                      ),
                      title: Text(category.name),
                      selected: _selectedCategoryId == category.id,
                      onTap: () => Navigator.pop(context, category.id),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (selected != null) {
      setState(() {
        _selectedCategoryId = selected == 'clear' ? null : selected;
      });
    }
  }

  Future<void> _selectPaymentMode() async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Select Payment Mode',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  ListTile(
                    title: const Text('All Payment Modes'),
                    selected: _selectedPaymentModeId == null,
                    onTap: () => Navigator.pop(context, 'clear'),
                  ),
                  ...widget.paymentModes.map((mode) {
                    return ListTile(
                      leading: Text(
                        mode.icon,
                        style: const TextStyle(fontSize: 24),
                      ),
                      title: Text(mode.name),
                      selected: _selectedPaymentModeId == mode.id,
                      onTap: () => Navigator.pop(context, mode.id),
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    if (selected != null) {
      setState(() {
        _selectedPaymentModeId = selected == 'clear' ? null : selected;
      });
    }
  }

  Future<void> _selectDate({required bool isStartDate}) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate
          ? (_startDate ?? DateTime.now())
          : (_endDate ?? _startDate ?? DateTime.now()),
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
          // Reset end date if it's before start date
          if (_endDate != null && _endDate!.isBefore(_startDate!)) {
            _endDate = null;
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  void _clearAll() {
    setState(() {
      _selectedType = null;
      _selectedCategoryId = null;
      _selectedPaymentModeId = null;
      _startDate = null;
      _endDate = null;
    });
  }

  void _applyFilters() {
    final filters = TransactionFilters(
      type: _selectedType,
      categoryId: _selectedCategoryId,
      paymentModeId: _selectedPaymentModeId,
      startDate: _startDate,
      endDate: _endDate,
    );
    Navigator.pop(context, filters);
  }
}

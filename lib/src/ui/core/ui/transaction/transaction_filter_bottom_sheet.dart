import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../config/constants/app_constants.dart';
import '../../../../data/categories/models/category_model.dart';
import '../../../../data/categories/repositories/category_repository.dart';
import '../../../../data/contacts/models/contact_model.dart';
import '../../../../data/contacts/repositories/contacts_repository.dart';
import '../../../../data/payment_methods/models/payment_mode_model.dart';
import '../../../../data/payment_methods/repositories/payment_modes_repository.dart';
import '../../../../domain/models/transaction/transaction_filter.dart';
import '../../../../utils/date_formatter.dart';

class TransactionFilterBottomSheet extends StatefulWidget {
  final String bookId;
  final AdvancedTransactionFilters currentFilters;

  const TransactionFilterBottomSheet({
    super.key,
    required this.bookId,
    required this.currentFilters,
  });

  @override
  State<TransactionFilterBottomSheet> createState() =>
      _TransactionFilterBottomSheetState();
}

class _TransactionFilterBottomSheetState
    extends State<TransactionFilterBottomSheet> {
  late AdvancedTransactionFilters _filters;
  List<CategoryModel> _categories = [];
  List<PaymentModeModel> _paymentModes = [];
  List<ContactModel> _contacts = [];

  @override
  void initState() {
    super.initState();
    _filters = widget.currentFilters;
    _loadData();
  }

  Future<void> _loadData() async {
    final categoriesRepo = context.read<CategoriesRepository>();
    final paymentModesRepo = context.read<PaymentModesRepository>();
    final contactsRepo = context.read<ContactsRepository>();

    final categories = await categoriesRepo
        .watchCategories(widget.bookId)
        .first;

    final paymentModes = await paymentModesRepo
        .watchPaymentModes(widget.bookId)
        .first;

    final contacts = await contactsRepo.watchContacts(widget.bookId).first;

    if (mounted) {
      setState(() {
        _categories = categories;
        _paymentModes = paymentModes;
        _contacts = contacts;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text(
                        'Filter Transactions',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _filters = _filters.clear();
                        });
                      },
                      child: const Text('Clear All'),
                    ),
                  ],
                ),
              ),

              // Filter options
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Transaction Type
                    _FilterSection(
                      title: 'Transaction Type',
                      child: Wrap(
                        spacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('All'),
                            selected: _filters.type == null,
                            onSelected: (selected) {
                              setState(() {
                                _filters = _filters.copyWith(clearType: true);
                              });
                            },
                          ),
                          ChoiceChip(
                            label: const Text('Income'),
                            selected:
                                _filters.type ==
                                AppConstants.transactionTypeIncome,
                            onSelected: (selected) {
                              setState(() {
                                _filters = _filters.copyWith(
                                  type: AppConstants.transactionTypeIncome,
                                );
                              });
                            },
                          ),
                          ChoiceChip(
                            label: const Text('Expense'),
                            selected:
                                _filters.type ==
                                AppConstants.transactionTypeExpense,
                            onSelected: (selected) {
                              setState(() {
                                _filters = _filters.copyWith(
                                  type: AppConstants.transactionTypeExpense,
                                );
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Categories
                    _FilterSection(
                      title: 'Categories',
                      child: _CategorySelector(
                        categories: _categories,
                        selectedIds: _filters.categoryIds ?? [],
                        onChanged: (ids) {
                          setState(() {
                            _filters = _filters.copyWith(
                              categoryIds: ids.isEmpty ? null : ids,
                            );
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Payment Modes
                    _FilterSection(
                      title: 'Payment Modes',
                      child: _PaymentModeSelector(
                        paymentModes: _paymentModes,
                        selectedIds: _filters.paymentModeIds ?? [],
                        onChanged: (ids) {
                          setState(() {
                            _filters = _filters.copyWith(
                              paymentModeIds: ids.isEmpty ? null : ids,
                            );
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Contacts
                    _FilterSection(
                      title: 'Contacts',
                      child: _ContactSelector(
                        contacts: _contacts,
                        selectedIds: _filters.contactIds ?? [],
                        onChanged: (ids) {
                          setState(() {
                            _filters = _filters.copyWith(
                              contactIds: ids.isEmpty ? null : ids,
                            );
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Date Range
                    _FilterSection(
                      title: 'Date Range',
                      child: _DateRangeSelector(
                        startDate: _filters.startDate,
                        endDate: _filters.endDate,
                        onChanged: (start, end) {
                          setState(() {
                            _filters = _filters.copyWith(
                              startDate: start,
                              endDate: end,
                            );
                          });
                        },
                        onClear: () {
                          setState(() {
                            _filters = _filters.copyWith(clearDateRange: true);
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Amount Range
                    _FilterSection(
                      title: 'Amount Range',
                      child: _AmountRangeSelector(
                        minAmount: _filters.minAmount,
                        maxAmount: _filters.maxAmount,
                        onChanged: (min, max) {
                          setState(() {
                            _filters = _filters.copyWith(
                              minAmount: min,
                              maxAmount: max,
                            );
                          });
                        },
                        onClear: () {
                          setState(() {
                            _filters = _filters.copyWith(
                              clearAmountRange: true,
                            );
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Sort By
                    _FilterSection(
                      title: 'Sort By',
                      child: Column(
                        children: [
                          _SortOption(
                            label: 'Date',
                            value: TransactionSortBy.date,
                            groupValue: _filters.sortBy,
                            onChanged: (value) {
                              setState(() {
                                _filters = _filters.copyWith(sortBy: value);
                              });
                            },
                          ),
                          _SortOption(
                            label: 'Amount',
                            value: TransactionSortBy.amount,
                            groupValue: _filters.sortBy,
                            onChanged: (value) {
                              setState(() {
                                _filters = _filters.copyWith(sortBy: value);
                              });
                            },
                          ),
                          _SortOption(
                            label: 'Description',
                            value: TransactionSortBy.description,
                            groupValue: _filters.sortBy,
                            onChanged: (value) {
                              setState(() {
                                _filters = _filters.copyWith(sortBy: value);
                              });
                            },
                          ),
                          _SortOption(
                            label: 'Category',
                            value: TransactionSortBy.category,
                            groupValue: _filters.sortBy,
                            onChanged: (value) {
                              setState(() {
                                _filters = _filters.copyWith(sortBy: value);
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Sort Order
                    SwitchListTile(
                      title: const Text('Descending Order'),
                      value: _filters.sortOrder == SortOrder.descending,
                      onChanged: (value) {
                        setState(() {
                          _filters = _filters.copyWith(
                            sortOrder: value
                                ? SortOrder.descending
                                : SortOrder.ascending,
                          );
                        });
                      },
                    ),
                  ],
                ),
              ),

              // Apply button
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: Colors.grey.shade300)),
                ),
                child: SafeArea(
                  child: FilledButton(
                    onPressed: () {
                      Navigator.pop(context, _filters);
                    },
                    child: const Text('Apply Filters'),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FilterSection extends StatelessWidget {
  final String title;
  final Widget child;

  const _FilterSection({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}

class _CategorySelector extends StatelessWidget {
  final List<CategoryModel> categories;
  final List<String> selectedIds;
  final Function(List<String>) onChanged;

  const _CategorySelector({
    required this.categories,
    required this.selectedIds,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) {
      return const Text('No categories available');
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: categories.map((category) {
        final isSelected = selectedIds.contains(category.id);
        return FilterChip(
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(category.icon),
              const SizedBox(width: 4),
              Text(category.name),
            ],
          ),
          selected: isSelected,
          onSelected: (selected) {
            final newIds = List<String>.from(selectedIds);
            if (selected) {
              newIds.add(category.id);
            } else {
              newIds.remove(category.id);
            }
            onChanged(newIds);
          },
        );
      }).toList(),
    );
  }
}

class _PaymentModeSelector extends StatelessWidget {
  final List<PaymentModeModel> paymentModes;
  final List<String> selectedIds;
  final Function(List<String>) onChanged;

  const _PaymentModeSelector({
    required this.paymentModes,
    required this.selectedIds,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (paymentModes.isEmpty) {
      return const Text('No payment modes available');
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: paymentModes.map((mode) {
        final isSelected = selectedIds.contains(mode.id);
        return FilterChip(
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(mode.icon),
              const SizedBox(width: 4),
              Text(mode.name),
            ],
          ),
          selected: isSelected,
          onSelected: (selected) {
            final newIds = List<String>.from(selectedIds);
            if (selected) {
              newIds.add(mode.id);
            } else {
              newIds.remove(mode.id);
            }
            onChanged(newIds);
          },
        );
      }).toList(),
    );
  }
}

class _ContactSelector extends StatelessWidget {
  final List<ContactModel> contacts;
  final List<String> selectedIds;
  final Function(List<String>) onChanged;

  const _ContactSelector({
    required this.contacts,
    required this.selectedIds,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (contacts.isEmpty) {
      return const Text('No contacts available');
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: contacts.map((contact) {
        final isSelected = selectedIds.contains(contact.id);
        return FilterChip(
          label: Text(contact.name),
          selected: isSelected,
          onSelected: (selected) {
            final newIds = List<String>.from(selectedIds);
            if (selected) {
              newIds.add(contact.id);
            } else {
              newIds.remove(contact.id);
            }
            onChanged(newIds);
          },
        );
      }).toList(),
    );
  }
}

class _DateRangeSelector extends StatelessWidget {
  final DateTime? startDate;
  final DateTime? endDate;
  final Function(DateTime?, DateTime?) onChanged;
  final VoidCallback onClear;

  const _DateRangeSelector({
    required this.startDate,
    required this.endDate,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today),
                label: Text(
                  startDate != null
                      ? DateFormatter.format(startDate!)
                      : 'Start Date',
                ),
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: startDate ?? DateTime.now(),
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) {
                    onChanged(date, endDate);
                  }
                },
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward),
            const SizedBox(width: 8),
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today),
                label: Text(
                  endDate != null ? DateFormatter.format(endDate!) : 'End Date',
                ),
                onPressed: () async {
                  final date = await showDatePicker(
                    context: context,
                    initialDate: endDate ?? DateTime.now(),
                    firstDate: startDate ?? DateTime(2000),
                    lastDate: DateTime.now(),
                  );
                  if (date != null) {
                    onChanged(startDate, date);
                  }
                },
              ),
            ),
          ],
        ),
        if (startDate != null || endDate != null) ...[
          const SizedBox(height: 8),
          TextButton.icon(
            icon: const Icon(Icons.clear),
            label: const Text('Clear'),
            onPressed: onClear,
          ),
        ],
      ],
    );
  }
}

class _AmountRangeSelector extends StatefulWidget {
  final double? minAmount;
  final double? maxAmount;
  final Function(double?, double?) onChanged;
  final VoidCallback onClear;

  const _AmountRangeSelector({
    required this.minAmount,
    required this.maxAmount,
    required this.onChanged,
    required this.onClear,
  });

  @override
  State<_AmountRangeSelector> createState() => _AmountRangeSelectorState();
}

class _AmountRangeSelectorState extends State<_AmountRangeSelector> {
  final _minController = TextEditingController();
  final _maxController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.minAmount != null) {
      _minController.text = widget.minAmount!.toStringAsFixed(2);
    }
    if (widget.maxAmount != null) {
      _maxController.text = widget.maxAmount!.toStringAsFixed(2);
    }
  }

  @override
  void dispose() {
    _minController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _minController,
                decoration: const InputDecoration(
                  labelText: 'Min Amount',
                  prefixText: '\$ ',
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (value) {
                  final amount = double.tryParse(value);
                  widget.onChanged(amount, widget.maxAmount);
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextField(
                controller: _maxController,
                decoration: const InputDecoration(
                  labelText: 'Max Amount',
                  prefixText: '\$ ',
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (value) {
                  final amount = double.tryParse(value);
                  widget.onChanged(widget.minAmount, amount);
                },
              ),
            ),
          ],
        ),
        if (widget.minAmount != null || widget.maxAmount != null) ...[
          const SizedBox(height: 8),
          TextButton.icon(
            icon: const Icon(Icons.clear),
            label: const Text('Clear'),
            onPressed: () {
              _minController.clear();
              _maxController.clear();
              widget.onClear();
            },
          ),
        ],
      ],
    );
  }
}

class _SortOption extends StatelessWidget {
  final String label;
  final TransactionSortBy value;
  final TransactionSortBy groupValue;
  final Function(TransactionSortBy) onChanged;

  const _SortOption({
    required this.label,
    required this.value,
    required this.groupValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return RadioGroup<TransactionSortBy>(
      groupValue: groupValue,
      onChanged: (value) {
        if (value != null) {
          onChanged(value);
        }
      },
      child: RadioListTile<TransactionSortBy>(title: Text(label), value: value),
    );
  }
}

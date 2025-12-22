import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../config/constants/app_constants.dart';
import '../../../data/categories/models/category_model.dart';
import '../../../data/contacts/models/contact_model.dart';
import '../../../data/payment_methods/models/payment_mode_model.dart';
import '../../../data/search/models/search_result.dart';
import '../../../data/search/repositories/search_repository.dart';
import '../../../data/transactions/models/transaction_model.dart';
import '../../../utils/command.dart';
import '../../../utils/date_formatter.dart';
import '../view_models/search_view_model.dart';

class SearchScreen extends StatefulWidget {
  final String bookId;

  const SearchScreen({super.key, required this.bookId});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // Auto-focus search field
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => SearchViewModel(
        repository: context.read<SearchRepository>(),
        bookId: widget.bookId,
      ),
      builder: (context, child) {
        final viewModel = context.read<SearchViewModel>();
        return CommandListener(
          command: viewModel.searchCommand,
          onError: (error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Search failed: $error'),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          },
          child: Scaffold(
            appBar: AppBar(
              title: TextField(
                controller: _searchController,
                focusNode: _focusNode,
                decoration: const InputDecoration(
                  hintText: 'Search transactions, contacts...',
                  border: InputBorder.none,
                ),
                onChanged: (value) {
                  context.read<SearchViewModel>().search(value);
                },
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    context.read<SearchViewModel>().clear();
                  },
                ),
              ],
            ),
            body: const _SearchBody(),
          ),
        );
      },
    );
  }
}

class _SearchBody extends StatelessWidget {
  const _SearchBody();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<SearchViewModel>();

    if (viewModel.query.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Search anything',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Transactions, categories, contacts...',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    if (viewModel.searchCommand.running) {
      return const Center(child: CircularProgressIndicator());
    }

    final results = viewModel.results;

    if (results == null || results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            const Text('No results found'),
            const SizedBox(height: 8),
            Text(
              'Try a different search term',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Filter chips
        _FilterChips(
          activeFilter: viewModel.activeFilter,
          results: results,
          onFilterChanged: viewModel.setFilter,
        ),
        const Divider(height: 1),

        // Results
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (viewModel.activeFilter == SearchFilter.all ||
                  viewModel.activeFilter == SearchFilter.transactions)
                if (results.transactions.isNotEmpty) ...[
                  _SectionHeader(
                    title: 'Transactions',
                    count: results.transactions.length,
                  ),
                  ...results.transactions.map(
                    (transaction) => _TransactionResultItem(
                      transaction: transaction,
                      bookId: viewModel.bookId,
                      query: viewModel.query,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

              if (viewModel.activeFilter == SearchFilter.all ||
                  viewModel.activeFilter == SearchFilter.categories)
                if (results.categories.isNotEmpty) ...[
                  _SectionHeader(
                    title: 'Categories',
                    count: results.categories.length,
                  ),
                  ...results.categories.map(
                    (category) => _CategoryResultItem(
                      category: category,
                      query: viewModel.query,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

              if (viewModel.activeFilter == SearchFilter.all ||
                  viewModel.activeFilter == SearchFilter.contacts)
                if (results.contacts.isNotEmpty) ...[
                  _SectionHeader(
                    title: 'Contacts',
                    count: results.contacts.length,
                  ),
                  ...results.contacts.map(
                    (contact) => _ContactResultItem(
                      contact: contact,
                      bookId: viewModel.bookId,
                      query: viewModel.query,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

              if (viewModel.activeFilter == SearchFilter.all ||
                  viewModel.activeFilter == SearchFilter.paymentModes)
                if (results.paymentModes.isNotEmpty) ...[
                  _SectionHeader(
                    title: 'Payment Modes',
                    count: results.paymentModes.length,
                  ),
                  ...results.paymentModes.map(
                    (mode) => _PaymentModeResultItem(
                      paymentMode: mode,
                      query: viewModel.query,
                    ),
                  ),
                ],
            ],
          ),
        ),
      ],
    );
  }
}

class _FilterChips extends StatelessWidget {
  final SearchFilter activeFilter;
  final SearchResults results;
  final Function(SearchFilter) onFilterChanged;

  const _FilterChips({
    required this.activeFilter,
    required this.results,
    required this.onFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          _FilterChip(
            label: 'All (${results.totalCount})',
            isSelected: activeFilter == SearchFilter.all,
            onTap: () => onFilterChanged(SearchFilter.all),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Transactions (${results.transactions.length})',
            isSelected: activeFilter == SearchFilter.transactions,
            onTap: () => onFilterChanged(SearchFilter.transactions),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Categories (${results.categories.length})',
            isSelected: activeFilter == SearchFilter.categories,
            onTap: () => onFilterChanged(SearchFilter.categories),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Contacts (${results.contacts.length})',
            isSelected: activeFilter == SearchFilter.contacts,
            onTap: () => onFilterChanged(SearchFilter.contacts),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Payment (${results.paymentModes.length})',
            isSelected: activeFilter == SearchFilter.paymentModes,
            onTap: () => onFilterChanged(SearchFilter.paymentModes),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;

  const _SectionHeader({required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        '$title ($count)',
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Colors.grey[600],
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _TransactionResultItem extends StatelessWidget {
  final TransactionWithDetails transaction;
  final String bookId;
  final String query;

  const _TransactionResultItem({
    required this.transaction,
    required this.bookId,
    required this.query,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor:
              transaction.transaction.type == AppConstants.transactionTypeIncome
              ? Colors.green.withValues(alpha: 0.2)
              : Colors.red.withValues(alpha: 0.2),
          child: Text(
            transaction.category.icon,
            style: const TextStyle(fontSize: 20),
          ),
        ),
        title: _HighlightedText(
          text: transaction.transaction.description,
          query: query,
        ),
        subtitle: Text(
          '${transaction.category.name} • ${DateFormatter.format(transaction.transaction.date)}',
        ),
        trailing: Text(
          transaction.transaction.amount.toStringAsFixed(2),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color:
                transaction.transaction.type ==
                    AppConstants.transactionTypeIncome
                ? Colors.green
                : Colors.red,
          ),
        ),
        onTap: () {
          context.push(
            '/books/$bookId/transactions/${transaction.transaction.id}',
          );
        },
      ),
    );
  }
}

class _CategoryResultItem extends StatelessWidget {
  final CategoryModel category;
  final String query;

  const _CategoryResultItem({required this.category, required this.query});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: () {
          context.push('/books/${category.bookId}/categories/${category.id}');
        },
        leading: CircleAvatar(
          backgroundColor: Color(category.color).withValues(alpha: 0.2),
          child: Text(category.icon, style: const TextStyle(fontSize: 20)),
        ),
        title: _HighlightedText(text: category.name, query: query),
        subtitle: Text(
          category.type == AppConstants.transactionTypeIncome
              ? 'Income Category'
              : 'Expense Category',
        ),
      ),
    );
  }
}

class _ContactResultItem extends StatelessWidget {
  final ContactModel contact;
  final String bookId;
  final String query;

  const _ContactResultItem({
    required this.contact,
    required this.bookId,
    required this.query,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          child: Text(
            contact.name.substring(0, 1).toUpperCase(),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ),
        title: _HighlightedText(text: contact.name, query: query),
        subtitle: Text(contact.phone ?? contact.email ?? 'No contact info'),
        onTap: () {
          context.push('/books/$bookId/contacts/${contact.id}');
        },
      ),
    );
  }
}

class _PaymentModeResultItem extends StatelessWidget {
  final PaymentModeModel paymentMode;
  final String query;

  const _PaymentModeResultItem({
    required this.paymentMode,
    required this.query,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          child: Text(paymentMode.icon, style: const TextStyle(fontSize: 24)),
        ),
        title: _HighlightedText(text: paymentMode.name, query: query),
        subtitle: const Text('Payment Mode'),
      ),
    );
  }
}

class _HighlightedText extends StatelessWidget {
  final String text;
  final String query;

  const _HighlightedText({required this.text, required this.query});

  @override
  Widget build(BuildContext context) {
    if (query.isEmpty) return Text(text);

    final lowerText = text.toLowerCase();
    final lowerQuery = query.toLowerCase();
    final index = lowerText.indexOf(lowerQuery);

    if (index == -1) return Text(text);

    return RichText(
      text: TextSpan(
        style: DefaultTextStyle.of(context).style,
        children: [
          TextSpan(text: text.substring(0, index)),
          TextSpan(
            text: text.substring(index, index + query.length),
            style: TextStyle(
              backgroundColor: Colors.yellow.withValues(alpha: 0.5),
              fontWeight: FontWeight.bold,
            ),
          ),
          TextSpan(text: text.substring(index + query.length)),
        ],
      ),
    );
  }
}

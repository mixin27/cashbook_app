import 'package:flutter/material.dart';

import '../../../config/constants/app_constants.dart';
import '../../../data/search/repositories/search_repository.dart';
import '../../../data/transactions/models/transaction_model.dart';
import '../../../data/transactions/repositories/transactions_repository.dart';
import '../../../domain/models/transaction/transaction_filter.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

class TransactionsListViewModel extends ChangeNotifier {
  final TransactionsRepository _repository;
  final SearchRepository _searchRepository;
  final String bookId;

  TransactionsListViewModel({
    required TransactionsRepository repository,
    required SearchRepository searchRepository,
    required this.bookId,
  }) : _repository = repository,
       _searchRepository = searchRepository {
    deleteTransactionCommand = Command1(_deleteTransaction);
  }

  late final Command1<void, String> deleteTransactionCommand;

  AdvancedTransactionFilters _filters = AdvancedTransactionFilters();
  String _searchQuery = '';

  AdvancedTransactionFilters get filters => _filters;
  String get searchQuery => _searchQuery;

  Stream<List<TransactionWithDetails>> watchTransactions() {
    if (_searchQuery.isNotEmpty) {
      // Return search results as stream
      return Stream.fromFuture(
        _searchRepository.searchTransactions(
          bookId: bookId,
          query: _searchQuery,
        ),
      ).asyncMap((result) {
        // Unwrap the Result and apply filters
        if (result case Ok(value: final transactions)) {
          return _applyFiltersAndSort(transactions);
        }
        // If error, return empty list
        return Future.value(<TransactionWithDetails>[]);
      });
    }

    // Apply repository filters
    return _repository
        .filterTransactions(
          bookId: bookId,
          type: _filters.type,
          categoryId: _filters.categoryIds?.isNotEmpty == true
              ? _filters.categoryIds!.first
              : null,
          paymentModeId: _filters.paymentModeIds?.isNotEmpty == true
              ? _filters.paymentModeIds!.first
              : null,
          startDate: _filters.startDate,
          endDate: _filters.endDate,
        )
        .asyncMap((transactions) => _applyFiltersAndSort(transactions));
  }

  Future<List<TransactionWithDetails>> _applyFiltersAndSort(
    List<TransactionWithDetails> transactions,
  ) async {
    var filtered = transactions;

    // Apply additional filters
    if (_filters.categoryIds != null && _filters.categoryIds!.length > 1) {
      filtered = filtered
          .where(
            (t) => _filters.categoryIds!.contains(t.transaction.categoryId),
          )
          .toList();
    }

    if (_filters.paymentModeIds != null &&
        _filters.paymentModeIds!.length > 1) {
      filtered = filtered
          .where(
            (t) =>
                _filters.paymentModeIds!.contains(t.transaction.paymentModeId),
          )
          .toList();
    }

    if (_filters.contactIds != null && _filters.contactIds!.isNotEmpty) {
      filtered = filtered
          .where((t) => _filters.contactIds!.contains(t.transaction.contactId))
          .toList();
    }

    if (_filters.minAmount != null) {
      filtered = filtered
          .where((t) => t.transaction.amount >= _filters.minAmount!)
          .toList();
    }

    if (_filters.maxAmount != null) {
      filtered = filtered
          .where((t) => t.transaction.amount <= _filters.maxAmount!)
          .toList();
    }

    // Apply sorting
    filtered = _sortTransactions(filtered);

    return filtered;
  }

  List<TransactionWithDetails> _sortTransactions(
    List<TransactionWithDetails> transactions,
  ) {
    final sorted = List<TransactionWithDetails>.from(transactions);

    switch (_filters.sortBy) {
      case TransactionSortBy.date:
        sorted.sort((a, b) => a.transaction.date.compareTo(b.transaction.date));
        break;
      case TransactionSortBy.amount:
        sorted.sort(
          (a, b) => a.transaction.amount.compareTo(b.transaction.amount),
        );
        break;
      case TransactionSortBy.description:
        sorted.sort(
          (a, b) => a.transaction.description.toLowerCase().compareTo(
            b.transaction.description.toLowerCase(),
          ),
        );
        break;
      case TransactionSortBy.category:
        sorted.sort(
          (a, b) => a.category.name.toLowerCase().compareTo(
            b.category.name.toLowerCase(),
          ),
        );
        break;
    }

    if (_filters.sortOrder == SortOrder.descending) {
      return sorted.reversed.toList();
    }

    return sorted;
  }

  void setFilters(AdvancedTransactionFilters filters) {
    _filters = filters;
    notifyListeners();
  }

  void clearFilters() {
    _filters = AdvancedTransactionFilters();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    notifyListeners();
  }

  Future<Result<void>> _deleteTransaction(String transactionId) async {
    return _repository.deleteTransaction(transactionId);
  }

  Future<Map<String, double>> calculateSummary(
    List<TransactionWithDetails> transactions,
  ) async {
    double totalIncome = 0;
    double totalExpense = 0;

    for (var transaction in transactions) {
      if (transaction.transaction.type == AppConstants.transactionTypeIncome) {
        totalIncome += transaction.transaction.amount;
      } else {
        totalExpense += transaction.transaction.amount;
      }
    }

    return {
      'income': totalIncome,
      'expense': totalExpense,
      'balance': totalIncome - totalExpense,
    };
  }
}

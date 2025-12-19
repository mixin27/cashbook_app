import 'package:flutter/material.dart';

import '../../../data/models/category_model.dart';
import '../../../data/models/payment_method_model.dart';
import '../../../data/models/transaction_filter.dart';
import '../../../data/models/transaction_model.dart';
import '../../../data/repositories/transactions_repository.dart';

class TransactionsListViewModel extends ChangeNotifier {
  final TransactionsRepository _transactionsRepository;
  final String _bookId;

  Stream<List<TransactionWithDetails>>? _transactionsStream;
  TransactionFilters _filters = TransactionFilters();

  // Cache for filter options
  List<CategoryModel> _allCategories = [];
  List<PaymentModeModel> _allPaymentModes = [];

  Stream<List<TransactionWithDetails>>? get transactionsStream =>
      _transactionsStream;
  TransactionFilters get filters => _filters;
  bool get hasActiveFilters => _filters.hasActiveFilters;
  int get activeFilterCount => _filters.activeFilterCount;
  List<CategoryModel> get allCategories => _allCategories;
  List<PaymentModeModel> get allPaymentModes => _allPaymentModes;

  TransactionsListViewModel({
    required TransactionsRepository transactionsRepository,
    required String bookId,
  }) : _transactionsRepository = transactionsRepository,
       _bookId = bookId {
    _loadTransactions();
    _loadFilterOptions();
  }

  void _loadTransactions() {
    if (hasActiveFilters) {
      _transactionsStream = _transactionsRepository.filterTransactions(
        bookId: _bookId,
        type: _filters.type,
        categoryId: _filters.categoryId,
        paymentModeId: _filters.paymentModeId,
        startDate: _filters.startDate,
        endDate: _filters.endDate,
      );
    } else {
      _transactionsStream = _transactionsRepository.watchBookTransactions(
        _bookId,
      );
    }
    notifyListeners();
  }

  Future<void> _loadFilterOptions() async {
    try {
      // Load all categories (both income and expense)
      final incomeCategories = await _transactionsRepository.getCategories(
        _bookId,
        'income',
      );
      final expenseCategories = await _transactionsRepository.getCategories(
        _bookId,
        'expense',
      );
      _allCategories = [...incomeCategories, ...expenseCategories];

      // Load all payment modes
      _allPaymentModes = await _transactionsRepository.getPaymentModes(_bookId);

      notifyListeners();
    } catch (e) {
      debugPrint('Error loading filter options: $e');
    }
  }

  void applyFilters(TransactionFilters filters) {
    _filters = filters;
    _loadTransactions();
  }

  void clearFilters() {
    _filters = TransactionFilters();
    _loadTransactions();
  }

  // Get category name by ID
  String? getCategoryName(String categoryId) {
    try {
      return _allCategories.firstWhere((c) => c.id == categoryId).name;
    } catch (e) {
      return null;
    }
  }

  // Get payment mode name by ID
  String? getPaymentModeName(String paymentModeId) {
    try {
      return _allPaymentModes.firstWhere((p) => p.id == paymentModeId).name;
    } catch (e) {
      return null;
    }
  }

  Future<void> deleteTransaction(String transactionId) async {
    try {
      await _transactionsRepository.deleteTransaction(transactionId);
    } catch (e) {
      debugPrint('Error deleting transaction: $e');
      rethrow;
    }
  }

  // Calculate totals from transaction list
  Map<String, double> calculateTotals(
    List<TransactionWithDetails> transactions,
  ) {
    double totalIncome = 0;
    double totalExpense = 0;

    for (var item in transactions) {
      if (item.transaction.type == 'income') {
        totalIncome += item.transaction.amount;
      } else {
        totalExpense += item.transaction.amount;
      }
    }

    return {
      'income': totalIncome,
      'expense': totalExpense,
      'balance': totalIncome - totalExpense,
    };
  }
}

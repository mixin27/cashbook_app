import 'dart:async';

import 'package:flutter/foundation.dart'; // ChangeNotifier

import '../../../config/constants/app_constants.dart';
import '../../../data/books/repositories/book_repository.dart';
import '../../../data/transactions/models/transaction_model.dart';
import '../../../data/transactions/repositories/transactions_repository.dart';
import '../../../domain/models/transaction/transaction_filter.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart'; // Result, Ok, Error

class BookDashboardViewModel extends ChangeNotifier {
  final BooksRepository _booksRepository;
  final TransactionsRepository _transactionsRepository;
  // final CategoriesRepository _categoriesRepository;
  final String bookId;
  final String bookName;

  BookDashboardViewModel({
    required BooksRepository booksRepository,
    required TransactionsRepository transactionsRepository,
    // required CategoriesRepository categoriesRepository,
    required this.bookId,
    required this.bookName,
  }) : _booksRepository = booksRepository,
       _transactionsRepository = transactionsRepository
  //  _categoriesRepository = categoriesRepository
  {
    _init();
  }

  late final Command0 loadDataCommand;

  // bool _isLoading = true; // Replaced by Command
  // String? _error; // Replaced by Command helpers or local state if needed
  // Using Command's state for loading/error

  bool get isLoading => loadDataCommand.running;

  // Helper to get error message if any
  String? get error {
    if (loadDataCommand.result is Error) {
      return (loadDataCommand.result as Error).error.toString();
    }
    return null;
  }

  BookStats? _stats;
  List<TransactionWithDetails> _recentTransactions = [];
  final Map<String, double> _categoryExpenses = {};
  final Map<String, double> _categoryIncome = {};
  List<DailyTransaction> _last7Days = [];
  DateRange _selectedRange = DateRange.week;

  BookStats? get stats => _stats;
  List<TransactionWithDetails> get recentTransactions => _recentTransactions;
  Map<String, double> get categoryExpenses => _categoryExpenses;
  Map<String, double> get categoryIncome => _categoryIncome;
  List<DailyTransaction> get last7Days => _last7Days;
  DateRange get selectedRange => _selectedRange;

  Future<void> _init() async {
    loadDataCommand = Command0(_loadDashboardData);
    loadDataCommand.addListener(notifyListeners);
    await loadDataCommand.execute();
  }

  Future<Result<void>> _loadDashboardData() async {
    try {
      // Load book stats
      final statsResult = await _booksRepository.getBookStats(bookId);
      switch (statsResult) {
        case Ok<BookStats>():
          _stats = statsResult.value;
        case Error<BookStats>():
          return Result.error(statsResult.error);
      }

      // Load data based on selected range
      await _loadDataForRange();

      return Result.ok(null);
    } catch (e) {
      return Result.error(Exception(e.toString()));
    }
  }

  // Future<void> loadDashboardData() async { ... } // Removed

  Future<void> _loadDataForRange() async {
    final now = DateTime.now();
    DateTime startDate;

    switch (_selectedRange) {
      case DateRange.week:
        startDate = now.subtract(const Duration(days: 7));
        break;
      case DateRange.month:
        startDate = DateTime(now.year, now.month, 1);
        break;
      case DateRange.year:
        startDate = DateTime(now.year, 1, 1);
        break;
      case DateRange.all:
        startDate = DateTime(2000, 1, 1);
        break;
    }

    // Get transactions for the range
    final filters = TransactionFilters(startDate: startDate, endDate: now);

    final transactions = await _getFilteredTransactions(filters);

    // Calculate category-wise data
    await _calculateCategoryData(transactions);

    // Calculate daily transactions for chart
    _calculateDailyTransactions(transactions, startDate, now);

    // Get recent transactions (last 10)
    _recentTransactions = transactions.take(10).toList();
  }

  Future<List<TransactionWithDetails>> _getFilteredTransactions(
    TransactionFilters filters,
  ) async {
    final completer = Completer<List<TransactionWithDetails>>();

    _transactionsRepository
        .filterTransactions(
          bookId: bookId,
          startDate: filters.startDate,
          endDate: filters.endDate,
        )
        .first
        .then((transactions) {
          completer.complete(transactions);
        });

    return completer.future;
  }

  Future<void> _calculateCategoryData(
    List<TransactionWithDetails> transactions,
  ) async {
    _categoryExpenses.clear();
    _categoryIncome.clear();

    for (var transaction in transactions) {
      final amount = transaction.transaction.amount;
      final categoryName = transaction.category.name;

      if (transaction.transaction.type == AppConstants.transactionTypeExpense) {
        _categoryExpenses[categoryName] =
            (_categoryExpenses[categoryName] ?? 0) + amount;
      } else {
        _categoryIncome[categoryName] =
            (_categoryIncome[categoryName] ?? 0) + amount;
      }
    }
  }

  void _calculateDailyTransactions(
    List<TransactionWithDetails> transactions,
    DateTime startDate,
    DateTime endDate,
  ) {
    _last7Days.clear();

    final days = endDate.difference(startDate).inDays + 1;
    final dailyData = <DateTime, DailyTransaction>{};

    // Initialize all days
    for (var i = 0; i < days; i++) {
      final date = startDate.add(Duration(days: i));
      final normalizedDate = DateTime(date.year, date.month, date.day);
      dailyData[normalizedDate] = DailyTransaction(
        date: normalizedDate,
        income: 0,
        expense: 0,
      );
    }

    // Aggregate transactions by day
    for (var transaction in transactions) {
      final date = transaction.transaction.date;
      final normalizedDate = DateTime(date.year, date.month, date.day);

      if (dailyData.containsKey(normalizedDate)) {
        if (transaction.transaction.type ==
            AppConstants.transactionTypeIncome) {
          dailyData[normalizedDate] = dailyData[normalizedDate]!.copyWith(
            income:
                dailyData[normalizedDate]!.income +
                transaction.transaction.amount,
          );
        } else {
          dailyData[normalizedDate] = dailyData[normalizedDate]!.copyWith(
            expense:
                dailyData[normalizedDate]!.expense +
                transaction.transaction.amount,
          );
        }
      }
    }

    _last7Days = dailyData.values.toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  void changeRange(DateRange range) {
    _selectedRange = range;
    loadDataCommand.execute();
  }

  void refresh() {
    loadDataCommand.execute();
  }
}

enum DateRange { week, month, year, all }

class DailyTransaction {
  final DateTime date;
  final double income;
  final double expense;

  DailyTransaction({
    required this.date,
    required this.income,
    required this.expense,
  });

  double get balance => income - expense;

  DailyTransaction copyWith({DateTime? date, double? income, double? expense}) {
    return DailyTransaction(
      date: date ?? this.date,
      income: income ?? this.income,
      expense: expense ?? this.expense,
    );
  }
}

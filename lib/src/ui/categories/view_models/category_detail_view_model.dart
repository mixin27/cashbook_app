import 'package:flutter/material.dart';

import '../../../data/categories/models/category_model.dart';
import '../../../data/categories/repositories/category_repository.dart';
import '../../../data/transactions/models/transaction_model.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

class CategoryDetailViewModel extends ChangeNotifier {
  final CategoriesRepository _repository;
  final String categoryId;

  CategoryDetailViewModel({
    required CategoriesRepository repository,
    required this.categoryId,
  }) : _repository = repository {
    loadCategoryCommand = Command0(_loadCategory)..execute();
    deleteCategoryCommand = Command0(_deleteCategory);
  }

  late final Command0<void> loadCategoryCommand;
  late final Command0<void> deleteCategoryCommand;

  CategoryModel? _category;
  List<TransactionWithDetails> _transactions = [];
  double _totalAmount = 0;

  CategoryModel? get category => _category;
  List<TransactionWithDetails> get transactions => _transactions;
  double get totalAmount => _totalAmount;
  int get transactionCount => _transactions.length;

  Future<Result<void>> _loadCategory() async {
    // Load category details
    final categoryResult = await _repository.getCategoryById(categoryId);
    if (categoryResult case Error(error: final e)) {
      return Result.error(e);
    }

    _category = (categoryResult as Ok).value;
    if (_category == null) {
      return Result.error(Exception('Category not found'));
    }

    // Load transactions for this category
    final transactionsResult = await _repository.getCategoryTransactions(
      categoryId,
    );
    if (transactionsResult case Error(error: final e)) {
      return Result.error(e);
    }

    _transactions = (transactionsResult as Ok).value;

    // Calculate total amount
    _totalAmount = _transactions.fold(
      0.0,
      (sum, item) => sum + item.transaction.amount,
    );

    notifyListeners();
    return const Result.ok(null);
  }

  Future<Result<void>> _deleteCategory() async {
    return _repository.deleteCategory(categoryId);
  }
}

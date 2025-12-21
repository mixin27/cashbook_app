import 'package:flutter/material.dart';

import '../../../config/constants/app_constants.dart';
import '../../../data/categories/models/category_model.dart';
import '../../../data/categories/repositories/category_repository.dart';

class CategoriesListViewModel extends ChangeNotifier {
  final CategoriesRepository _categoriesRepository;
  final String _bookId;

  Stream<List<CategoryModel>>? _categoriesStream;
  String _selectedType = AppConstants.transactionTypeExpense;

  Stream<List<CategoryModel>>? get categoriesStream => _categoriesStream;
  String get selectedType => _selectedType;

  // Grouped categories
  List<CategoryModel> _incomeCategories = [];
  List<CategoryModel> _expenseCategories = [];

  List<CategoryModel> get incomeCategories => _incomeCategories;
  List<CategoryModel> get expenseCategories => _expenseCategories;
  List<CategoryModel> get currentCategories =>
      _selectedType == AppConstants.transactionTypeIncome
      ? _incomeCategories
      : _expenseCategories;

  CategoriesListViewModel({
    required CategoriesRepository categoriesRepository,
    required String bookId,
  }) : _categoriesRepository = categoriesRepository,
       _bookId = bookId {
    _loadCategories();
  }

  void _loadCategories() {
    _categoriesStream = _categoriesRepository.watchCategories(_bookId);

    // Listen to stream and update grouped lists
    _categoriesStream?.listen((categories) {
      _incomeCategories = categories
          .where((c) => c.type == AppConstants.transactionTypeIncome)
          .toList();
      _expenseCategories = categories
          .where((c) => c.type == AppConstants.transactionTypeExpense)
          .toList();
      notifyListeners();
    });

    notifyListeners();
  }

  void setSelectedType(String type) {
    _selectedType = type;
    notifyListeners();
  }

  Future<bool> deleteCategory(String categoryId) async {
    try {
      final success = await _categoriesRepository.deleteCategory(categoryId);
      return success;
    } catch (e) {
      debugPrint('Error deleting category: $e');
      return false;
    }
  }

  Future<CategoryStats> getCategoryStats(String categoryId) async {
    return await _categoriesRepository.getCategoryStats(categoryId);
  }
}

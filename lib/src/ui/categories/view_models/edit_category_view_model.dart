import 'package:flutter/material.dart';
import 'package:logging/logging.dart';

import '../../../config/constants/app_constants.dart';
import '../../../config/constants/category_icons_colors.dart';
import '../../../data/categories/models/category_model.dart';
import '../../../data/categories/repositories/category_repository.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

class EditCategoryViewModel extends ChangeNotifier {
  final CategoriesRepository _categoriesRepository;
  final String? _categoryId; // If null, we are adding a category
  String _bookId; // Required for adding, updated when loading for editing

  // Form State
  String _name = '';
  String _icon = '📂';
  int _color = CategoryIconsColors.colors[0].toARGB32();
  String _type = AppConstants.transactionTypeExpense;

  late Command0 loadCategoryCommand;
  late Command0 saveCategoryCommand;

  final _log = Logger('EditCategoryViewModel');

  EditCategoryViewModel({
    required CategoriesRepository categoriesRepository,
    required String bookId,
    String? categoryId,
  }) : _categoriesRepository = categoriesRepository,
       _bookId = bookId,
       _categoryId = categoryId {
    loadCategoryCommand = Command0(_loadCategory);
    saveCategoryCommand = Command0(_saveCategory);
  }

  // Getters
  String get name => _name;
  String get icon => _icon;
  int get color => _color;
  String get type => _type;
  bool get isEditing => _categoryId != null;

  // Setters
  void setName(String value) {
    _name = value;
    notifyListeners();
  }

  void setIcon(String value) {
    _icon = value;
    notifyListeners();
  }

  void setColor(int value) {
    _color = value;
    notifyListeners();
  }

  void setType(String value) {
    _type = value;
    notifyListeners();
  }

  Future<Result<void>> _loadCategory() async {
    if (_categoryId == null) return const Result.ok(null);

    try {
      final result = await _categoriesRepository.getCategoryById(_categoryId);
      switch (result) {
        case Ok<CategoryModel?>():
          final category = result.value;
          if (category != null) {
            _bookId = category.bookId;
            _name = category.name;
            _icon = category.icon;
            _color = category.color;
            _type = category.type;
            notifyListeners();
            return const Result.ok(null);
          } else {
            return Result.error(Exception('Category not found'));
          }
        case Error<CategoryModel?>():
          return Result.error(result.error);
      }
    } catch (e) {
      _log.severe('Error loading category', e);
      return Result.error(Exception(e.toString()));
    }
  }

  Future<Result<void>> _saveCategory() async {
    try {
      // Validate name existence
      final existsResult = await _categoriesRepository.categoryNameExists(
        bookId: _bookId,
        name: _name.trim(),
        type: _type,
        excludeCategoryId: _categoryId,
      );

      if (existsResult case Ok<bool>(value: final exists)) {
        if (exists) {
          return Result.error(
            Exception('A category with this name already exists'),
          );
        }
      } else if (existsResult case Error<bool>()) {
        return Result.error((existsResult as Error).error);
      }

      if (isEditing) {
        return await _categoriesRepository.updateCategory(
          categoryId: _categoryId!,
          name: _name.trim(),
          icon: _icon,
          color: _color,
        );
      } else {
        final result = await _categoriesRepository.createCategory(
          bookId: _bookId,
          name: _name.trim(),
          icon: _icon,
          color: _color,
          type: _type,
        );
        switch (result) {
          case Ok():
            return const Result.ok(null);
          case Error():
            return Result.error(result.error);
        }
      }
    } catch (e) {
      _log.severe('Error saving category', e);
      return Result.error(Exception(e.toString()));
    }
  }
}

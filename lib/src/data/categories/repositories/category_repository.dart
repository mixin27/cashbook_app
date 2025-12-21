import 'package:drift/drift.dart';

import '../../../config/constants/app_constants.dart';
import '../../../utils/uuid_generator.dart';
import '../../database/app_database.dart';
import '../models/category_model.dart';

class CategoriesRepository {
  final AppDatabase _database;

  CategoriesRepository({required AppDatabase database}) : _database = database;

  // Get all categories for a book
  Stream<List<CategoryModel>> watchCategories(String bookId) {
    final query = _database.select(_database.categories)
      ..where((c) => c.bookId.equals(bookId) & c.deletedAt.isNull())
      ..orderBy([
        (c) => OrderingTerm(expression: c.type),
        (c) => OrderingTerm(expression: c.name),
      ]);

    return query.watch().map((rows) {
      return rows
          .map(
            (c) => CategoryModel(
              id: c.id,
              bookId: c.bookId,
              name: c.name,
              icon: c.icon,
              color: c.color,
              type: c.type,
              isDefault: c.isDefault,
            ),
          )
          .toList();
    });
  }

  // Get categories by type
  Future<List<CategoryModel>> getCategoriesByType(
    String bookId,
    String type,
  ) async {
    final query = _database.select(_database.categories)
      ..where(
        (c) =>
            c.bookId.equals(bookId) &
            c.type.equals(type) &
            c.deletedAt.isNull(),
      )
      ..orderBy([(c) => OrderingTerm.asc(c.name)]);

    final categories = await query.get();
    return categories
        .map(
          (c) => CategoryModel(
            id: c.id,
            bookId: c.bookId,
            name: c.name,
            icon: c.icon,
            color: c.color,
            type: c.type,
            isDefault: c.isDefault,
          ),
        )
        .toList();
  }

  // Get single category
  Future<CategoryModel?> getCategoryById(String categoryId) async {
    final query = _database.select(_database.categories)
      ..where((c) => c.id.equals(categoryId) & c.deletedAt.isNull());

    final category = await query.getSingleOrNull();
    if (category == null) return null;

    return CategoryModel(
      id: category.id,
      bookId: category.bookId,
      name: category.name,
      icon: category.icon,
      color: category.color,
      type: category.type,
      isDefault: category.isDefault,
    );
  }

  // Create category
  Future<CategoryModel> createCategory({
    required String bookId,
    required String name,
    required String icon,
    required int color,
    required String type,
  }) async {
    final categoryId = UuidGenerator.generate();
    final now = DateTime.now();

    await _database
        .into(_database.categories)
        .insert(
          CategoriesCompanion.insert(
            id: categoryId,
            bookId: bookId,
            name: name,
            icon: icon,
            color: color,
            type: type,
            isDefault: const Value(false),
            createdAt: now,
            updatedAt: now,
            syncStatus: const Value(AppConstants.syncStatusLocal),
            deletedAt: const Value(null),
          ),
        );

    return CategoryModel(
      id: categoryId,
      bookId: bookId,
      name: name,
      icon: icon,
      color: color,
      type: type,
      isDefault: false,
    );
  }

  // Update category
  Future<void> updateCategory({
    required String categoryId,
    String? name,
    String? icon,
    int? color,
  }) async {
    final updates = CategoriesCompanion(
      id: Value(categoryId),
      name: name != null ? Value(name) : const Value.absent(),
      icon: icon != null ? Value(icon) : const Value.absent(),
      color: color != null ? Value(color) : const Value.absent(),
      updatedAt: Value(DateTime.now()),
      syncStatus: const Value(AppConstants.syncStatusPending),
    );

    await (_database.update(
      _database.categories,
    )..where((c) => c.id.equals(categoryId))).write(updates);
  }

  // Delete category (soft delete)
  Future<bool> deleteCategory(String categoryId) async {
    // Check if category is used in any transactions
    final transactionCount = await _getTransactionCount(categoryId);
    if (transactionCount > 0) {
      return false; // Cannot delete category in use
    }

    await (_database.update(
      _database.categories,
    )..where((c) => c.id.equals(categoryId))).write(
      CategoriesCompanion(
        deletedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value(AppConstants.syncStatusPending),
      ),
    );

    return true;
  }

  // Get transaction count for a category
  Future<int> _getTransactionCount(String categoryId) async {
    final query = _database.select(_database.transactions)
      ..where((t) => t.categoryId.equals(categoryId) & t.deletedAt.isNull());

    final count = await query.get();
    return count.length;
  }

  // Check if category name exists (for validation)
  Future<bool> categoryNameExists({
    required String bookId,
    required String name,
    required String type,
    String? excludeCategoryId,
  }) async {
    final query = _database.select(_database.categories)
      ..where(
        (c) =>
            c.bookId.equals(bookId) &
            c.name.equals(name) &
            c.type.equals(type) &
            c.deletedAt.isNull(),
      );

    if (excludeCategoryId != null) {
      query.where((c) => c.id.isNotValue(excludeCategoryId));
    }

    final categories = await query.get();
    return categories.isNotEmpty;
  }

  // Get category statistics
  Future<CategoryStats> getCategoryStats(String categoryId) async {
    final transactions =
        await (_database.select(_database.transactions)..where(
              (t) => t.categoryId.equals(categoryId) & t.deletedAt.isNull(),
            ))
            .get();

    double totalAmount = 0;
    for (var transaction in transactions) {
      totalAmount += transaction.amount;
    }

    return CategoryStats(
      transactionCount: transactions.length,
      totalAmount: totalAmount,
    );
  }
}

// Category statistics model
class CategoryStats {
  final int transactionCount;
  final double totalAmount;

  CategoryStats({required this.transactionCount, required this.totalAmount});
}

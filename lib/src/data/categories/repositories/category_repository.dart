import 'package:drift/drift.dart';
import 'package:logging/logging.dart';

import '../../../config/constants/app_constants.dart';
import '../../../utils/result.dart';
import '../../../utils/uuid_generator.dart';
import '../../contacts/models/contact_model.dart';
import '../../database/app_database.dart';
import '../../payment_methods/models/payment_mode_model.dart';
import '../../transactions/models/transaction_model.dart';
import '../models/category_model.dart';

class CategoriesRepository {
  final AppDatabase _database;
  final _log = Logger('CategoriesRepository');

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
  Future<Result<List<CategoryModel>>> getCategoriesByType(
    String bookId,
    String type,
  ) async {
    try {
      final query = _database.select(_database.categories)
        ..where(
          (c) =>
              c.bookId.equals(bookId) &
              c.type.equals(type) &
              c.deletedAt.isNull(),
        )
        ..orderBy([(c) => OrderingTerm.asc(c.name)]);

      final categories = await query.get();
      return Result.ok(
        categories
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
            .toList(),
      );
    } catch (e) {
      _log.severe('Error getting categories by type', e);
      return Result.error(Exception(e.toString()));
    }
  }

  // Get single category
  Future<Result<CategoryModel?>> getCategoryById(String categoryId) async {
    try {
      final query = _database.select(_database.categories)
        ..where((c) => c.id.equals(categoryId) & c.deletedAt.isNull());

      final category = await query.getSingleOrNull();
      if (category == null) return const Result.ok(null);

      return Result.ok(
        CategoryModel(
          id: category.id,
          bookId: category.bookId,
          name: category.name,
          icon: category.icon,
          color: category.color,
          type: category.type,
          isDefault: category.isDefault,
        ),
      );
    } catch (e) {
      _log.severe('Error getting category by id', e);
      return Result.error(Exception(e.toString()));
    }
  }

  // Create category
  Future<Result<CategoryModel>> createCategory({
    required String bookId,
    required String name,
    required String icon,
    required int color,
    required String type,
  }) async {
    try {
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

      return Result.ok(
        CategoryModel(
          id: categoryId,
          bookId: bookId,
          name: name,
          icon: icon,
          color: color,
          type: type,
          isDefault: false,
        ),
      );
    } catch (e) {
      _log.severe('Error creating category', e);
      return Result.error(Exception(e.toString()));
    }
  }

  // Update category
  Future<Result<void>> updateCategory({
    required String categoryId,
    String? name,
    String? icon,
    int? color,
  }) async {
    try {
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

      return const Result.ok(null);
    } catch (e) {
      _log.severe('Error updating category', e);
      return Result.error(Exception(e.toString()));
    }
  }

  // Delete category (soft delete)
  Future<Result<void>> deleteCategory(String categoryId) async {
    try {
      // Check if category is used in any transactions
      final transactionCount = await _getTransactionCount(categoryId);
      if (transactionCount > 0) {
        return Result.error(
          Exception('Cannot delete category because it has transactions'),
        );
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

      return const Result.ok(null);
    } catch (e) {
      _log.severe('Error deleting category', e);
      return Result.error(Exception(e.toString()));
    }
  }

  // Get transaction count for a category
  Future<int> _getTransactionCount(String categoryId) async {
    final query = _database.select(_database.transactions)
      ..where((t) => t.categoryId.equals(categoryId) & t.deletedAt.isNull());

    final count = await query.get();
    return count.length;
  }

  // Check if category name exists (for validation)
  Future<Result<bool>> categoryNameExists({
    required String bookId,
    required String name,
    required String type,
    String? excludeCategoryId,
  }) async {
    try {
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
      return Result.ok(categories.isNotEmpty);
    } catch (e) {
      _log.severe('Error checking category name', e);
      return Result.error(Exception(e.toString()));
    }
  }

  // Get category statistics
  Future<Result<CategoryStats>> getCategoryStats(String categoryId) async {
    try {
      final transactions =
          await (_database.select(_database.transactions)..where(
                (t) => t.categoryId.equals(categoryId) & t.deletedAt.isNull(),
              ))
              .get();

      double totalAmount = 0;
      for (var transaction in transactions) {
        totalAmount += transaction.amount;
      }

      return Result.ok(
        CategoryStats(
          transactionCount: transactions.length,
          totalAmount: totalAmount,
        ),
      );
    } catch (e) {
      _log.severe('Error getting category stats', e);
      return Result.error(Exception(e.toString()));
    }
  }

  // Get transactions for a category
  Future<Result<List<TransactionWithDetails>>> getCategoryTransactions(
    String categoryId,
  ) async {
    try {
      final query =
          _database.select(_database.transactions).join([
              innerJoin(
                _database.categories,
                _database.categories.id.equalsExp(
                  _database.transactions.categoryId,
                ),
              ),
              innerJoin(
                _database.paymentModes,
                _database.paymentModes.id.equalsExp(
                  _database.transactions.paymentModeId,
                ),
              ),
              leftOuterJoin(
                _database.contacts,
                _database.contacts.id.equalsExp(
                  _database.transactions.contactId,
                ),
              ),
            ])
            ..where(
              _database.transactions.categoryId.equals(categoryId) &
                  _database.transactions.deletedAt.isNull(),
            )
            ..orderBy([OrderingTerm.desc(_database.transactions.date)]);

      final rows = await query.get();

      final transactions = rows.map((row) {
        final transaction = row.readTable(_database.transactions);
        final category = row.readTable(_database.categories);
        final paymentMode = row.readTable(_database.paymentModes);
        final contact = row.readTableOrNull(_database.contacts);

        return TransactionWithDetails(
          transaction: TransactionModel(
            id: transaction.id,
            bookId: transaction.bookId,
            type: transaction.type,
            amount: transaction.amount,
            date: transaction.date,
            description: transaction.description,
            categoryId: transaction.categoryId,
            paymentModeId: transaction.paymentModeId,
            contactId: transaction.contactId,
            remarks: transaction.remarks,
            createdAt: transaction.createdAt,
            updatedAt: transaction.updatedAt,
            syncStatus: transaction.syncStatus,
          ),
          category: CategoryModel(
            id: category.id,
            bookId: category.bookId,
            name: category.name,
            icon: category.icon,
            color: category.color,
            type: category.type,
            isDefault: category.isDefault,
          ),
          paymentMode: PaymentModeModel(
            id: paymentMode.id,
            bookId: paymentMode.bookId,
            name: paymentMode.name,
            icon: paymentMode.icon,
            isDefault: paymentMode.isDefault,
          ),
          contact: contact != null
              ? ContactModel(
                  id: contact.id,
                  bookId: contact.bookId,
                  name: contact.name,
                  phone: contact.phone,
                  email: contact.email,
                  address: contact.address,
                )
              : null,
        );
      }).toList();

      return Result.ok(transactions);
    } catch (e, stack) {
      _log.severe('Error getting category transactions', e, stack);
      return Result.error(Exception(e.toString()));
    }
  }
}

// Category statistics model
class CategoryStats {
  final int transactionCount;
  final double totalAmount;

  CategoryStats({required this.transactionCount, required this.totalAmount});
}

import 'package:drift/drift.dart';

import '../../../config/constants/app_constants.dart';
import '../../../utils/uuid_generator.dart';
import '../../database/app_database.dart';
import '../models/book_model.dart';

class BooksRepository {
  final AppDatabase _database;

  BooksRepository({required AppDatabase database}) : _database = database;

  // Create a new book with default categories and payment modes
  Future<BookModel> createBook({
    required String userId,
    required String name,
    String? description,
  }) async {
    final bookId = UuidGenerator.generate();
    final now = DateTime.now();

    // Insert book
    await _database
        .into(_database.books)
        .insert(
          BooksCompanion.insert(
            id: bookId,
            userId: userId,
            name: name,
            description: Value(description),
            isArchived: const Value(false),
            createdAt: now,
            updatedAt: now,
            syncStatus: const Value(AppConstants.syncStatusLocal),
            deletedAt: const Value(null),
          ),
        );

    // Create default categories
    await _createDefaultCategories(bookId);

    // Create default payment modes
    await _createDefaultPaymentModes(bookId);

    return BookModel(
      id: bookId,
      userId: userId,
      name: name,
      description: description,
      isArchived: false,
      createdAt: now,
      updatedAt: now,
      syncStatus: AppConstants.syncStatusLocal,
    );
  }

  // Create default income categories
  Future<void> _createDefaultCategories(String bookId) async {
    final now = DateTime.now();

    // Income categories
    for (var category in AppConstants.defaultIncomeCategories) {
      await _database
          .into(_database.categories)
          .insert(
            CategoriesCompanion.insert(
              id: UuidGenerator.generate(),
              bookId: bookId,
              name: category['name'] as String,
              icon: category['icon'] as String,
              color: category['color'] as int,
              type: AppConstants.transactionTypeIncome,
              isDefault: const Value(true),
              createdAt: now,
              updatedAt: now,
              syncStatus: const Value(AppConstants.syncStatusLocal),
              deletedAt: const Value(null),
            ),
          );
    }

    // Expense categories
    for (var category in AppConstants.defaultExpenseCategories) {
      await _database
          .into(_database.categories)
          .insert(
            CategoriesCompanion.insert(
              id: UuidGenerator.generate(),
              bookId: bookId,
              name: category['name'] as String,
              icon: category['icon'] as String,
              color: category['color'] as int,
              type: AppConstants.transactionTypeExpense,
              isDefault: const Value(true),
              createdAt: now,
              updatedAt: now,
              syncStatus: const Value(AppConstants.syncStatusLocal),
              deletedAt: const Value(null),
            ),
          );
    }
  }

  // Create default payment modes
  Future<void> _createDefaultPaymentModes(String bookId) async {
    final now = DateTime.now();

    for (var mode in AppConstants.defaultPaymentModes) {
      await _database
          .into(_database.paymentModes)
          .insert(
            PaymentModesCompanion.insert(
              id: UuidGenerator.generate(),
              bookId: bookId,
              name: mode['name'] as String,
              icon: mode['icon'] as String,
              isDefault: const Value(true),
              createdAt: now,
              updatedAt: now,
              syncStatus: const Value(AppConstants.syncStatusLocal),
              deletedAt: const Value(null),
            ),
          );
    }
  }

  // Get all books for a user (excluding deleted)
  Stream<List<BookModel>> watchUserBooks(String userId) {
    final query = _database.select(_database.books)
      ..where((b) => b.userId.equals(userId) & b.deletedAt.isNull())
      ..orderBy([(b) => OrderingTerm.desc(b.createdAt)]);

    return query.watch().map((rows) {
      return rows.map((row) {
        return BookModel(
          id: row.id,
          userId: row.userId,
          name: row.name,
          description: row.description,
          isArchived: row.isArchived,
          createdAt: row.createdAt,
          updatedAt: row.updatedAt,
          syncStatus: row.syncStatus,
        );
      }).toList();
    });
  }

  // Get active (non-archived) books
  Stream<List<BookModel>> watchActiveBooks(String userId) {
    final query = _database.select(_database.books)
      ..where(
        (b) =>
            b.userId.equals(userId) &
            b.isArchived.equals(false) &
            b.deletedAt.isNull(),
      )
      ..orderBy([(b) => OrderingTerm.desc(b.createdAt)]);

    return query.watch().map((rows) {
      return rows.map((row) {
        return BookModel(
          id: row.id,
          userId: row.userId,
          name: row.name,
          description: row.description,
          isArchived: row.isArchived,
          createdAt: row.createdAt,
          updatedAt: row.updatedAt,
          syncStatus: row.syncStatus,
        );
      }).toList();
    });
  }

  // Get a single book by ID
  Future<BookModel?> getBookById(String bookId) async {
    final query = _database.select(_database.books)
      ..where((b) => b.id.equals(bookId) & b.deletedAt.isNull());

    final book = await query.getSingleOrNull();
    if (book == null) return null;

    return BookModel(
      id: book.id,
      userId: book.userId,
      name: book.name,
      description: book.description,
      isArchived: book.isArchived,
      createdAt: book.createdAt,
      updatedAt: book.updatedAt,
      syncStatus: book.syncStatus,
    );
  }

  // Update book
  Future<void> updateBook({
    required String bookId,
    String? name,
    String? description,
    bool? isArchived,
  }) async {
    final updates = BooksCompanion(
      id: Value(bookId),
      name: name != null ? Value(name) : const Value.absent(),
      description: description != null
          ? Value(description)
          : const Value.absent(),
      isArchived: isArchived != null ? Value(isArchived) : const Value.absent(),
      updatedAt: Value(DateTime.now()),
      syncStatus: const Value(AppConstants.syncStatusPending),
    );

    await (_database.update(
      _database.books,
    )..where((b) => b.id.equals(bookId))).write(updates);
  }

  // Archive book
  Future<void> archiveBook(String bookId) async {
    await updateBook(bookId: bookId, isArchived: true);
  }

  // Unarchive book
  Future<void> unarchiveBook(String bookId) async {
    await updateBook(bookId: bookId, isArchived: false);
  }

  // Soft delete book
  Future<void> deleteBook(String bookId) async {
    await (_database.update(
      _database.books,
    )..where((b) => b.id.equals(bookId))).write(
      BooksCompanion(
        deletedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value(AppConstants.syncStatusPending),
      ),
    );
  }

  // Get book statistics
  Future<BookStats> getBookStats(String bookId) async {
    // Get total transactions count
    final transactionsQuery = _database.select(_database.transactions)
      ..where((t) => t.bookId.equals(bookId) & t.deletedAt.isNull());
    final transactions = await transactionsQuery.get();

    // Calculate income and expense
    double totalIncome = 0;
    double totalExpense = 0;
    int incomeCount = 0;
    int expenseCount = 0;

    for (var transaction in transactions) {
      if (transaction.type == AppConstants.transactionTypeIncome) {
        totalIncome += transaction.amount;
        incomeCount++;
      } else {
        totalExpense += transaction.amount;
        expenseCount++;
      }
    }

    return BookStats(
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      balance: totalIncome - totalExpense,
      incomeCount: incomeCount,
      expenseCount: expenseCount,
      totalTransactions: transactions.length,
    );
  }

  // Check if user has any books
  Future<bool> hasBooks(String userId) async {
    final query = _database.select(_database.books)
      ..where((b) => b.userId.equals(userId) & b.deletedAt.isNull())
      ..limit(1);

    final books = await query.get();
    return books.isNotEmpty;
  }
}

// Book statistics model
class BookStats {
  final double totalIncome;
  final double totalExpense;
  final double balance;
  final int incomeCount;
  final int expenseCount;
  final int totalTransactions;

  BookStats({
    required this.totalIncome,
    required this.totalExpense,
    required this.balance,
    required this.incomeCount,
    required this.expenseCount,
    required this.totalTransactions,
  });
}

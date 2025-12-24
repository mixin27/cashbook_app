import 'package:drift/drift.dart';
import 'package:logging/logging.dart';

import '../../../config/constants/app_constants.dart';
import '../../../utils/result.dart';
import '../../../utils/uuid_generator.dart';
import '../../categories/models/category_model.dart';
import '../../contacts/models/contact_model.dart';
import '../../database/app_database.dart';
import '../../payment_methods/models/payment_mode_model.dart';
import '../models/transaction_model.dart';

class TransactionsRepository {
  final AppDatabase _database;
  final _log = Logger('TransactionsRepository');

  TransactionsRepository({required AppDatabase database})
    : _database = database;

  // Create transaction
  Future<Result<TransactionModel>> createTransaction({
    required String bookId,
    required String type,
    required double amount,
    required DateTime date,
    required String description,
    required String categoryId,
    required String paymentModeId,
    String? contactId,
    String? remarks,
  }) async {
    try {
      final transactionId = UuidGenerator.generate();
      final now = DateTime.now();

      await _database
          .into(_database.transactions)
          .insert(
            TransactionsCompanion.insert(
              id: transactionId,
              bookId: bookId,
              type: type,
              amount: amount,
              date: date,
              description: description,
              categoryId: categoryId,
              paymentModeId: paymentModeId,
              contactId: Value(contactId),
              remarks: Value(remarks),
              createdAt: now,
              updatedAt: now,
              syncStatus: const Value(AppConstants.syncStatusLocal),
              deletedAt: const Value(null),
            ),
          );

      return Result.ok(
        TransactionModel(
          id: transactionId,
          bookId: bookId,
          type: type,
          amount: amount,
          date: date,
          description: description,
          categoryId: categoryId,
          paymentModeId: paymentModeId,
          contactId: contactId,
          remarks: remarks,
          createdAt: now,
          updatedAt: now,
          syncStatus: AppConstants.syncStatusLocal,
        ),
      );
    } catch (e, stack) {
      _log.severe('Error creating transaction', e, stack);
      return Result.error(Exception(e.toString()));
    }
  }

  // Get transactions for a book
  Stream<List<TransactionWithDetails>> watchBookTransactions(String bookId) {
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
              _database.contacts.id.equalsExp(_database.transactions.contactId),
            ),
          ])
          ..where(
            _database.transactions.bookId.equals(bookId) &
                _database.transactions.deletedAt.isNull(),
          )
          ..orderBy([OrderingTerm.desc(_database.transactions.date)]);

    return query.watch().map((rows) {
      return rows.map((row) {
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
    });
  }

  // Get single transaction with details
  Future<Result<TransactionWithDetails?>> getTransactionById(
    String transactionId,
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
              _database.contacts.id.equalsExp(_database.transactions.contactId),
            ),
          ])..where(
            _database.transactions.id.equals(transactionId) &
                _database.transactions.deletedAt.isNull(),
          );

      final result = await query.getSingleOrNull();
      if (result == null) {
        return const Result.ok(null);
      }

      final transaction = result.readTable(_database.transactions);
      final category = result.readTable(_database.categories);
      final paymentMode = result.readTable(_database.paymentModes);
      final contact = result.readTableOrNull(_database.contacts);

      return Result.ok(
        TransactionWithDetails(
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
        ),
      );
    } catch (e, stack) {
      _log.severe('Error getting transaction by id', e, stack);
      return Result.error(Exception(e.toString()));
    }
  }

  // Update transaction
  Future<Result<void>> updateTransaction({
    required String transactionId,
    String? type,
    double? amount,
    DateTime? date,
    String? description,
    String? categoryId,
    String? paymentModeId,
    String? contactId,
    String? remarks,
  }) async {
    try {
      final updates = TransactionsCompanion(
        id: Value(transactionId),
        type: type != null ? Value(type) : const Value.absent(),
        amount: amount != null ? Value(amount) : const Value.absent(),
        date: date != null ? Value(date) : const Value.absent(),
        description: description != null
            ? Value(description)
            : const Value.absent(),
        categoryId: categoryId != null
            ? Value(categoryId)
            : const Value.absent(),
        paymentModeId: paymentModeId != null
            ? Value(paymentModeId)
            : const Value.absent(),
        contactId: Value(contactId),
        remarks: Value(remarks),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value(AppConstants.syncStatusPending),
      );

      await (_database.update(
        _database.transactions,
      )..where((t) => t.id.equals(transactionId))).write(updates);

      return const Result.ok(null);
    } catch (e, stack) {
      _log.severe('Error updating transaction', e, stack);
      return Result.error(Exception(e.toString()));
    }
  }

  // Delete transaction (soft delete)
  Future<Result<void>> deleteTransaction(String transactionId) async {
    try {
      await (_database.update(
        _database.transactions,
      )..where((t) => t.id.equals(transactionId))).write(
        TransactionsCompanion(
          deletedAt: Value(DateTime.now()),
          updatedAt: Value(DateTime.now()),
          syncStatus: const Value(AppConstants.syncStatusPending),
        ),
      );
      return const Result.ok(null);
    } catch (e, stack) {
      _log.severe('Error deleting transaction', e, stack);
      return Result.error(Exception(e.toString()));
    }
  }

  // Helper methods to get related data (Prefer using specific repositories instead)
  Future<Result<List<CategoryModel>>> getCategories(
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
    } catch (e, stack) {
      _log.severe('Error getting categories', e, stack);
      return Result.error(Exception(e.toString()));
    }
  }

  Future<Result<List<PaymentModeModel>>> getPaymentModes(String bookId) async {
    try {
      final query = _database.select(_database.paymentModes)
        ..where((p) => p.bookId.equals(bookId) & p.deletedAt.isNull())
        ..orderBy([(p) => OrderingTerm.asc(p.name)]);

      final paymentModes = await query.get();
      return Result.ok(
        paymentModes
            .map(
              (p) => PaymentModeModel(
                id: p.id,
                bookId: p.bookId,
                name: p.name,
                icon: p.icon,
                isDefault: p.isDefault,
              ),
            )
            .toList(),
      );
    } catch (e, stack) {
      _log.severe('Error getting payment modes', e, stack);
      return Result.error(Exception(e.toString()));
    }
  }

  Future<Result<List<ContactModel>>> getContacts(String bookId) async {
    try {
      final query = _database.select(_database.contacts)
        ..where((c) => c.bookId.equals(bookId) & c.deletedAt.isNull())
        ..orderBy([(c) => OrderingTerm.asc(c.name)]);

      final contacts = await query.get();
      return Result.ok(
        contacts
            .map(
              (c) => ContactModel(
                id: c.id,
                bookId: c.bookId,
                name: c.name,
                phone: c.phone,
                email: c.email,
                address: c.address,
              ),
            )
            .toList(),
      );
    } catch (e, stack) {
      _log.severe('Error getting contacts', e, stack);
      return Result.error(Exception(e.toString()));
    }
  }

  // Filter transactions
  Stream<List<TransactionWithDetails>> filterTransactions({
    required String bookId,
    String? type,
    String? categoryId,
    String? paymentModeId,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    final query = _database.select(_database.transactions).join([
      innerJoin(
        _database.categories,
        _database.categories.id.equalsExp(_database.transactions.categoryId),
      ),
      innerJoin(
        _database.paymentModes,
        _database.paymentModes.id.equalsExp(
          _database.transactions.paymentModeId,
        ),
      ),
      leftOuterJoin(
        _database.contacts,
        _database.contacts.id.equalsExp(_database.transactions.contactId),
      ),
    ]);

    // Build where clause
    Expression<bool> whereClause =
        _database.transactions.bookId.equals(bookId) &
        _database.transactions.deletedAt.isNull();

    if (type != null) {
      whereClause = whereClause & _database.transactions.type.equals(type);
    }
    if (categoryId != null) {
      whereClause =
          whereClause & _database.transactions.categoryId.equals(categoryId);
    }
    if (paymentModeId != null) {
      whereClause =
          whereClause &
          _database.transactions.paymentModeId.equals(paymentModeId);
    }
    if (startDate != null) {
      whereClause =
          whereClause &
          _database.transactions.date.isBiggerOrEqualValue(startDate);
    }
    if (endDate != null) {
      whereClause =
          whereClause &
          _database.transactions.date.isSmallerOrEqualValue(endDate);
    }

    query.where(whereClause);
    query.orderBy([OrderingTerm.desc(_database.transactions.date)]);

    return query.watch().map((rows) {
      return rows.map((row) {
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
    });
  }
}

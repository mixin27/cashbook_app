import 'package:drift/drift.dart';

import '../../../config/constants/app_constants.dart';
import '../../../utils/uuid_generator.dart';
import '../../categories/models/category_model.dart';
import '../../contacts/models/contact_model.dart';
import '../../database/app_database.dart';
import '../../payment_methods/models/payment_mode_model.dart';
import '../models/transaction_model.dart';

class TransactionsRepository {
  final AppDatabase _database;

  TransactionsRepository({required AppDatabase database})
    : _database = database;

  // Create transaction
  Future<TransactionModel> createTransaction({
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

    return TransactionModel(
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
    );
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
  Future<TransactionWithDetails?> getTransactionById(
    String transactionId,
  ) async {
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
    if (result == null) return null;

    final transaction = result.readTable(_database.transactions);
    final category = result.readTable(_database.categories);
    final paymentMode = result.readTable(_database.paymentModes);
    final contact = result.readTableOrNull(_database.contacts);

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
  }

  // Update transaction
  Future<void> updateTransaction({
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
    final updates = TransactionsCompanion(
      id: Value(transactionId),
      type: type != null ? Value(type) : const Value.absent(),
      amount: amount != null ? Value(amount) : const Value.absent(),
      date: date != null ? Value(date) : const Value.absent(),
      description: description != null
          ? Value(description)
          : const Value.absent(),
      categoryId: categoryId != null ? Value(categoryId) : const Value.absent(),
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
  }

  // Delete transaction (soft delete)
  Future<void> deleteTransaction(String transactionId) async {
    await (_database.update(
      _database.transactions,
    )..where((t) => t.id.equals(transactionId))).write(
      TransactionsCompanion(
        deletedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value(AppConstants.syncStatusPending),
      ),
    );
  }

  // Get categories for a book by type
  Future<List<CategoryModel>> getCategories(String bookId, String type) async {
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

  // Get payment modes for a book
  Future<List<PaymentModeModel>> getPaymentModes(String bookId) async {
    final query = _database.select(_database.paymentModes)
      ..where((p) => p.bookId.equals(bookId) & p.deletedAt.isNull())
      ..orderBy([(p) => OrderingTerm.asc(p.name)]);

    final paymentModes = await query.get();
    return paymentModes
        .map(
          (p) => PaymentModeModel(
            id: p.id,
            bookId: p.bookId,
            name: p.name,
            icon: p.icon,
            isDefault: p.isDefault,
          ),
        )
        .toList();
  }

  // Get contacts for a book
  Future<List<ContactModel>> getContacts(String bookId) async {
    final query = _database.select(_database.contacts)
      ..where((c) => c.bookId.equals(bookId) & c.deletedAt.isNull())
      ..orderBy([(c) => OrderingTerm.asc(c.name)]);

    final contacts = await query.get();
    return contacts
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
        .toList();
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

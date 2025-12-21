import 'package:drift/drift.dart';

import '../../../config/constants/app_constants.dart';
import '../../../utils/uuid_generator.dart';
import '../../categories/models/category_model.dart';
import '../../database/app_database.dart';
import '../../payment_methods/models/payment_mode_model.dart';
import '../../transactions/models/transaction_model.dart';
import '../models/contact_model.dart';

class ContactsRepository {
  final AppDatabase _database;

  ContactsRepository({required AppDatabase database}) : _database = database;

  // Watch all contacts for a book
  Stream<List<ContactModel>> watchContacts(String bookId) {
    final query = _database.select(_database.contacts)
      ..where((c) => c.bookId.equals(bookId) & c.deletedAt.isNull())
      ..orderBy([(c) => OrderingTerm.asc(c.name)]);

    return query.watch().map((rows) {
      return rows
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
    });
  }

  // Get single contact
  Future<ContactModel?> getContactById(String contactId) async {
    final query = _database.select(_database.contacts)
      ..where((c) => c.id.equals(contactId) & c.deletedAt.isNull());

    final contact = await query.getSingleOrNull();
    if (contact == null) return null;

    return ContactModel(
      id: contact.id,
      bookId: contact.bookId,
      name: contact.name,
      phone: contact.phone,
      email: contact.email,
      address: contact.address,
    );
  }

  // Create contact
  Future<ContactModel> createContact({
    required String bookId,
    required String name,
    String? phone,
    String? email,
    String? address,
  }) async {
    final contactId = UuidGenerator.generate();
    final now = DateTime.now();

    await _database
        .into(_database.contacts)
        .insert(
          ContactsCompanion.insert(
            id: contactId,
            bookId: bookId,
            name: name,
            phone: Value(phone),
            email: Value(email),
            address: Value(address),
            createdAt: now,
            updatedAt: now,
            syncStatus: const Value(AppConstants.syncStatusLocal),
            deletedAt: const Value(null),
          ),
        );

    return ContactModel(
      id: contactId,
      bookId: bookId,
      name: name,
      phone: phone,
      email: email,
      address: address,
    );
  }

  // Update contact
  Future<void> updateContact({
    required String contactId,
    String? name,
    String? phone,
    String? email,
    String? address,
  }) async {
    final updates = ContactsCompanion(
      id: Value(contactId),
      name: name != null ? Value(name) : const Value.absent(),
      phone: Value(phone),
      email: Value(email),
      address: Value(address),
      updatedAt: Value(DateTime.now()),
      syncStatus: const Value(AppConstants.syncStatusPending),
    );

    await (_database.update(
      _database.contacts,
    )..where((c) => c.id.equals(contactId))).write(updates);
  }

  // Delete contact
  Future<bool> deleteContact(String contactId) async {
    // Check if contact is used in any transactions
    final transactionCount = await _getTransactionCount(contactId);
    if (transactionCount > 0) {
      return false;
    }

    await (_database.update(
      _database.contacts,
    )..where((c) => c.id.equals(contactId))).write(
      ContactsCompanion(
        deletedAt: Value(DateTime.now()),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value(AppConstants.syncStatusPending),
      ),
    );

    return true;
  }

  Future<int> _getTransactionCount(String contactId) async {
    final query = _database.select(_database.transactions)
      ..where((t) => t.contactId.equals(contactId) & t.deletedAt.isNull());

    final count = await query.get();
    return count.length;
  }

  // Search contacts
  Future<List<ContactModel>> searchContacts(String bookId, String query) async {
    final searchQuery = _database.select(_database.contacts)
      ..where(
        (c) =>
            c.bookId.equals(bookId) &
            c.deletedAt.isNull() &
            (c.name.contains(query) |
                c.phone.contains(query) |
                c.email.contains(query)),
      )
      ..orderBy([(c) => OrderingTerm.asc(c.name)]);

    final contacts = await searchQuery.get();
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

  // Get contact transactions
  Future<List<TransactionWithDetails>> getContactTransactions(
    String contactId,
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
            innerJoin(
              _database.contacts,
              _database.contacts.id.equalsExp(_database.transactions.contactId),
            ),
          ])
          ..where(
            _database.transactions.contactId.equals(contactId) &
                _database.transactions.deletedAt.isNull(),
          )
          ..orderBy([OrderingTerm.desc(_database.transactions.date)]);

    final rows = await query.get();

    return rows.map((row) {
      final transaction = row.readTable(_database.transactions);
      final category = row.readTable(_database.categories);
      final paymentMode = row.readTable(_database.paymentModes);
      final contact = row.readTable(_database.contacts);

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
        contact: ContactModel(
          id: contact.id,
          bookId: contact.bookId,
          name: contact.name,
          phone: contact.phone,
          email: contact.email,
          address: contact.address,
        ),
      );
    }).toList();
  }

  // Get contact stats
  Future<ContactStats> getContactStats(String contactId) async {
    final transactions =
        await (_database.select(_database.transactions)..where(
              (t) => t.contactId.equals(contactId) & t.deletedAt.isNull(),
            ))
            .get();

    double totalIncome = 0;
    double totalExpense = 0;

    for (var transaction in transactions) {
      if (transaction.type == AppConstants.transactionTypeIncome) {
        totalIncome += transaction.amount;
      } else {
        totalExpense += transaction.amount;
      }
    }

    return ContactStats(
      transactionCount: transactions.length,
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      balance: totalIncome - totalExpense,
    );
  }
}

class ContactStats {
  final int transactionCount;
  final double totalIncome;
  final double totalExpense;
  final double balance;

  ContactStats({
    required this.transactionCount,
    required this.totalIncome,
    required this.totalExpense,
    required this.balance,
  });
}

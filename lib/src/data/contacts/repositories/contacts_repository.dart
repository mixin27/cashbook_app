import 'package:drift/drift.dart';
import 'package:logging/logging.dart';

import '../../../config/constants/app_constants.dart';
import '../../../utils/result.dart';
import '../../../utils/uuid_generator.dart';
import '../../categories/models/category_model.dart';
import '../../database/app_database.dart';
import '../../payment_methods/models/payment_mode_model.dart';
import '../../transactions/models/transaction_model.dart';
import '../models/contact_model.dart';

class ContactsRepository {
  final AppDatabase _database;
  final _log = Logger('ContactsRepository');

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

  // Get all contacts for a book
  Future<Result<List<ContactModel>>> getContacts(String bookId) async {
    try {
      final query = _database.select(_database.contacts)
        ..where((c) => c.bookId.equals(bookId) & c.deletedAt.isNull())
        ..orderBy([(c) => OrderingTerm.asc(c.name)]);

      final rows = await query.get();
      return Result.ok(
        rows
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

  // Get single contact
  Future<Result<ContactModel?>> getContactById(String contactId) async {
    try {
      final query = _database.select(_database.contacts)
        ..where((c) => c.id.equals(contactId) & c.deletedAt.isNull());

      final contact = await query.getSingleOrNull();
      if (contact == null) return const Result.ok(null);

      return Result.ok(
        ContactModel(
          id: contact.id,
          bookId: contact.bookId,
          name: contact.name,
          phone: contact.phone,
          email: contact.email,
          address: contact.address,
        ),
      );
    } catch (e, stack) {
      _log.severe('Error getting contact', e, stack);
      return Result.error(Exception('Failed to get contact: $e'));
    }
  }

  // Create contact
  Future<Result<ContactModel>> createContact({
    required String bookId,
    required String name,
    String? phone,
    String? email,
    String? address,
  }) async {
    try {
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

      return Result.ok(
        ContactModel(
          id: contactId,
          bookId: bookId,
          name: name,
          phone: phone,
          email: email,
          address: address,
        ),
      );
    } catch (e, stack) {
      _log.severe('Error creating contact', e, stack);
      return Result.error(Exception('Failed to create contact: $e'));
    }
  }

  // Update contact
  Future<Result<void>> updateContact({
    required String contactId,
    String? name,
    String? phone,
    String? email,
    String? address,
  }) async {
    try {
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

      return const Result.ok(null);
    } catch (e, stack) {
      _log.severe('Error updating contact', e, stack);
      return Result.error(Exception('Failed to update contact: $e'));
    }
  }

  // Delete contact
  Future<Result<bool>> deleteContact(String contactId) async {
    try {
      // Check if contact is used in any transactions
      final transactionCount = await _getTransactionCount(contactId);
      if (transactionCount > 0) {
        return const Result.ok(false);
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

      return const Result.ok(true);
    } catch (e, stack) {
      _log.severe('Error deleting contact', e, stack);
      return Result.error(Exception('Failed to delete contact: $e'));
    }
  }

  Future<int> _getTransactionCount(String contactId) async {
    final query = _database.select(_database.transactions)
      ..where((t) => t.contactId.equals(contactId) & t.deletedAt.isNull());

    final count = await query.get();
    return count.length;
  }

  // Search contacts
  Future<Result<List<ContactModel>>> searchContacts(
    String bookId,
    String query,
  ) async {
    try {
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
      _log.severe('Error searching contacts', e, stack);
      return Result.error(Exception('Failed to search contacts: $e'));
    }
  }

  // Get contact transactions
  Future<Result<List<TransactionWithDetails>>> getContactTransactions(
    String contactId,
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
              innerJoin(
                _database.contacts,
                _database.contacts.id.equalsExp(
                  _database.transactions.contactId,
                ),
              ),
            ])
            ..where(
              _database.transactions.contactId.equals(contactId) &
                  _database.transactions.deletedAt.isNull(),
            )
            ..orderBy([OrderingTerm.desc(_database.transactions.date)]);

      final rows = await query.get();

      return Result.ok(
        rows.map((row) {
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
        }).toList(),
      );
    } catch (e, stack) {
      _log.severe('Error getting contact transactions', e, stack);
      return Result.error(Exception('Failed to get transactions: $e'));
    }
  }

  // Get contact stats
  Future<Result<ContactStats>> getContactStats(String contactId) async {
    try {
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

      return Result.ok(
        ContactStats(
          transactionCount: transactions.length,
          totalIncome: totalIncome,
          totalExpense: totalExpense,
          balance: totalIncome - totalExpense,
        ),
      );
    } catch (e, stack) {
      _log.severe('Error getting contact stats', e, stack);
      return Result.error(Exception('Failed to get stats: $e'));
    }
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

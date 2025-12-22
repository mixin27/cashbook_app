import 'package:drift/drift.dart';
import 'package:logging/logging.dart';

import '../../../utils/result.dart';
import '../../categories/models/category_model.dart';
import '../../contacts/models/contact_model.dart';
import '../../database/app_database.dart';
import '../../payment_methods/models/payment_mode_model.dart';
import '../../transactions/models/transaction_model.dart';

class SearchRepository {
  final AppDatabase _database;
  final _log = Logger('SearchRepository');

  SearchRepository({required AppDatabase database}) : _database = database;

  // Search transactions
  Future<Result<List<TransactionWithDetails>>> searchTransactions({
    required String bookId,
    required String query,
  }) async {
    try {
      if (query.trim().isEmpty) {
        return const Result.ok([]);
      }

      final searchQuery = '%${query.toLowerCase()}%';

      final results =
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
              _database.transactions.bookId.equals(bookId) &
                  _database.transactions.deletedAt.isNull() &
                  (_database.transactions.description.lower().like(
                        searchQuery,
                      ) |
                      _database.transactions.remarks.lower().like(searchQuery) |
                      _database.categories.name.lower().like(searchQuery) |
                      _database.paymentModes.name.lower().like(searchQuery) |
                      _database.contacts.name.lower().like(searchQuery)),
            )
            ..orderBy([OrderingTerm.desc(_database.transactions.date)]);

      final rows = await results.get();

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
      _log.severe('Error searching transactions', e, stack);
      return Result.error(Exception(e.toString()));
    }
  }

  // Search categories
  Future<Result<List<CategoryModel>>> searchCategories({
    required String bookId,
    required String query,
  }) async {
    try {
      if (query.trim().isEmpty) {
        return const Result.ok([]);
      }

      final searchQuery = '%${query.toLowerCase()}%';

      final results = _database.select(_database.categories)
        ..where(
          (c) =>
              c.bookId.equals(bookId) &
              c.deletedAt.isNull() &
              c.name.lower().like(searchQuery),
        )
        ..orderBy([(c) => OrderingTerm.asc(c.name)]);

      final categories = await results.get();
      final categoryModels = categories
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

      return Result.ok(categoryModels);
    } catch (e, stack) {
      _log.severe('Error searching categories', e, stack);
      return Result.error(Exception(e.toString()));
    }
  }

  // Search contacts
  Future<Result<List<ContactModel>>> searchContacts({
    required String bookId,
    required String query,
  }) async {
    try {
      if (query.trim().isEmpty) {
        return const Result.ok([]);
      }

      final searchQuery = '%${query.toLowerCase()}%';

      final results = _database.select(_database.contacts)
        ..where(
          (c) =>
              c.bookId.equals(bookId) &
              c.deletedAt.isNull() &
              (c.name.lower().like(searchQuery) |
                  c.phone.lower().like(searchQuery) |
                  c.email.lower().like(searchQuery)),
        )
        ..orderBy([(c) => OrderingTerm.asc(c.name)]);

      final contacts = await results.get();
      final contactModels = contacts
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

      return Result.ok(contactModels);
    } catch (e, stack) {
      _log.severe('Error searching contacts', e, stack);
      return Result.error(Exception(e.toString()));
    }
  }

  // Search payment modes
  Future<Result<List<PaymentModeModel>>> searchPaymentModes({
    required String bookId,
    required String query,
  }) async {
    try {
      if (query.trim().isEmpty) {
        return const Result.ok([]);
      }

      final searchQuery = '%${query.toLowerCase()}%';

      final results = _database.select(_database.paymentModes)
        ..where(
          (p) =>
              p.bookId.equals(bookId) &
              p.deletedAt.isNull() &
              p.name.lower().like(searchQuery),
        )
        ..orderBy([(p) => OrderingTerm.asc(p.name)]);

      final paymentModes = await results.get();
      final paymentModeModels = paymentModes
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

      return Result.ok(paymentModeModels);
    } catch (e, stack) {
      _log.severe('Error searching payment modes', e, stack);
      return Result.error(Exception(e.toString()));
    }
  }
}

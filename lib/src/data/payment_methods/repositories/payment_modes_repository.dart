import 'package:drift/drift.dart';
import 'package:logging/logging.dart';

import '../../../config/constants/app_constants.dart';
import '../../../utils/result.dart';
import '../../../utils/uuid_generator.dart';
import '../../database/app_database.dart';
import '../models/payment_mode_model.dart';

class PaymentModesRepository {
  final AppDatabase _database;
  final _log = Logger('PaymentModesRepository');

  PaymentModesRepository({required AppDatabase database})
    : _database = database;

  // Watch all payment modes for a book
  Stream<List<PaymentModeModel>> watchPaymentModes(String bookId) {
    final query = _database.select(_database.paymentModes)
      ..where((p) => p.bookId.equals(bookId) & p.deletedAt.isNull())
      ..orderBy([(p) => OrderingTerm.asc(p.name)]);

    return query.watch().map((rows) {
      return rows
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
    });
  }

  // Get all payment modes for a book
  Future<Result<List<PaymentModeModel>>> getPaymentModes(String bookId) async {
    try {
      final query = _database.select(_database.paymentModes)
        ..where((p) => p.bookId.equals(bookId) & p.deletedAt.isNull())
        ..orderBy([(p) => OrderingTerm.asc(p.name)]);

      final rows = await query.get();
      return Result.ok(
        rows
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

  // Get single payment mode
  Future<Result<PaymentModeModel?>> getPaymentModeById(
    String paymentModeId,
  ) async {
    try {
      final query = _database.select(_database.paymentModes)
        ..where((p) => p.id.equals(paymentModeId) & p.deletedAt.isNull());

      final paymentMode = await query.getSingleOrNull();
      if (paymentMode == null) {
        return const Result.ok(null);
      }

      return Result.ok(
        PaymentModeModel(
          id: paymentMode.id,
          bookId: paymentMode.bookId,
          name: paymentMode.name,
          icon: paymentMode.icon,
          isDefault: paymentMode.isDefault,
        ),
      );
    } catch (e, stack) {
      _log.severe('Error getting payment mode by id', e, stack);
      return Result.error(Exception(e.toString()));
    }
  }

  // Create payment mode
  Future<Result<String>> createPaymentMode({
    required String bookId,
    required String name,
    required String icon,
  }) async {
    try {
      // Check for duplicates
      final exists = await paymentModeNameExists(bookId: bookId, name: name);
      if (exists) {
        return Result.error(
          Exception('Payment mode with this name already exists'),
        );
      }

      final paymentModeId = UuidGenerator.generate();
      final now = DateTime.now();

      await _database
          .into(_database.paymentModes)
          .insert(
            PaymentModesCompanion.insert(
              id: paymentModeId,
              bookId: bookId,
              name: name,
              icon: icon,
              isDefault: const Value(false),
              createdAt: now,
              updatedAt: now,
              syncStatus: const Value(AppConstants.syncStatusLocal),
              deletedAt: const Value(null),
            ),
          );

      return Result.ok(paymentModeId);
    } catch (e, stack) {
      _log.severe('Error creating payment mode', e, stack);
      return Result.error(Exception(e.toString()));
    }
  }

  // Update payment mode
  Future<Result<void>> updatePaymentMode({
    required String paymentModeId,
    String? name,
    String? icon,
    required String bookId, // Needed for duplication check
  }) async {
    try {
      if (name != null) {
        final exists = await paymentModeNameExists(
          bookId: bookId,
          name: name,
          excludePaymentModeId: paymentModeId,
        );
        if (exists) {
          return Result.error(
            Exception('Payment mode with this name already exists'),
          );
        }
      }

      final updates = PaymentModesCompanion(
        id: Value(paymentModeId),
        name: name != null ? Value(name) : const Value.absent(),
        icon: icon != null ? Value(icon) : const Value.absent(),
        updatedAt: Value(DateTime.now()),
        syncStatus: const Value(AppConstants.syncStatusPending),
      );

      await (_database.update(
        _database.paymentModes,
      )..where((p) => p.id.equals(paymentModeId))).write(updates);

      return const Result.ok(null);
    } catch (e, stack) {
      _log.severe('Error updating payment mode', e, stack);
      return Result.error(Exception(e.toString()));
    }
  }

  // Delete payment mode
  Future<Result<void>> deletePaymentMode(String paymentModeId) async {
    try {
      // Check if payment mode is used in any transactions
      final transactionCount = await _getTransactionCount(paymentModeId);
      if (transactionCount > 0) {
        return Result.error(
          Exception(
            'Cannot delete payment mode as it is used in $transactionCount transactions',
          ),
        );
      }

      await (_database.update(
        _database.paymentModes,
      )..where((p) => p.id.equals(paymentModeId))).write(
        PaymentModesCompanion(
          deletedAt: Value(DateTime.now()),
          updatedAt: Value(DateTime.now()),
          syncStatus: const Value(AppConstants.syncStatusPending),
        ),
      );

      return const Result.ok(null);
    } catch (e, stack) {
      _log.severe('Error deleting payment mode', e, stack);
      return Result.error(Exception(e.toString()));
    }
  }

  Future<int> _getTransactionCount(String paymentModeId) async {
    final query = _database.select(_database.transactions)
      ..where(
        (t) => t.paymentModeId.equals(paymentModeId) & t.deletedAt.isNull(),
      );

    final count = await query.get();
    return count.length;
  }

  // Check if name exists
  Future<bool> paymentModeNameExists({
    required String bookId,
    required String name,
    String? excludePaymentModeId,
  }) async {
    final query = _database.select(_database.paymentModes)
      ..where(
        (p) =>
            p.bookId.equals(bookId) &
            p.name.equals(name) &
            p.deletedAt.isNull(),
      );

    if (excludePaymentModeId != null) {
      query.where((p) => p.id.isNotValue(excludePaymentModeId));
    }

    final modes = await query.get();
    return modes.isNotEmpty;
  }

  // Get usage stats
  Future<Result<PaymentModeStats>> getPaymentModeStats(
    String paymentModeId,
  ) async {
    try {
      final transactions =
          await (_database.select(_database.transactions)..where(
                (t) =>
                    t.paymentModeId.equals(paymentModeId) &
                    t.deletedAt.isNull(),
              ))
              .get();

      double totalAmount = 0;
      for (var transaction in transactions) {
        totalAmount += transaction.amount;
      }

      return Result.ok(
        PaymentModeStats(
          transactionCount: transactions.length,
          totalAmount: totalAmount,
        ),
      );
    } catch (e, stack) {
      _log.severe('Error getting payment mode stats', e, stack);
      return Result.error(Exception(e.toString()));
    }
  }
}

class PaymentModeStats {
  final int transactionCount;
  final double totalAmount;

  PaymentModeStats({required this.transactionCount, required this.totalAmount});
}

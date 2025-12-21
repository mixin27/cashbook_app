import 'package:drift/drift.dart';

import '../../../config/constants/app_constants.dart';
import '../../../utils/uuid_generator.dart';
import '../../database/app_database.dart';
import '../models/payment_mode_model.dart';

class PaymentModesRepository {
  final AppDatabase _database;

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

  // Get single payment mode
  Future<PaymentModeModel?> getPaymentModeById(String paymentModeId) async {
    final query = _database.select(_database.paymentModes)
      ..where((p) => p.id.equals(paymentModeId) & p.deletedAt.isNull());

    final paymentMode = await query.getSingleOrNull();
    if (paymentMode == null) return null;

    return PaymentModeModel(
      id: paymentMode.id,
      bookId: paymentMode.bookId,
      name: paymentMode.name,
      icon: paymentMode.icon,
      isDefault: paymentMode.isDefault,
    );
  }

  // Create payment mode
  Future<PaymentModeModel> createPaymentMode({
    required String bookId,
    required String name,
    required String icon,
  }) async {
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

    return PaymentModeModel(
      id: paymentModeId,
      bookId: bookId,
      name: name,
      icon: icon,
      isDefault: false,
    );
  }

  // Update payment mode
  Future<void> updatePaymentMode({
    required String paymentModeId,
    String? name,
    String? icon,
  }) async {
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
  }

  // Delete payment mode
  Future<bool> deletePaymentMode(String paymentModeId) async {
    // Check if payment mode is used in any transactions
    final transactionCount = await _getTransactionCount(paymentModeId);
    if (transactionCount > 0) {
      return false;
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

    return true;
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
  Future<PaymentModeStats> getPaymentModeStats(String paymentModeId) async {
    final transactions =
        await (_database.select(_database.transactions)..where(
              (t) =>
                  t.paymentModeId.equals(paymentModeId) & t.deletedAt.isNull(),
            ))
            .get();

    double totalAmount = 0;
    for (var transaction in transactions) {
      totalAmount += transaction.amount;
    }

    return PaymentModeStats(
      transactionCount: transactions.length,
      totalAmount: totalAmount,
    );
  }
}

class PaymentModeStats {
  final int transactionCount;
  final double totalAmount;

  PaymentModeStats({required this.transactionCount, required this.totalAmount});
}

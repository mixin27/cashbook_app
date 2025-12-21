import 'package:flutter/material.dart';

import '../../../data/transactions/models/transaction_model.dart';
import '../../../data/transactions/repositories/transactions_repository.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

class TransactionDetailViewModel extends ChangeNotifier {
  final TransactionsRepository _repository;
  final String transactionId;

  TransactionDetailViewModel({
    required TransactionsRepository repository,
    required this.transactionId,
  }) : _repository = repository {
    loadTransactionCommand = Command0(_loadTransaction)..execute();
    deleteTransactionCommand = Command0(_deleteTransaction);
  }

  late final Command0<void> loadTransactionCommand;
  late final Command0<void> deleteTransactionCommand;

  TransactionWithDetails? _transaction;
  TransactionWithDetails? get transaction => _transaction;

  Future<Result<void>> _loadTransaction() async {
    final result = await _repository.getTransactionById(transactionId);
    return switch (result) {
      Ok<TransactionWithDetails?>(value: final data) => () {
        _transaction = data;
        notifyListeners();
        if (data == null) {
          return Result.error(Exception('Transaction not found'));
        }
        return Result.ok(null); // Explicit typing
      }(), // Invoke the closure immediately
      Error<TransactionWithDetails?>(error: final e) => Result.error(e),
    };
  }

  Future<Result<void>> _deleteTransaction() async {
    return _repository.deleteTransaction(transactionId);
  }
}

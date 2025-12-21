import 'package:flutter/material.dart';

import '../../../data/transactions/models/transaction_model.dart';
import '../../../data/transactions/repositories/transactions_repository.dart';

class TransactionDetailViewModel extends ChangeNotifier {
  final TransactionsRepository _transactionsRepository;
  final String _transactionId;

  TransactionWithDetails? _transaction;
  bool _isLoading = false;
  String? _errorMessage;

  TransactionWithDetails? get transaction => _transaction;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  TransactionDetailViewModel({
    required TransactionsRepository transactionsRepository,
    required String transactionId,
  }) : _transactionsRepository = transactionsRepository,
       _transactionId = transactionId {
    _loadTransaction();
  }

  Future<void> _loadTransaction() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _transaction = await _transactionsRepository.getTransactionById(
        _transactionId,
      );
      if (_transaction == null) {
        _errorMessage = 'Transaction not found';
      }
    } catch (e) {
      _errorMessage = 'Failed to load transaction: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteTransaction() async {
    try {
      await _transactionsRepository.deleteTransaction(_transactionId);
    } catch (e) {
      debugPrint('Error deleting transaction: $e');
      rethrow;
    }
  }

  void refresh() {
    _loadTransaction();
  }
}

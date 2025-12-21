import 'package:flutter/material.dart';

import '../../../data/payment_methods/models/payment_mode_model.dart';
import '../../../data/payment_methods/repositories/payment_modes_repository.dart';

class PaymentModesViewModel extends ChangeNotifier {
  final PaymentModesRepository _repository;
  final String bookId;

  PaymentModesViewModel({
    required PaymentModesRepository repository,
    required this.bookId,
  }) : _repository = repository;

  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  Stream<List<PaymentModeModel>> watchPaymentModes() {
    return _repository.watchPaymentModes(bookId);
  }

  Future<void> createPaymentMode({
    required String name,
    required String icon,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      // Check if name exists
      final exists = await _repository.paymentModeNameExists(
        bookId: bookId,
        name: name,
      );

      if (exists) {
        throw Exception('Payment mode with this name already exists');
      }

      await _repository.createPaymentMode(
        bookId: bookId,
        name: name,
        icon: icon,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updatePaymentMode({
    required String paymentModeId,
    String? name,
    String? icon,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      if (name != null) {
        final exists = await _repository.paymentModeNameExists(
          bookId: bookId,
          name: name,
          excludePaymentModeId: paymentModeId,
        );

        if (exists) {
          throw Exception('Payment mode with this name already exists');
        }
      }

      await _repository.updatePaymentMode(
        paymentModeId: paymentModeId,
        name: name,
        icon: icon,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      rethrow;
    }
  }

  Future<bool> deletePaymentMode(String paymentModeId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final deleted = await _repository.deletePaymentMode(paymentModeId);

      _isLoading = false;
      notifyListeners();

      return deleted;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<PaymentModeStats> getStats(String paymentModeId) async {
    return await _repository.getPaymentModeStats(paymentModeId);
  }
}

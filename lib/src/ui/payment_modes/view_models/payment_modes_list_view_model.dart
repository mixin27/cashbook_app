import 'package:flutter/material.dart';
import 'package:logging/logging.dart';

import '../../../data/payment_methods/models/payment_mode_model.dart';
import '../../../data/payment_methods/repositories/payment_modes_repository.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

class PaymentModesListViewModel extends ChangeNotifier {
  final PaymentModesRepository _repository;
  final String bookId;
  final _log = Logger('PaymentModesListViewModel');

  PaymentModesListViewModel({
    required PaymentModesRepository repository,
    required this.bookId,
  }) : _repository = repository {
    deletePaymentModeCommand = Command1(_deletePaymentMode);
  }

  late Command1<void, String> deletePaymentModeCommand;

  Stream<List<PaymentModeModel>> watchPaymentModes() {
    return _repository.watchPaymentModes(bookId);
  }

  Future<Result<void>> _deletePaymentMode(String paymentModeId) async {
    try {
      final result = await _repository.deletePaymentMode(paymentModeId);
      if (result is Error) {
        _log.warning('Failed to delete payment mode: ${result.error}');
      }
      return result;
    } catch (e) {
      _log.severe('Error deleting payment mode', e);
      return Result.error(Exception(e.toString()));
    }
  }

  Future<Result<PaymentModeStats>> getStats(String paymentModeId) {
    return _repository.getPaymentModeStats(paymentModeId);
  }
}

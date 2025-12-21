import 'package:flutter/material.dart';
import 'package:logging/logging.dart';

import '../../../data/payment_methods/models/payment_mode_model.dart';
import '../../../data/payment_methods/repositories/payment_modes_repository.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

class EditPaymentModeViewModel extends ChangeNotifier {
  final PaymentModesRepository _repository;
  final String bookId;
  final String? paymentModeId; // If null, create mode

  final _log = Logger('EditPaymentModeViewModel');

  // Form State
  String _name = '';
  String _icon = 'money'; // Default icon

  late Command0 loadPaymentModeCommand;
  late Command0 savePaymentModeCommand;

  EditPaymentModeViewModel({
    required PaymentModesRepository repository,
    required this.bookId,
    this.paymentModeId,
  }) : _repository = repository {
    loadPaymentModeCommand = Command0(_loadPaymentMode);
    savePaymentModeCommand = Command0(_savePaymentMode);
  }

  // Getters
  String get name => _name;
  String get icon => _icon;
  bool get isEditing => paymentModeId != null;

  // Setters
  void setName(String value) {
    _name = value;
    notifyListeners();
  }

  void setIcon(String value) {
    _icon = value;
    notifyListeners();
  }

  Future<Result<void>> _loadPaymentMode() async {
    if (paymentModeId == null) return const Result.ok(null);

    try {
      final result = await _repository.getPaymentModeById(paymentModeId!);
      switch (result) {
        case Ok<PaymentModeModel?>():
          final paymentMode = result.value;
          if (paymentMode != null) {
            _name = paymentMode.name;
            _icon = paymentMode.icon;
            notifyListeners();
            return const Result.ok(null);
          } else {
            return Result.error(Exception('Payment mode not found'));
          }
        case Error<PaymentModeModel?>():
          return Result.error(result.error);
      }
    } catch (e) {
      _log.severe('Error loading payment mode', e);
      return Result.error(Exception(e.toString()));
    }
  }

  Future<Result<void>> _savePaymentMode() async {
    try {
      if (isEditing) {
        final result = await _repository.updatePaymentMode(
          paymentModeId: paymentModeId!,
          bookId: bookId,
          name: _name.trim(),
          icon: _icon.trim(),
        );
        if (result is Error) {
          _log.warning('Failed to update payment mode: ${result.error}');
        }
        return result;
      } else {
        final result = await _repository.createPaymentMode(
          bookId: bookId,
          name: _name.trim(),
          icon: _icon.trim(),
        );
        switch (result) {
          case Ok():
            return const Result.ok(null);
          case Error():
            _log.warning('Failed to create payment mode: ${result.error}');
            return Result.error(result.error);
        }
      }
    } catch (e) {
      _log.severe('Error saving payment mode', e);
      return Result.error(Exception(e.toString()));
    }
  }
}

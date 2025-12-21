import 'package:flutter/material.dart';
import 'package:logging/logging.dart';

import '../../../data/contacts/repositories/contacts_repository.dart';
import '../../../data/transactions/models/transaction_model.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

class ContactDetailViewModel extends ChangeNotifier {
  final ContactsRepository _repository;
  final String contactId;
  final _log = Logger('ContactDetailViewModel');

  ContactDetailViewModel({
    required ContactsRepository repository,
    required this.contactId,
  }) : _repository = repository {
    deleteContactCommand = Command0(_deleteContact);
  }

  late Command0 deleteContactCommand;

  Future<Result<List<TransactionWithDetails>>> getTransactions() async {
    return await _repository.getContactTransactions(contactId);
  }

  Future<Result<ContactStats>> getStats() async {
    return await _repository.getContactStats(contactId);
  }

  Future<Result<void>> _deleteContact() async {
    try {
      final result = await _repository.deleteContact(contactId);
      return switch (result) {
        Ok<bool>(value: final deleted) =>
          deleted
              ? const Result.ok(null)
              : Result.error(Exception('Failed to delete contact (in use?)')),
        Error<bool>(error: final error) => Result.error(error),
      };
    } catch (e, stack) {
      _log.severe('Error deleting contact', e, stack);
      return Result.error(Exception(e.toString()));
    }
  }
}

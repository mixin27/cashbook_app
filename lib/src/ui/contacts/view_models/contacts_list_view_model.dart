import 'package:flutter/material.dart';
import 'package:logging/logging.dart';

import '../../../data/contacts/models/contact_model.dart';
import '../../../data/contacts/repositories/contacts_repository.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

class ContactsListViewModel extends ChangeNotifier {
  final ContactsRepository _repository;
  final String bookId;
  final _log = Logger('ContactsListViewModel');

  ContactsListViewModel({
    required ContactsRepository repository,
    required this.bookId,
  }) : _repository = repository {
    deleteContactCommand = Command1(_deleteContact);
    searchContactsCommand = Command1(_searchContacts);
  }

  late Command1<void, String> deleteContactCommand;
  late Command1<void, String> searchContactsCommand;

  List<ContactModel> _searchResults = [];
  List<ContactModel> get searchResults => _searchResults;

  Stream<List<ContactModel>> watchContacts() {
    return _repository.watchContacts(bookId);
  }

  Future<Result<void>> _deleteContact(String contactId) async {
    try {
      final result = await _repository.deleteContact(contactId);
      return switch (result) {
        Ok<bool>(value: final deleted) =>
          deleted
              ? const Result.ok(null)
              : Result.error(Exception('Failed to delete contact')),
        Error<bool>() => Result.error(result.error),
      };
    } catch (e, stack) {
      _log.severe('Error deleting contact', e, stack);
      return Result.error(Exception(e.toString()));
    }
  }

  Future<Result<void>> _searchContacts(String query) async {
    try {
      final result = await _repository.searchContacts(bookId, query);
      switch (result) {
        case Ok<List<ContactModel>>():
          _searchResults = result.value;
          notifyListeners();
          return const Result.ok(null);
        case Error<List<ContactModel>>():
          return Result.error(result.error);
      }
    } catch (e, stack) {
      _log.severe('Error searching contacts', e, stack);
      return Result.error(Exception(e.toString()));
    }
  }

  void clearSearch() {
    _searchResults = [];
    notifyListeners();
  }
}

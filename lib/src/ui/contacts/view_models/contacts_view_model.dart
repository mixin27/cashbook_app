import 'package:flutter/material.dart';

import '../../../data/contacts/models/contact_model.dart';
import '../../../data/contacts/repositories/contacts_repository.dart';
import '../../../data/transactions/models/transaction_model.dart';

class ContactsViewModel extends ChangeNotifier {
  final ContactsRepository _repository;
  final String bookId;

  ContactsViewModel({
    required ContactsRepository repository,
    required this.bookId,
  }) : _repository = repository;

  bool _isLoading = false;
  String? _error;
  List<ContactModel> _searchResults = [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  List<ContactModel> get searchResults => _searchResults;

  Stream<List<ContactModel>> watchContacts() {
    return _repository.watchContacts(bookId);
  }

  Future<ContactModel?> getContactById(String contactId) async {
    return await _repository.getContactById(contactId);
  }

  Future<void> createContact({
    required String name,
    String? phone,
    String? email,
    String? address,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _repository.createContact(
        bookId: bookId,
        name: name,
        phone: phone,
        email: email,
        address: address,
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

  Future<void> updateContact({
    required String contactId,
    String? name,
    String? phone,
    String? email,
    String? address,
  }) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      await _repository.updateContact(
        contactId: contactId,
        name: name,
        phone: phone,
        email: email,
        address: address,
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

  Future<bool> deleteContact(String contactId) async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final deleted = await _repository.deleteContact(contactId);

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

  Future<void> searchContacts(String query) async {
    try {
      _isLoading = true;
      notifyListeners();

      _searchResults = await _repository.searchContacts(bookId, query);

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearSearch() {
    _searchResults = [];
    notifyListeners();
  }

  Future<List<TransactionWithDetails>> getContactTransactions(
    String contactId,
  ) async {
    return await _repository.getContactTransactions(contactId);
  }

  Future<ContactStats> getStats(String contactId) async {
    return await _repository.getContactStats(contactId);
  }
}

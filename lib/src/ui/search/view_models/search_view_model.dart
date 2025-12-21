import 'package:flutter/material.dart';

import '../../../data/search/models/search_result.dart';
import '../../../data/search/repositories/search_repository.dart';

class SearchViewModel extends ChangeNotifier {
  final SearchRepository _repository;
  final String bookId;

  SearchViewModel({required SearchRepository repository, required this.bookId})
    : _repository = repository;

  bool _isSearching = false;
  String _query = '';
  SearchResults? _results;
  SearchFilter _activeFilter = SearchFilter.all;

  bool get isSearching => _isSearching;
  String get query => _query;
  SearchResults? get results => _results;
  SearchFilter get activeFilter => _activeFilter;

  Future<void> search(String query) async {
    _query = query.trim();

    if (_query.isEmpty) {
      _results = null;
      notifyListeners();
      return;
    }

    _isSearching = true;
    notifyListeners();

    try {
      final transactions = await _repository.searchTransactions(
        bookId: bookId,
        query: _query,
      );

      final categories = await _repository.searchCategories(
        bookId: bookId,
        query: _query,
      );

      final contacts = await _repository.searchContacts(
        bookId: bookId,
        query: _query,
      );

      final paymentModes = await _repository.searchPaymentModes(
        bookId: bookId,
        query: _query,
      );

      _results = SearchResults(
        transactions: transactions,
        categories: categories,
        contacts: contacts,
        paymentModes: paymentModes,
      );

      _isSearching = false;
      notifyListeners();
    } catch (e) {
      _isSearching = false;
      notifyListeners();
      rethrow;
    }
  }

  void setFilter(SearchFilter filter) {
    _activeFilter = filter;
    notifyListeners();
  }

  void clear() {
    _query = '';
    _results = null;
    _activeFilter = SearchFilter.all;
    notifyListeners();
  }
}

enum SearchFilter { all, transactions, categories, contacts, paymentModes }

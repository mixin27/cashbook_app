import 'package:flutter/material.dart';

import '../../../data/search/models/search_result.dart';
import '../../../data/search/repositories/search_repository.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

class SearchViewModel extends ChangeNotifier {
  final SearchRepository _repository;
  final String bookId;

  SearchViewModel({required SearchRepository repository, required this.bookId})
    : _repository = repository {
    searchCommand = Command1(_performSearch);
  }

  late final Command1<SearchResults?, String> searchCommand;

  String _query = '';
  SearchResults? _results;
  SearchFilter _activeFilter = SearchFilter.all;

  String get query => _query;
  SearchResults? get results => _results;
  SearchFilter get activeFilter => _activeFilter;

  Future<Result<SearchResults?>> _performSearch(String query) async {
    _query = query.trim();

    if (_query.isEmpty) {
      _results = null;
      notifyListeners();
      return const Result.ok(null);
    }

    final transactionsResult = await _repository.searchTransactions(
      bookId: bookId,
      query: _query,
    );

    final categoriesResult = await _repository.searchCategories(
      bookId: bookId,
      query: _query,
    );

    final contactsResult = await _repository.searchContacts(
      bookId: bookId,
      query: _query,
    );

    final paymentModesResult = await _repository.searchPaymentModes(
      bookId: bookId,
      query: _query,
    );

    // Check if any result is an error
    if (transactionsResult case Error(error: final e)) {
      return Result.error(e);
    }
    if (categoriesResult case Error(error: final e)) {
      return Result.error(e);
    }
    if (contactsResult case Error(error: final e)) {
      return Result.error(e);
    }
    if (paymentModesResult case Error(error: final e)) {
      return Result.error(e);
    }

    // All results are Ok, extract values
    final transactions = (transactionsResult as Ok).value;
    final categories = (categoriesResult as Ok).value;
    final contacts = (contactsResult as Ok).value;
    final paymentModes = (paymentModesResult as Ok).value;

    _results = SearchResults(
      transactions: transactions,
      categories: categories,
      contacts: contacts,
      paymentModes: paymentModes,
    );

    notifyListeners();
    return Result.ok(_results);
  }

  void search(String query) {
    searchCommand.execute(query);
  }

  void setFilter(SearchFilter filter) {
    _activeFilter = filter;
    notifyListeners();
  }

  void clear() {
    _query = '';
    _results = null;
    _activeFilter = SearchFilter.all;
    searchCommand.clearResult();
    notifyListeners();
  }
}

enum SearchFilter { all, transactions, categories, contacts, paymentModes }

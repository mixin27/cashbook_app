import 'package:flutter/material.dart';

import '../../../data/books/models/book_model.dart';
import '../../../data/books/repositories/book_repository.dart';

class BookDetailViewModel extends ChangeNotifier {
  final BooksRepository _booksRepository;
  final String _bookId;

  BookModel? _book;
  BookStats? _stats;
  bool _isLoading = false;
  String? _errorMessage;

  BookModel? get book => _book;
  BookStats? get stats => _stats;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  BookDetailViewModel({
    required BooksRepository booksRepository,
    required String bookId,
  }) : _booksRepository = booksRepository,
       _bookId = bookId;

  Future<void> loadBookDetails() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _book = await _booksRepository.getBookById(_bookId);
      if (_book == null) {
        _errorMessage = 'Book not found';
      } else {
        _stats = await _booksRepository.getBookStats(_bookId);
      }
    } catch (e) {
      _errorMessage = 'Failed to load book details: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}

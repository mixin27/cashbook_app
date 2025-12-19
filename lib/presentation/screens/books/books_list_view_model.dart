import 'package:flutter/material.dart';

import '../../../data/models/book_model.dart';
import '../../../data/repositories/books_repository.dart';

class BooksListViewModel extends ChangeNotifier {
  final BooksRepository _booksRepository;
  final String _userId;

  Stream<List<BookModel>>? _booksStream;
  bool _showArchived = false;

  Stream<List<BookModel>>? get booksStream => _booksStream;
  bool get showArchived => _showArchived;

  BooksListViewModel({
    required BooksRepository booksRepository,
    required String userId,
  }) : _booksRepository = booksRepository,
       _userId = userId {
    _loadBooks();
  }

  void _loadBooks() {
    if (_showArchived) {
      _booksStream = _booksRepository.watchUserBooks(_userId);
    } else {
      _booksStream = _booksRepository.watchActiveBooks(_userId);
    }
    notifyListeners();
  }

  // Toggle show archived books
  void toggleShowArchived() {
    _showArchived = !_showArchived;
    _loadBooks();
  }

  // Archive book command
  Future<void> archiveBook(String bookId) async {
    try {
      await _booksRepository.archiveBook(bookId);
    } catch (e) {
      debugPrint('Error archiving book: $e');
      rethrow;
    }
  }

  // Unarchive book command
  Future<void> unarchiveBook(String bookId) async {
    try {
      await _booksRepository.unarchiveBook(bookId);
    } catch (e) {
      debugPrint('Error unarchiving book: $e');
      rethrow;
    }
  }

  // Delete book command
  Future<void> deleteBook(String bookId) async {
    try {
      await _booksRepository.deleteBook(bookId);
    } catch (e) {
      debugPrint('Error deleting book: $e');
      rethrow;
    }
  }

  // Get book statistics
  Future<BookStats> getBookStats(String bookId) async {
    return await _booksRepository.getBookStats(bookId);
  }

  // Check if user has books
  Future<bool> hasBooks() async {
    return await _booksRepository.hasBooks(_userId);
  }
}

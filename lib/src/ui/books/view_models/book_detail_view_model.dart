import 'package:flutter/material.dart';

import '../../../data/books/models/book_model.dart';
import '../../../data/books/repositories/book_repository.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

class BookDetailViewModel extends ChangeNotifier {
  final BooksRepository _booksRepository;
  final String _bookId;

  BookModel? _book;
  BookStats? _stats;

  late final Command0 loadBookCommand;

  BookModel? get book => _book;
  BookStats? get stats => _stats;
  bool get isLoading => loadBookCommand.running;

  String? get errorMessage {
    if (loadBookCommand.result is Error) {
      return (loadBookCommand.result as Error).error.toString();
    }
    return null;
  }

  BookDetailViewModel({
    required BooksRepository booksRepository,
    required String bookId,
  }) : _booksRepository = booksRepository,
       _bookId = bookId {
    loadBookCommand = Command0(_loadBookDetails);
  }

  Future<Result<void>> _loadBookDetails() async {
    try {
      final bookResult = await _booksRepository.getBookById(_bookId);
      switch (bookResult) {
        case Ok<BookModel?>():
          _book = bookResult.value;
          if (_book == null) {
            return Result.error(Exception('Book not found'));
          }
        case Error<BookModel?>():
          return Result.error(bookResult.error);
      }

      final statsResult = await _booksRepository.getBookStats(_bookId);
      switch (statsResult) {
        case Ok<BookStats>():
          _stats = statsResult.value;
        case Error<BookStats>():
          // If stats fail, we can return error or just log it.
          // For now return error to show retry.
          return Result.error(statsResult.error);
      }

      return Result.ok(null);
    } catch (e) {
      return Result.error(Exception('Failed to load details: $e'));
    }
  }
}

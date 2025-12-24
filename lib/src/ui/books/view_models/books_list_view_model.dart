import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:logging/logging.dart';

import '../../../data/books/models/book_model.dart';
import '../../../data/books/repositories/book_repository.dart';
import '../../../data/user/user_repository.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

class BooksListViewModel extends ChangeNotifier {
  final BooksRepository _booksRepository;
  final UserRepository _userRepository;

  Stream<List<BookModel>>? _booksStream;
  bool _showArchived = false;

  Stream<List<BookModel>>? get booksStream => _booksStream;
  bool get showArchived => _showArchived;

  User? _user;
  User? get user => _user;

  late Command0 load;

  late Command1<void, String> archiveBookCommand;
  late Command1<void, String> unarchiveBookCommand;
  late Command1<void, String> deleteBookCommand;

  final _log = Logger('BooksListViewModel');

  BooksListViewModel({
    required BooksRepository booksRepository,
    required UserRepository userRepository,
  }) : _booksRepository = booksRepository,
       _userRepository = userRepository {
    load = Command0(_load)..execute();
    archiveBookCommand = Command1(_archiveBook);
    unarchiveBookCommand = Command1(_unarchiveBook);
    deleteBookCommand = Command1(_deleteBook);
  }

  Future<Result> _load() async {
    try {
      final userResult = await _userRepository.getUser();
      switch (userResult) {
        case Ok<User>():
          _user = userResult.value;
          _log.fine('Loaded user');
        case Error<User>():
          _log.warning('Failed to load user', userResult.error);
          return Result.error(userResult.error); // Propagate error
      }

      if (_showArchived) {
        _booksStream = _booksRepository.watchUserBooks(_user!.uid);
      } else {
        _booksStream = _booksRepository.watchActiveBooks(_user!.uid);
      }

      return Result.ok(null);
    } catch (e) {
      return Result.error(Exception(e.toString()));
    } finally {
      notifyListeners();
    }
  }

  // Toggle show archived books
  void toggleShowArchived() {
    _showArchived = !_showArchived;
    load.execute();
  }

  Future<Result<void>> _archiveBook(String bookId) async {
    try {
      final result = await _booksRepository.archiveBook(bookId);
      switch (result) {
        case Ok():
          return Result.ok(null);
        case Error():
          _log.warning('Error archiving book', result.error);
          return Result.error(result.error);
      }
    } catch (e) {
      _log.severe('Error archiving book: $e');
      return Result.error(Exception(e.toString()));
    }
  }

  Future<Result<void>> _unarchiveBook(String bookId) async {
    try {
      final result = await _booksRepository.unarchiveBook(bookId);
      switch (result) {
        case Ok():
          return Result.ok(null);
        case Error():
          _log.warning('Error unarchiving book', result.error);
          return Result.error(result.error);
      }
    } catch (e) {
      _log.severe('Error unarchiving book: $e');
      return Result.error(Exception(e.toString()));
    }
  }

  Future<Result<void>> _deleteBook(String bookId) async {
    try {
      final result = await _booksRepository.deleteBook(bookId);
      switch (result) {
        case Ok():
          return Result.ok(null);
        case Error():
          _log.warning('Error deleting book', result.error);
          return Result.error(result.error);
      }
    } catch (e) {
      _log.severe('Error deleting book: $e');
      return Result.error(Exception(e.toString()));
    }
  }

  // Get book statistics
  Future<Result<BookStats>> getBookStats(String bookId) async {
    return await _booksRepository.getBookStats(bookId);
  }

  // Check if user has books
  Future<Result<bool>> hasBooks() async {
    return await _booksRepository.hasBooks(_user!.uid);
  }
}

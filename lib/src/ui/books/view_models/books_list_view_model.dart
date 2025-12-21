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

  final _log = Logger('BooksListViewModel');

  BooksListViewModel({
    required BooksRepository booksRepository,
    required UserRepository userRepository,
  }) : _booksRepository = booksRepository,
       _userRepository = userRepository {
    load = Command0(_load)..execute();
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
      }

      if (_showArchived) {
        _booksStream = _booksRepository.watchUserBooks(_user!.uid);
      } else {
        _booksStream = _booksRepository.watchActiveBooks(_user!.uid);
      }

      return userResult;
    } finally {
      notifyListeners();
    }
  }

  // Toggle show archived books
  void toggleShowArchived() {
    _showArchived = !_showArchived;
    load.execute();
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
    return await _booksRepository.hasBooks(_user!.uid);
  }
}

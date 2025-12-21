import 'package:flutter/material.dart';

import '../../../data/books/models/book_model.dart';
import '../../../data/books/repositories/book_repository.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

class EditBookViewModel extends ChangeNotifier {
  final BooksRepository _booksRepository;
  final String _bookId;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  BookModel? _book;

  late final Command0 loadBookCommand;
  late final Command0 updateBookCommand;

  BookModel? get book => _book;

  // Expose command states
  bool get isLoadingBook => loadBookCommand.running;
  bool get isSaving => updateBookCommand.running;

  String? get errorMessage {
    if (loadBookCommand.result is Error) {
      return (loadBookCommand.result as Error).error.toString();
    }
    if (updateBookCommand.result is Error) {
      return (updateBookCommand.result as Error).error.toString();
    }
    return null;
  }

  EditBookViewModel({
    required BooksRepository booksRepository,
    required String bookId,
  }) : _booksRepository = booksRepository,
       _bookId = bookId {
    loadBookCommand = Command0(_loadBook);
    updateBookCommand = Command0(_updateBook);
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<Result<void>> _loadBook() async {
    try {
      final result = await _booksRepository.getBookById(_bookId);
      switch (result) {
        case Ok<BookModel?>():
          _book = result.value;
          if (_book != null) {
            nameController.text = _book!.name;
            descriptionController.text = _book!.description ?? '';
          }
          return Result.ok(null);
        case Error<BookModel?>():
          return Result.error(result.error);
      }
    } catch (e) {
      return Result.error(Exception('Failed to load book: $e'));
    }
  }

  // Validate form
  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a book name';
    }
    if (value.trim().length < 2) {
      return 'Book name must be at least 2 characters';
    }
    if (value.trim().length > 50) {
      return 'Book name must be less than 50 characters';
    }
    return null;
  }

  String? validateDescription(String? value) {
    if (value != null && value.trim().length > 200) {
      return 'Description must be less than 200 characters';
    }
    return null;
  }

  Future<Result<void>> _updateBook() async {
    if (!formKey.currentState!.validate()) {
      return Result.error(Exception('Invalid form'));
    }

    try {
      final result = await _booksRepository.updateBook(
        bookId: _bookId,
        name: nameController.text.trim(),
        description: descriptionController.text.trim().isEmpty
            ? null
            : descriptionController.text.trim(),
      );

      switch (result) {
        case Ok():
          return Result.ok(null);
        case Error():
          return Result.error(result.error);
      }
    } catch (e) {
      return Result.error(Exception('Failed to update book: $e'));
    }
  }
}

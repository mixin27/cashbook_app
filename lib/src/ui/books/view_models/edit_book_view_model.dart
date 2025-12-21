import 'package:flutter/material.dart';

import '../../../data/books/models/book_model.dart';
import '../../../data/books/repositories/book_repository.dart';

class EditBookViewModel extends ChangeNotifier {
  final BooksRepository _booksRepository;
  final String _bookId;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  BookModel? _book;
  bool _isLoadingBook = false;
  bool _isSaving = false;
  String? _errorMessage;

  BookModel? get book => _book;
  bool get isLoadingBook => _isLoadingBook;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  EditBookViewModel({
    required BooksRepository booksRepository,
    required String bookId,
  }) : _booksRepository = booksRepository,
       _bookId = bookId;

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> loadBook() async {
    _isLoadingBook = true;
    notifyListeners();

    try {
      _book = await _booksRepository.getBookById(_bookId);
      if (_book != null) {
        nameController.text = _book!.name;
        descriptionController.text = _book!.description ?? '';
      }
    } catch (e) {
      _errorMessage = 'Failed to load book: $e';
    } finally {
      _isLoadingBook = false;
      notifyListeners();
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

  // Update book command
  Future<bool> updateBook() async {
    if (!formKey.currentState!.validate()) {
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _booksRepository.updateBook(
        bookId: _bookId,
        name: nameController.text.trim(),
        description: descriptionController.text.trim().isEmpty
            ? null
            : descriptionController.text.trim(),
      );

      _isSaving = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update book: $e';
      _isSaving = false;
      notifyListeners();
      return false;
    }
  }
}

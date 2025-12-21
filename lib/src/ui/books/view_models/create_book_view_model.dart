import 'package:flutter/material.dart';

import '../../../data/books/repositories/book_repository.dart';

class CreateBookViewModel extends ChangeNotifier {
  final BooksRepository _booksRepository;
  final String _userId;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  CreateBookViewModel({
    required BooksRepository booksRepository,
    required String userId,
  }) : _booksRepository = booksRepository,
       _userId = userId;

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    super.dispose();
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

  // Create book command
  Future<bool> createBook() async {
    if (!formKey.currentState!.validate()) {
      return false;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _booksRepository.createBook(
        userId: _userId,
        name: nameController.text.trim(),
        description: descriptionController.text.trim().isEmpty
            ? null
            : descriptionController.text.trim(),
      );

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to create book: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}

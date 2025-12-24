import 'package:flutter/material.dart';

import '../../../data/books/repositories/book_repository.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

class CreateBookViewModel extends ChangeNotifier {
  final BooksRepository _booksRepository;
  final String _userId;

  final TextEditingController nameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  late final Command0 createBookCommand;

  CreateBookViewModel({
    required BooksRepository booksRepository,
    required String userId,
  }) : _booksRepository = booksRepository,
       _userId = userId {
    createBookCommand = Command0(_createBook);
  }

  bool get isLoading => createBookCommand.running;

  // Expose error from command
  String? get errorMessage {
    if (createBookCommand.result is Error) {
      return (createBookCommand.result as Error).error.toString();
    }
    return null;
  }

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

  Future<Result<void>> _createBook() async {
    if (!formKey.currentState!.validate()) {
      return Result.error(Exception('Invalid form'));
    }

    try {
      final result = await _booksRepository.createBook(
        userId: _userId,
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
      return Result.error(Exception('Failed to create book: $e'));
    }
  }
}

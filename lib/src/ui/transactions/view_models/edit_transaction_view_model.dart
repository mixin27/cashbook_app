import 'package:flutter/material.dart';

import '../../../config/constants/app_constants.dart';
import '../../../data/categories/models/category_model.dart';
import '../../../data/categories/repositories/category_repository.dart';
import '../../../data/contacts/models/contact_model.dart';
import '../../../data/contacts/repositories/contacts_repository.dart';
import '../../../data/payment_methods/models/payment_mode_model.dart';
import '../../../data/payment_methods/repositories/payment_modes_repository.dart';
import '../../../data/transactions/models/transaction_model.dart';
import '../../../data/transactions/repositories/transactions_repository.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

class EditTransactionViewModel extends ChangeNotifier {
  final TransactionsRepository _repository;
  final CategoriesRepository _categoriesRepository;
  final PaymentModesRepository _paymentModesRepository;
  final ContactsRepository _contactsRepository;
  final String bookId;
  final String? transactionId;

  EditTransactionViewModel({
    required TransactionsRepository repository,
    required CategoriesRepository categoriesRepository,
    required PaymentModesRepository paymentModesRepository,
    required ContactsRepository contactsRepository,
    required this.bookId,
    this.transactionId,
    String? initialType,
  }) : _repository = repository,
       _categoriesRepository = categoriesRepository,
       _paymentModesRepository = paymentModesRepository,
       _contactsRepository = contactsRepository,
       _transactionType = initialType ?? AppConstants.transactionTypeExpense {
    loadDataCommand = Command0(_loadData)..execute();
    saveTransactionCommand = Command0(_saveTransaction);
  }

  late final Command0<void> loadDataCommand;
  late final Command0<void> saveTransactionCommand;

  String _transactionType;
  DateTime _selectedDate = DateTime.now();
  CategoryModel? _selectedCategory;
  PaymentModeModel? _selectedPaymentMode;
  ContactModel? _selectedContact;

  List<CategoryModel> _categories = [];
  List<PaymentModeModel> _paymentModes = [];
  List<ContactModel> _contacts = [];

  // Form state
  String _amount = '';
  String _description = '';
  String _remarks = '';

  String get transactionType => _transactionType;
  DateTime get selectedDate => _selectedDate;
  CategoryModel? get selectedCategory => _selectedCategory;
  PaymentModeModel? get selectedPaymentMode => _selectedPaymentMode;
  ContactModel? get selectedContact => _selectedContact;
  List<CategoryModel> get categories => _categories;
  List<PaymentModeModel> get paymentModes => _paymentModes;
  List<ContactModel> get contacts => _contacts;

  String get amount => _amount;
  String get description => _description;
  String get remarks => _remarks;

  void setAmount(String value) {
    _amount = value;
    notifyListeners();
  }

  void setDescription(String value) {
    _description = value;
    notifyListeners();
  }

  void setRemarks(String value) {
    _remarks = value;
    notifyListeners();
  }

  void setTransactionType(String type) {
    if (_transactionType != type) {
      _transactionType = type;
      _selectedCategory = null;
      // Reload categories for new type.
      _loadCategories().then((_) => notifyListeners());
      notifyListeners();
    }
  }

  void setDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  void setCategory(CategoryModel? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setPaymentMode(PaymentModeModel? paymentMode) {
    _selectedPaymentMode = paymentMode;
    notifyListeners();
  }

  void setContact(ContactModel? contact) {
    _selectedContact = contact;
    notifyListeners();
  }

  Future<Result<void>> _loadData() async {
    try {
      final results = await Future.wait([
        _loadCategories(),
        _paymentModesRepository.getPaymentModes(bookId),
        _contactsRepository.getContacts(bookId),
      ]);

      // Categories loaded in _loadCategories already
      // Payment Modes
      final paymentModesResult = results[1] as Result<List<PaymentModeModel>>;
      if (paymentModesResult is Ok<List<PaymentModeModel>>) {
        _paymentModes = paymentModesResult.value;
        if (_paymentModes.isNotEmpty && _selectedPaymentMode == null) {
          _selectedPaymentMode = _paymentModes.first; // Default
        }
      }

      // Contacts
      final contactsResult = results[2] as Result<List<ContactModel>>;
      if (contactsResult is Ok<List<ContactModel>>) {
        _contacts = contactsResult.value;
      }

      // If editing, load transaction details
      if (transactionId != null) {
        final transactionResult = await _repository.getTransactionById(
          transactionId!,
        );
        if (transactionResult is Ok<TransactionWithDetails?>) {
          final details = transactionResult.value;
          if (details != null) {
            final t = details.transaction;
            _amount = t.amount.toString();
            _description = t.description;
            _remarks = t.remarks ?? '';
            _selectedDate = t.date;
            _transactionType = t.type;

            // We might need to reload categories if type changed
            await _loadCategories();

            _selectedCategory =
                _categories.where((c) => c.id == t.categoryId).firstOrNull ??
                _categories.firstOrNull;
            _selectedPaymentMode =
                _paymentModes
                    .where((p) => p.id == t.paymentModeId)
                    .firstOrNull ??
                _paymentModes.firstOrNull;
            if (t.contactId != null) {
              _selectedContact = _contacts
                  .where((c) => c.id == t.contactId)
                  .firstOrNull;
            }
          } else {
            return Result.error(Exception('Transaction not found'));
          }
        } else if (transactionResult is Error<TransactionWithDetails?>) {
          return Result.error(transactionResult.error);
        }
      } else {
        // Auto-select first payment mode if enabled (already done above)
        if (_categories.isNotEmpty && _selectedCategory == null) {
          _selectedCategory = _categories.first;
        }
      }

      return const Result.ok(null);
    } catch (e) {
      return Result.error(Exception(e.toString()));
    }
  }

  Future<Result<void>> _loadCategories() async {
    final categoryResult = await _categoriesRepository.getCategoriesByType(
      bookId,
      _transactionType,
    );
    if (categoryResult is Ok<List<CategoryModel>>) {
      _categories = categoryResult.value;
    }
    return const Result.ok(null);
  }

  Future<Result<void>> _saveTransaction() async {
    if (_selectedCategory == null) {
      return Result.error(Exception('Please select a category'));
    }
    if (_selectedPaymentMode == null) {
      return Result.error(Exception('Please select a payment mode'));
    }

    final amountVal = double.tryParse(_amount);
    if (amountVal == null || amountVal <= 0) {
      return Result.error(Exception('Invalid amount'));
    }

    if (transactionId == null) {
      return _repository
          .createTransaction(
            bookId: bookId,
            type: _transactionType,
            amount: amountVal,
            date: _selectedDate,
            description: _description,
            categoryId: _selectedCategory!.id,
            paymentModeId: _selectedPaymentMode!.id,
            contactId: _selectedContact?.id,
            remarks: _remarks.isEmpty ? null : _remarks,
          )
          .then(
            (result) => switch (result) {
              Ok() => const Result.ok(null),
              Error(error: final e) => Result.error(e),
            },
          );
    } else {
      return _repository.updateTransaction(
        transactionId: transactionId!,
        type: _transactionType,
        amount: amountVal,
        date: _selectedDate,
        description: _description,
        categoryId: _selectedCategory!.id,
        paymentModeId: _selectedPaymentMode!.id,
        contactId: _selectedContact?.id,
        remarks: _remarks.isEmpty ? null : _remarks,
      );
    }
  }
}

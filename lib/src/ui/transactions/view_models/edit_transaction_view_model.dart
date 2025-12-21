import 'package:flutter/material.dart';

import '../../../config/constants/app_constants.dart';
import '../../../data/categories/models/category_model.dart';
import '../../../data/contacts/models/contact_model.dart';
import '../../../data/payment_methods/models/payment_mode_model.dart';
import '../../../data/transactions/models/transaction_model.dart';
import '../../../data/transactions/repositories/transactions_repository.dart';

class EditTransactionViewModel extends ChangeNotifier {
  final TransactionsRepository _transactionsRepository;
  final String _transactionId;

  final TextEditingController amountController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController remarksController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  TransactionWithDetails? _originalTransaction;
  String _transactionType = AppConstants.transactionTypeExpense;
  DateTime _selectedDate = DateTime.now();
  CategoryModel? _selectedCategory;
  PaymentModeModel? _selectedPaymentMode;
  ContactModel? _selectedContact;

  List<CategoryModel> _categories = [];
  List<PaymentModeModel> _paymentModes = [];
  List<ContactModel> _contacts = [];

  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;

  TransactionWithDetails? get originalTransaction => _originalTransaction;
  String get transactionType => _transactionType;
  DateTime get selectedDate => _selectedDate;
  CategoryModel? get selectedCategory => _selectedCategory;
  PaymentModeModel? get selectedPaymentMode => _selectedPaymentMode;
  ContactModel? get selectedContact => _selectedContact;
  List<CategoryModel> get categories => _categories;
  List<PaymentModeModel> get paymentModes => _paymentModes;
  List<ContactModel> get contacts => _contacts;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  EditTransactionViewModel({
    required TransactionsRepository transactionsRepository,
    required String transactionId,
  }) : _transactionsRepository = transactionsRepository,
       _transactionId = transactionId {
    _loadTransaction();
  }

  @override
  void dispose() {
    amountController.dispose();
    descriptionController.dispose();
    remarksController.dispose();
    super.dispose();
  }

  Future<void> _loadTransaction() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _originalTransaction = await _transactionsRepository.getTransactionById(
        _transactionId,
      );

      if (_originalTransaction == null) {
        _errorMessage = 'Transaction not found';
        _isLoading = false;
        notifyListeners();
        return;
      }

      // Populate form fields
      final transaction = _originalTransaction!.transaction;
      amountController.text = transaction.amount.toString();
      descriptionController.text = transaction.description;
      remarksController.text = transaction.remarks ?? '';
      _transactionType = transaction.type;
      _selectedDate = transaction.date;

      // Load related data
      await Future.wait([
        _loadCategories(),
        _loadPaymentModes(),
        _loadContacts(),
      ]);

      // Set selected values
      _selectedCategory = _categories.firstWhere(
        (c) => c.id == transaction.categoryId,
        orElse: () => _categories.first,
      );
      _selectedPaymentMode = _paymentModes.firstWhere(
        (p) => p.id == transaction.paymentModeId,
        orElse: () => _paymentModes.first,
      );
      if (transaction.contactId != null) {
        _selectedContact = _contacts.firstWhere(
          (c) => c.id == transaction.contactId,
          orElse: () => _contacts.first,
        );
      }
    } catch (e) {
      _errorMessage = 'Failed to load transaction: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadCategories() async {
    if (_originalTransaction == null) return;

    _categories = await _transactionsRepository.getCategories(
      _originalTransaction!.transaction.bookId,
      _transactionType,
    );
  }

  Future<void> _loadPaymentModes() async {
    if (_originalTransaction == null) return;

    _paymentModes = await _transactionsRepository.getPaymentModes(
      _originalTransaction!.transaction.bookId,
    );
  }

  Future<void> _loadContacts() async {
    if (_originalTransaction == null) return;

    _contacts = await _transactionsRepository.getContacts(
      _originalTransaction!.transaction.bookId,
    );
  }

  void setTransactionType(String type) {
    if (_transactionType != type) {
      _transactionType = type;
      _selectedCategory = null;
      _loadCategories();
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

  String? validateAmount(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter an amount';
    }
    final amount = double.tryParse(value.trim());
    if (amount == null) {
      return 'Please enter a valid number';
    }
    if (amount <= 0) {
      return 'Amount must be greater than 0';
    }
    return null;
  }

  String? validateDescription(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a description';
    }
    if (value.trim().length < 3) {
      return 'Description must be at least 3 characters';
    }
    return null;
  }

  Future<bool> updateTransaction() async {
    if (!formKey.currentState!.validate()) {
      return false;
    }

    if (_selectedCategory == null) {
      _errorMessage = 'Please select a category';
      notifyListeners();
      return false;
    }

    if (_selectedPaymentMode == null) {
      _errorMessage = 'Please select a payment mode';
      notifyListeners();
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _transactionsRepository.updateTransaction(
        transactionId: _transactionId,
        type: _transactionType,
        amount: double.parse(amountController.text.trim()),
        date: _selectedDate,
        description: descriptionController.text.trim(),
        categoryId: _selectedCategory!.id,
        paymentModeId: _selectedPaymentMode!.id,
        contactId: _selectedContact?.id,
        remarks: remarksController.text.trim().isEmpty
            ? null
            : remarksController.text.trim(),
      );

      _isSaving = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update transaction: $e';
      _isSaving = false;
      notifyListeners();
      return false;
    }
  }
}

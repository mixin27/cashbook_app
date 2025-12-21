import 'package:flutter/material.dart';

import '../../../config/constants/app_constants.dart';
import '../../../data/categories/models/category_model.dart';
import '../../../data/contacts/models/contact_model.dart';
import '../../../data/payment_methods/models/payment_mode_model.dart';
import '../../../data/transactions/repositories/transactions_repository.dart';

class AddTransactionViewModel extends ChangeNotifier {
  final TransactionsRepository _transactionsRepository;
  final String _bookId;

  final TextEditingController amountController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController remarksController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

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

  AddTransactionViewModel({
    required TransactionsRepository transactionsRepository,
    required String bookId,
    String? initialType,
  }) : _transactionsRepository = transactionsRepository,
       _bookId = bookId {
    if (initialType != null) {
      _transactionType = initialType;
    }
    _loadData();
  }

  @override
  void dispose() {
    amountController.dispose();
    descriptionController.dispose();
    remarksController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Load categories, payment modes, and contacts
      await Future.wait([
        _loadCategories(),
        _loadPaymentModes(),
        _loadContacts(),
      ]);
    } catch (e) {
      _errorMessage = 'Failed to load data: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadCategories() async {
    _categories = await _transactionsRepository.getCategories(
      _bookId,
      _transactionType,
    );

    // Auto-select first category if available
    if (_categories.isNotEmpty && _selectedCategory == null) {
      _selectedCategory = _categories.first;
    }
  }

  Future<void> _loadPaymentModes() async {
    _paymentModes = await _transactionsRepository.getPaymentModes(_bookId);

    // Auto-select first payment mode if available
    if (_paymentModes.isNotEmpty && _selectedPaymentMode == null) {
      _selectedPaymentMode = _paymentModes.first;
    }
  }

  Future<void> _loadContacts() async {
    _contacts = await _transactionsRepository.getContacts(_bookId);
  }

  void setTransactionType(String type) {
    if (_transactionType != type) {
      _transactionType = type;
      _selectedCategory = null; // Reset category when type changes
      _loadCategories(); // Reload categories for new type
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

  Future<bool> saveTransaction() async {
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
      await _transactionsRepository.createTransaction(
        bookId: _bookId,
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
      _errorMessage = 'Failed to save transaction: $e';
      _isSaving = false;
      notifyListeners();
      return false;
    }
  }
}

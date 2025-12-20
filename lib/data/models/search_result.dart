import 'category_model.dart';
import 'contact_model.dart';
import 'payment_method_model.dart';
import 'transaction_model.dart';

class SearchResults {
  final List<TransactionWithDetails> transactions;
  final List<CategoryModel> categories;
  final List<ContactModel> contacts;
  final List<PaymentModeModel> paymentModes;

  SearchResults({
    required this.transactions,
    required this.categories,
    required this.contacts,
    required this.paymentModes,
  });

  bool get isEmpty =>
      transactions.isEmpty &&
      categories.isEmpty &&
      contacts.isEmpty &&
      paymentModes.isEmpty;

  int get totalCount =>
      transactions.length +
      categories.length +
      contacts.length +
      paymentModes.length;
}

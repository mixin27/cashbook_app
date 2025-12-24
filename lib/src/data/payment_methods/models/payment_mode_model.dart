class PaymentModeModel {
  final String id;
  final String bookId;
  final String name;
  final String icon;
  final bool isDefault;

  PaymentModeModel({
    required this.id,
    required this.bookId,
    required this.name,
    required this.icon,
    required this.isDefault,
  });
}

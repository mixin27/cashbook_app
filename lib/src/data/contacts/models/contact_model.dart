class ContactModel {
  final String id;
  final String bookId;
  final String name;
  final String? phone;
  final String? email;
  final String? address;

  ContactModel({
    required this.id,
    required this.bookId,
    required this.name,
    this.phone,
    this.email,
    this.address,
  });
}

class CategoryModel {
  final String id;
  final String bookId;
  final String name;
  final String icon;
  final int color;
  final String type;
  final bool isDefault;

  CategoryModel({
    required this.id,
    required this.bookId,
    required this.name,
    required this.icon,
    required this.color,
    required this.type,
    required this.isDefault,
  });
}

class BookModel {
  final String id;
  final String userId;
  final String name;
  final String? description;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String syncStatus;

  BookModel({
    required this.id,
    required this.userId,
    required this.name,
    this.description,
    required this.isArchived,
    required this.createdAt,
    required this.updatedAt,
    required this.syncStatus,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'description': description,
      'isArchived': isArchived,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'syncStatus': syncStatus,
    };
  }

  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      isArchived: json['isArchived'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      syncStatus: json['syncStatus'] as String,
    );
  }

  BookModel copyWith({
    String? id,
    String? userId,
    String? name,
    String? description,
    bool? isArchived,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? syncStatus,
  }) {
    return BookModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      description: description ?? this.description,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }
}

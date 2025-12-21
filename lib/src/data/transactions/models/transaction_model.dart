import '../../categories/models/category_model.dart';
import '../../contacts/models/contact_model.dart';
import '../../payment_methods/models/payment_mode_model.dart';

class TransactionModel {
  final String id;
  final String bookId;
  final String type; // income/expense
  final double amount;
  final DateTime date;
  final String description;
  final String categoryId;
  final String paymentModeId;
  final String? contactId;
  final String? remarks;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String syncStatus;

  TransactionModel({
    required this.id,
    required this.bookId,
    required this.type,
    required this.amount,
    required this.date,
    required this.description,
    required this.categoryId,
    required this.paymentModeId,
    this.contactId,
    this.remarks,
    required this.createdAt,
    required this.updatedAt,
    required this.syncStatus,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'bookId': bookId,
      'type': type,
      'amount': amount,
      'date': date.toIso8601String(),
      'description': description,
      'categoryId': categoryId,
      'paymentModeId': paymentModeId,
      'contactId': contactId,
      'remarks': remarks,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'syncStatus': syncStatus,
    };
  }

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] as String,
      bookId: json['bookId'] as String,
      type: json['type'] as String,
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
      description: json['description'] as String,
      categoryId: json['categoryId'] as String,
      paymentModeId: json['paymentModeId'] as String,
      contactId: json['contactId'] as String?,
      remarks: json['remarks'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      syncStatus: json['syncStatus'] as String,
    );
  }

  TransactionModel copyWith({
    String? id,
    String? bookId,
    String? type,
    double? amount,
    DateTime? date,
    String? description,
    String? categoryId,
    String? paymentModeId,
    String? contactId,
    String? remarks,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? syncStatus,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      bookId: bookId ?? this.bookId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      description: description ?? this.description,
      categoryId: categoryId ?? this.categoryId,
      paymentModeId: paymentModeId ?? this.paymentModeId,
      contactId: contactId ?? this.contactId,
      remarks: remarks ?? this.remarks,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }
}

/// Transaction with related data (for display)
class TransactionWithDetails {
  final TransactionModel transaction;
  final CategoryModel category;
  final PaymentModeModel paymentMode;
  final ContactModel? contact;

  TransactionWithDetails({
    required this.transaction,
    required this.category,
    required this.paymentMode,
    this.contact,
  });
}

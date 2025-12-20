class TransactionFilters {
  final String? type;
  final String? categoryId;
  final String? paymentModeId;
  final DateTime? startDate;
  final DateTime? endDate;

  TransactionFilters({
    this.type,
    this.categoryId,
    this.paymentModeId,
    this.startDate,
    this.endDate,
  });

  bool get hasActiveFilters =>
      type != null ||
      categoryId != null ||
      paymentModeId != null ||
      startDate != null ||
      endDate != null;

  int get activeFilterCount {
    int count = 0;
    if (type != null) count++;
    if (categoryId != null) count++;
    if (paymentModeId != null) count++;
    if (startDate != null || endDate != null) count++;
    return count;
  }

  TransactionFilters copyWith({
    String? type,
    String? categoryId,
    String? paymentModeId,
    DateTime? startDate,
    DateTime? endDate,
    bool clearType = false,
    bool clearCategory = false,
    bool clearPaymentMode = false,
    bool clearDateRange = false,
  }) {
    return TransactionFilters(
      type: clearType ? null : (type ?? this.type),
      categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
      paymentModeId: clearPaymentMode
          ? null
          : (paymentModeId ?? this.paymentModeId),
      startDate: clearDateRange ? null : (startDate ?? this.startDate),
      endDate: clearDateRange ? null : (endDate ?? this.endDate),
    );
  }

  TransactionFilters clear() {
    return TransactionFilters();
  }

  @override
  String toString() {
    return 'TransactionFilters(type: $type, categoryId: $categoryId, paymentModeId: $paymentModeId, startDate: $startDate, endDate: $endDate)';
  }
}

class AdvancedTransactionFilters {
  final String? type;
  final List<String>? categoryIds;
  final List<String>? paymentModeIds;
  final List<String>? contactIds;
  final DateTime? startDate;
  final DateTime? endDate;
  final double? minAmount;
  final double? maxAmount;
  final String? searchQuery;
  final TransactionSortBy sortBy;
  final SortOrder sortOrder;

  AdvancedTransactionFilters({
    this.type,
    this.categoryIds,
    this.paymentModeIds,
    this.contactIds,
    this.startDate,
    this.endDate,
    this.minAmount,
    this.maxAmount,
    this.searchQuery,
    this.sortBy = TransactionSortBy.date,
    this.sortOrder = SortOrder.descending,
  });

  bool get hasActiveFilters =>
      type != null ||
      (categoryIds != null && categoryIds!.isNotEmpty) ||
      (paymentModeIds != null && paymentModeIds!.isNotEmpty) ||
      (contactIds != null && contactIds!.isNotEmpty) ||
      startDate != null ||
      endDate != null ||
      minAmount != null ||
      maxAmount != null ||
      (searchQuery != null && searchQuery!.isNotEmpty);

  int get activeFilterCount {
    int count = 0;
    if (type != null) count++;
    if (categoryIds != null && categoryIds!.isNotEmpty) count++;
    if (paymentModeIds != null && paymentModeIds!.isNotEmpty) count++;
    if (contactIds != null && contactIds!.isNotEmpty) count++;
    if (startDate != null || endDate != null) count++;
    if (minAmount != null || maxAmount != null) count++;
    if (searchQuery != null && searchQuery!.isNotEmpty) count++;
    return count;
  }

  AdvancedTransactionFilters copyWith({
    String? type,
    List<String>? categoryIds,
    List<String>? paymentModeIds,
    List<String>? contactIds,
    DateTime? startDate,
    DateTime? endDate,
    double? minAmount,
    double? maxAmount,
    String? searchQuery,
    TransactionSortBy? sortBy,
    SortOrder? sortOrder,
    bool clearType = false,
    bool clearCategories = false,
    bool clearPaymentModes = false,
    bool clearContacts = false,
    bool clearDateRange = false,
    bool clearAmountRange = false,
    bool clearSearch = false,
  }) {
    return AdvancedTransactionFilters(
      type: clearType ? null : (type ?? this.type),
      categoryIds: clearCategories ? null : (categoryIds ?? this.categoryIds),
      paymentModeIds: clearPaymentModes
          ? null
          : (paymentModeIds ?? this.paymentModeIds),
      contactIds: clearContacts ? null : (contactIds ?? this.contactIds),
      startDate: clearDateRange ? null : (startDate ?? this.startDate),
      endDate: clearDateRange ? null : (endDate ?? this.endDate),
      minAmount: clearAmountRange ? null : (minAmount ?? this.minAmount),
      maxAmount: clearAmountRange ? null : (maxAmount ?? this.maxAmount),
      searchQuery: clearSearch ? null : (searchQuery ?? this.searchQuery),
      sortBy: sortBy ?? this.sortBy,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  AdvancedTransactionFilters clear() {
    return AdvancedTransactionFilters();
  }
}

enum TransactionSortBy { date, amount, description, category }

enum SortOrder { ascending, descending }

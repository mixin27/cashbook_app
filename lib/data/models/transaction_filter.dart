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

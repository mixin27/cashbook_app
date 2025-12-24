class ExportConfig {
  final DateTime? startDate;
  final DateTime? endDate;
  final String? transactionType; // income/expense/null for all
  final String? categoryId;
  final List<String> selectedFields;
  final bool includeSummary;
  final bool includeCharts; // For PDF only

  ExportConfig({
    this.startDate,
    this.endDate,
    this.transactionType,
    this.categoryId,
    required this.selectedFields,
    this.includeSummary = true,
    this.includeCharts = true,
  });

  ExportConfig copyWith({
    DateTime? startDate,
    DateTime? endDate,
    String? transactionType,
    String? categoryId,
    List<String>? selectedFields,
    bool? includeSummary,
    bool? includeCharts,
  }) {
    return ExportConfig(
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      transactionType: transactionType ?? this.transactionType,
      categoryId: categoryId ?? this.categoryId,
      selectedFields: selectedFields ?? this.selectedFields,
      includeSummary: includeSummary ?? this.includeSummary,
      includeCharts: includeCharts ?? this.includeCharts,
    );
  }

  // Default fields
  static const List<String> allFields = [
    'date',
    'type',
    'amount',
    'category',
    'paymentMode',
    'contact',
    'description',
    'remarks',
  ];

  static const List<String> defaultFields = [
    'date',
    'type',
    'amount',
    'category',
    'description',
  ];
}

// Field labels for display
class ExportFieldLabels {
  static const Map<String, String> labels = {
    'date': 'Date',
    'type': 'Type',
    'amount': 'Amount',
    'category': 'Category',
    'paymentMode': 'Payment Mode',
    'contact': 'Contact',
    'description': 'Description',
    'remarks': 'Remarks',
  };

  static String getLabel(String field) {
    return labels[field] ?? field;
  }
}

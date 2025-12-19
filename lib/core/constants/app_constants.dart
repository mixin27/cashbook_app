class AppConstants {
  // App Info
  static const String appName = 'CashBook';
  static const String appVersion = '1.0.0';

  // Default Book
  static const String defaultBookName = 'Personal';
  static const String defaultBookDescription = 'Personal finance tracking';

  // Sync Status
  static const String syncStatusLocal = 'local';
  static const String syncStatusSynced = 'synced';
  static const String syncStatusPending = 'pending';
  static const String syncStatusConflict = 'conflict';

  // Transaction Types
  static const String transactionTypeIncome = 'income';
  static const String transactionTypeExpense = 'expense';

  // Default Categories for Income
  static const List<Map<String, dynamic>> defaultIncomeCategories = [
    {'name': 'Salary', 'icon': '💼', 'color': 0xFF4CAF50},
    {'name': 'Business', 'icon': '🏢', 'color': 0xFF2196F3},
    {'name': 'Investment', 'icon': '📈', 'color': 0xFF9C27B0},
    {'name': 'Gift', 'icon': '🎁', 'color': 0xFFFF9800},
    {'name': 'Other Income', 'icon': '💰', 'color': 0xFF795548},
  ];

  // Default Categories for Expense
  static const List<Map<String, dynamic>> defaultExpenseCategories = [
    {'name': 'Food & Dining', 'icon': '🍽️', 'color': 0xFFFF5722},
    {'name': 'Transportation', 'icon': '🚗', 'color': 0xFF3F51B5},
    {'name': 'Shopping', 'icon': '🛒', 'color': 0xFFE91E63},
    {'name': 'Entertainment', 'icon': '🎬', 'color': 0xFF9C27B0},
    {'name': 'Bills & Utilities', 'icon': '📄', 'color': 0xFF607D8B},
    {'name': 'Healthcare', 'icon': '🏥', 'color': 0xFFF44336},
    {'name': 'Education', 'icon': '📚', 'color': 0xFF00BCD4},
    {'name': 'Rent', 'icon': '🏠', 'color': 0xFF8BC34A},
    {'name': 'Travel', 'icon': '✈️', 'color': 0xFF03A9F4},
    {'name': 'Other Expense', 'icon': '💸', 'color': 0xFF9E9E9E},
  ];

  // Default Payment Modes
  static const List<Map<String, dynamic>> defaultPaymentModes = [
    {'name': 'Cash', 'icon': '💵'},
    {'name': 'Credit Card', 'icon': '💳'},
    {'name': 'Debit Card', 'icon': '💳'},
    {'name': 'UPI', 'icon': '📱'},
    {'name': 'Bank Transfer', 'icon': '🏦'},
    {'name': 'Online Payment', 'icon': '💻'},
    {'name': 'Cheque', 'icon': '📝'},
    {'name': 'Other', 'icon': '💰'},
  ];

  // Recurring Frequencies
  static const String recurringDaily = 'daily';
  static const String recurringWeekly = 'weekly';
  static const String recurringMonthly = 'monthly';
  static const String recurringYearly = 'yearly';

  static const List<String> recurringFrequencies = [
    recurringDaily,
    recurringWeekly,
    recurringMonthly,
    recurringYearly,
  ];

  // Date Formats
  static const String dateFormat = 'dd MMM yyyy';
  static const String dateTimeFormat = 'dd MMM yyyy, hh:mm a';
  static const String backupDateFormat = 'yyyy-MM-dd_HH-mm-ss';

  // Backup
  static const String backupFilePrefix = 'cashbook_backup_';
  static const String backupFileExtension = '.json';
  static const String googleDriveFolderName = 'CashBook Backups';

  // Preferences Keys
  static const String prefThemeMode = 'theme_mode';
  static const String prefUseBiometric = 'use_biometric';
  static const String prefAutoBackup = 'auto_backup';
  static const String prefBackupFrequency = 'backup_frequency';
  static const String prefLastBackupDate = 'last_backup_date';

  // Attachment
  static const int maxAttachmentSizeMB = 10;
  static const int maxAttachmentSizeBytes = maxAttachmentSizeMB * 1024 * 1024;
  static const List<String> allowedImageExtensions = [
    'jpg',
    'jpeg',
    'png',
    'gif',
    'webp',
  ];
  static const List<String> allowedDocumentExtensions = ['pdf'];

  // Export Fields
  static const List<String> exportFields = [
    'date',
    'type',
    'amount',
    'category',
    'paymentMode',
    'contact',
    'description',
    'remarks',
    'balance',
  ];
}

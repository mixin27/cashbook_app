import 'package:intl/intl.dart';

import '../config/constants/app_constants.dart';

class DateFormatter {
  static String format(DateTime date, {String? pattern}) {
    return DateFormat(pattern ?? AppConstants.dateFormat).format(date);
  }

  static String formatDateTime(DateTime date) {
    return DateFormat(AppConstants.dateTimeFormat).format(date);
  }

  static String formatForBackup(DateTime date) {
    return DateFormat(AppConstants.backupDateFormat).format(date);
  }

  static String formatRelative(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return format(date);
    }
  }
}

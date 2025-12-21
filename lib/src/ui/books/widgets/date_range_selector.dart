import 'package:flutter/material.dart';

import '../view_models/book_dashboard_view_model.dart';
import 'range_chip.dart';

class DateRangeSelector extends StatelessWidget {
  final DateRange selectedRange;
  final Function(DateRange) onRangeChanged;

  const DateRangeSelector({
    super.key,
    required this.selectedRange,
    required this.onRangeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          RangeChip(
            label: '7 Days',
            isSelected: selectedRange == DateRange.week,
            onTap: () => onRangeChanged(DateRange.week),
          ),
          const SizedBox(width: 8),
          RangeChip(
            label: 'This Month',
            isSelected: selectedRange == DateRange.month,
            onTap: () => onRangeChanged(DateRange.month),
          ),
          const SizedBox(width: 8),
          RangeChip(
            label: 'This Year',
            isSelected: selectedRange == DateRange.year,
            onTap: () => onRangeChanged(DateRange.year),
          ),
          const SizedBox(width: 8),
          RangeChip(
            label: 'All Time',
            isSelected: selectedRange == DateRange.all,
            onTap: () => onRangeChanged(DateRange.all),
          ),
        ],
      ),
    );
  }
}

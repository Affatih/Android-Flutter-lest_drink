import 'package:flutter/material.dart';
import 'package:date_picker_timeline/date_picker_timeline.dart';
import 'package:sizer/sizer.dart';
import 'package:easy_localization/easy_localization.dart';

/// Horizontal date picker widget for quick navigation between days
class DatePickerWidget extends StatelessWidget {
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateChange;

  const DatePickerWidget({
    super.key,
    required this.selectedDate,
    required this.onDateChange,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: 12.h,
      padding: EdgeInsets.symmetric(vertical: 1.h),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.12),
            width: 1,
          ),
        ),
      ),
      child: DatePicker(
        DateTime.now().subtract(const Duration(days: 365)),
        initialSelectedDate: selectedDate,
        selectionColor: theme.colorScheme.primary,
        selectedTextColor: theme.colorScheme.onPrimary,

        locale: context.locale.toString(),

        dateTextStyle: theme.textTheme.bodyMedium!.copyWith(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
        ),
        dayTextStyle: theme.textTheme.labelSmall!.copyWith(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
        ),
        monthTextStyle: theme.textTheme.labelSmall!.copyWith(
          color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
        ),
        onDateChange: onDateChange,
        daysCount: 365,
        height: 10.h,
        width: 15.w,
      ),
    );
  }
}

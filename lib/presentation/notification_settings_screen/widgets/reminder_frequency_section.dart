import 'package:flutter/material.dart';
import 'package:lets_drink/widgets/custom_icon_widget.dart';
import 'package:sizer/sizer.dart';
import 'package:easy_localization/easy_localization.dart';


/// Widget for configuring reminder frequency with preset and custom options
class ReminderFrequencySection extends StatelessWidget {
  final bool enabled;
  final String selectedFrequency;
  final TimeOfDay customReminderTime;
  final ValueChanged<String> onFrequencyChanged;
  final ValueChanged<TimeOfDay> onCustomTimeChanged;

  const ReminderFrequencySection({
    super.key,
    required this.enabled,
    required this.selectedFrequency,
    required this.customReminderTime,
    required this.onFrequencyChanged,
    required this.onCustomTimeChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CustomIconWidget(
                iconName: 'schedule',
                color: enabled
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant.withValues(
                        alpha: 0.38,
                      ),
                size: 20,
              ),
              SizedBox(width: 2.w),
              Text(
                'reminder_frequency_title'.tr(),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: enabled
                      ? theme.colorScheme.onSurface
                      : theme.colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.38,
                        ),
                ),
              ),
            ],
          ),

          SizedBox(height: 2.h),

          // Preset frequency options
          Wrap(
            spacing: 2.w,
            runSpacing: 1.h,
            children: [
             _buildFrequencyChip(context, '30min', 'freq_30min'.tr()), // AUDIT: i18n
              _buildFrequencyChip(context, '1hr', 'freq_1hr'.tr()),     // AUDIT: i18n
              _buildFrequencyChip(context, '2hr', 'freq_2hr'.tr()),     // AUDIT: i18n
              _buildFrequencyChip(context, '3hr', 'freq_3hr'.tr()),     // AUDIT: i18n
              _buildFrequencyChip(context, 'custom', 'freq_custom'.tr()),
            ],
          ),

          selectedFrequency == 'custom'
              ? Column(
                  children: [
                    SizedBox(height: 2.h),
                    InkWell(
                      onTap: enabled ? () => _selectCustomTime(context) : null,
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 4.w,
                          vertical: 1.5.h,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: theme.colorScheme.outline.withValues(
                              alpha: 0.12,
                            ),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'custom_interval_label'.tr(),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: enabled
                                    ? theme.colorScheme.onSurface
                                    : theme.colorScheme.onSurfaceVariant
                                          .withValues(alpha: 0.38),
                              ),
                            ),
                            Row(
                              children: [
                                Text(
                                  '${customReminderTime.hour}${'hours_short'.tr()} ${customReminderTime.minute}${'minutes_short'.tr()}',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(width: 2.w),
                                CustomIconWidget(
                                  iconName: 'chevron_right',
                                  color: theme.colorScheme.onSurfaceVariant,
                                  size: 20,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
              : Container(),
        ],
      ),
    );
  }

  Widget _buildFrequencyChip(BuildContext context, String value, String label) {
    final theme = Theme.of(context);
    final isSelected = selectedFrequency == value;

    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: enabled
          ? (selected) {
              if (selected) {
                onFrequencyChanged(value);
              }
            }
          : null,
      backgroundColor: theme.colorScheme.surface,
      selectedColor: theme.colorScheme.primary.withValues(alpha: 0.2),
      checkmarkColor: theme.colorScheme.primary,
      labelStyle: theme.textTheme.bodyMedium?.copyWith(
        color: isSelected
            ? theme.colorScheme.primary
            : enabled
            ? theme.colorScheme.onSurface
            : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.38),
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
      ),
      side: BorderSide(
        color: isSelected
            ? theme.colorScheme.primary
            : theme.colorScheme.outline.withValues(alpha: 0.12),
        width: 1,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
  }

  Future<void> _selectCustomTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: customReminderTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            timePickerTheme: TimePickerThemeData(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      onCustomTimeChanged(picked);
    }
  }
}

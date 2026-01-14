import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

/// Optional profile input fields for enhanced recommendations
class ProfileInputSectionWidget extends StatelessWidget {
  final TextEditingController weightController;
  final String? selectedActivityLevel;
  final String? selectedClimate;
  final ValueChanged<String?> onActivityLevelChanged;
  final ValueChanged<String?> onClimateChanged;

  const ProfileInputSectionWidget({
    super.key,
    required this.weightController,
    required this.selectedActivityLevel,
    required this.selectedClimate,
    required this.onActivityLevelChanged,
    required this.onClimateChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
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
          Text(
            'profile_section_title'.tr(),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            'profile_section_subtitle'.tr(),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 2.h),
          // Weight input
          TextField(
            controller: weightController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: 'weight_label'.tr(),
              hintText: 'weight_hint'.tr(),
              prefixIcon: Padding(
                padding: EdgeInsets.all(3.w),
                child: CustomIconWidget(
                  iconName: 'monitor_weight',
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          SizedBox(height: 2.h),
          // Activity level dropdown
          DropdownButtonFormField<String>(
            value: selectedActivityLevel,
            decoration: InputDecoration(
              labelText: 'activity_label'.tr(),
              prefixIcon: Padding(
                padding: EdgeInsets.all(3.w),
                child: CustomIconWidget(
                  iconName: 'directions_run',
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: [ // AUDIT: Hapus 'const'
              DropdownMenuItem(value: 'sedentary', child: Text('act_sedentary'.tr())),
              DropdownMenuItem(value: 'light', child: Text('act_light'.tr())),
              DropdownMenuItem(value: 'moderate', child: Text('act_moderate'.tr())),
              DropdownMenuItem(value: 'active', child: Text('act_active'.tr())),
              DropdownMenuItem(value: 'extreme', child: Text('act_extreme'.tr())),
            ],
            onChanged: onActivityLevelChanged,
          ),
          SizedBox(height: 2.h),
          // Climate dropdown
          DropdownButtonFormField<String>(
            initialValue: selectedClimate,
            decoration: InputDecoration(
              labelText: 'climate_label'.tr(),
              prefixIcon: Padding(
                padding: EdgeInsets.all(3.w),
                child: CustomIconWidget(
                  iconName: 'wb_sunny',
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            items: [ // AUDIT: Hapus 'const'
              DropdownMenuItem(value: 'cold', child: Text('cli_cold'.tr())),
              DropdownMenuItem(value: 'moderate', child: Text('cli_moderate'.tr())),
              DropdownMenuItem(value: 'hot', child: Text('cli_hot'.tr())),
              DropdownMenuItem(value: 'very_hot', child: Text('cli_very_hot'.tr())),
            ],
            onChanged: onClimateChanged,
          ),
        ],
      ),
    );
  }
}

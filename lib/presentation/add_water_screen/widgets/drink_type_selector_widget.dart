import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lets_drink/widgets/custom_icon_widget.dart';
import 'package:sizer/sizer.dart';
import 'package:easy_localization/easy_localization.dart';


/// Drink Type Selector Widget
///
/// Allows users to select drink type affecting hydration calculation
/// Features:
/// - Multiple drink types (Water, Tea, Coffee, Juice)
/// - Visual selection state
/// - Hydration factor indicators
class DrinkTypeSelectorWidget extends StatelessWidget {
  const DrinkTypeSelectorWidget({
    super.key,
    required this.selectedDrinkType,
    required this.onDrinkTypeSelected,
  });

  final String selectedDrinkType;
  final ValueChanged<String> onDrinkTypeSelected;

  // Drink types with icons and hydration factors
  static const List<Map<String, dynamic>> _drinkTypes = [
    {
      'name': 'Water',
      'key': 'drink_water',
      'icon': 'water_drop',
      'factor': 1.0,
      'color': Color(0xFF2196F3),
    },
    {
      'name': 'Tea',
      'key': 'drink_tea',
      'icon': 'local_cafe',
      'factor': 0.9,
      'color': Color(0xFF8D6E63),
    },
    {
      'name': 'Coffee',
      'key': 'drink_coffee',
      'icon': 'coffee',
      'factor': 0.8,
      'color': Color(0xFF5D4037),
    },
    {
      'name': 'Juice',
      'key': 'drink_juice',
      'icon': 'local_drink',
      'factor': 0.85,
      'color': Color(0xFFFF9800),
    },
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info text
          Row(
            children: [
              CustomIconWidget(
                iconName: 'info_outline',
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: Text(
                  'hydration_info'.tr(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 2.h),

          // Drink type options
          Wrap(
            spacing: 3.w,
            runSpacing: 1.5.h,
            children: _drinkTypes.map((drinkType) {
              return _buildDrinkTypeOption(context, theme, drinkType);
            }).toList(),
          ),
        ],
      ),
    );
  }

  /// Builds drink type option
  Widget _buildDrinkTypeOption(
    BuildContext context,
    ThemeData theme,
    Map<String, dynamic> drinkType,
  ) {
    final isSelected = selectedDrinkType == drinkType['name'];
    final drinkColor = drinkType['color'] as Color;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onDrinkTypeSelected(drinkType['name'] as String);
        },
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
          decoration: BoxDecoration(
            color: isSelected
                ? drinkColor.withValues(alpha: 0.1)
                : theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? drinkColor
                  : theme.colorScheme.outline.withValues(alpha: 0.12),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon
              CustomIconWidget(
                iconName: drinkType['icon'] as String,
                size: 20,
                color: isSelected
                    ? drinkColor
                    : theme.colorScheme.onSurfaceVariant,
              ),

              SizedBox(width: 2.w),

              // Name
              Text(
                (drinkType['key'] as String).tr(),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isSelected ? drinkColor : theme.colorScheme.onSurface,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),

              SizedBox(width: 2.w),

              // Hydration factor
              Container(
                padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: isSelected
                      ? drinkColor.withValues(alpha: 0.2)
                      : theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${((drinkType['factor'] as double) * 100).toInt()}%',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isSelected
                        ? drinkColor
                        : theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                    fontSize: 10.sp,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

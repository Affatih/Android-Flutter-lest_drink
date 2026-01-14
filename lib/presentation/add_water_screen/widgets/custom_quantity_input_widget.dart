import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lets_drink/widgets/custom_icon_widget.dart';
import 'package:sizer/sizer.dart';
import 'package:easy_localization/easy_localization.dart';


/// Custom Quantity Input Widget
///
/// Provides custom water quantity input with:
/// - Numeric keyboard with decimal support
/// - Unit toggle (ml/fl oz)
/// - Stepper controls for fine-tuning
/// - Input validation
class CustomQuantityInputWidget extends StatelessWidget {
  const CustomQuantityInputWidget({
    super.key,
    required this.controller,
    required this.selectedUnit,
    required this.onUnitToggle,
    required this.onQuantityChanged,
  });

  final TextEditingController controller;
  final String selectedUnit;
  final ValueChanged<String> onUnitToggle;
  final ValueChanged<String> onQuantityChanged;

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
          // Unit toggle
          _buildUnitToggle(theme),

          SizedBox(height: 2.h),

          // Quantity input with steppers
          Row(
            children: [
              // Decrement button
              _buildStepperButton(
                theme,
                icon: 'remove',
                onPressed: () => _handleDecrement(),
              ),

              SizedBox(width: 3.w),

              // Input field
              Expanded(child: _buildInputField(theme)),

              SizedBox(width: 3.w),

              // Increment button
              _buildStepperButton(
                theme,
                icon: 'add',
                onPressed: () => _handleIncrement(),
              ),
            ],
          ),

          SizedBox(height: 1.h),

          // Helper text
          Text(
            'quantity_range_helper'.tr(),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds unit toggle
  Widget _buildUnitToggle(ThemeData theme) {
    return Row(
      children: [
        Text(
          'unit_label'.tr(),
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),

        SizedBox(width: 3.w),

        Expanded(
          child: Container(
            height: 5.h,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                _buildUnitOption(theme, 'ml'),
                _buildUnitOption(theme, 'fl oz'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Builds unit option button
  Widget _buildUnitOption(ThemeData theme, String unit) {
    final isSelected = selectedUnit == unit;

    final String displayUnit = unit == 'ml' 
        ? 'milliliters'.tr() 
        : 'fl_oz_unit'.tr();

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.selectionClick();
            onUnitToggle(unit);
          },
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              color: isSelected
                  ? theme.colorScheme.primary
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: Text(
              displayUnit,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isSelected
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.onSurfaceVariant,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Builds input field
  Widget _buildInputField(ThemeData theme) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textAlign: TextAlign.center,
      style: theme.textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: theme.colorScheme.primary,
      ),
      decoration: InputDecoration(
        hintText: '0',
        hintStyle: theme.textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.12),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.12),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: theme.colorScheme.primary, width: 2),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
      ),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,1}')),
      ],
      onChanged: onQuantityChanged,
    );
  }

  /// Builds stepper button
  Widget _buildStepperButton(
    ThemeData theme, {
    required String icon,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: theme.colorScheme.primary.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () {
          HapticFeedback.lightImpact();
          onPressed();
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 12.w,
          height: 6.h,
          alignment: Alignment.center,
          child: CustomIconWidget(
            iconName: icon,
            size: 24,
            color: theme.colorScheme.primary,
          ),
        ),
      ),
    );
  }

  /// Handles decrement
  void _handleDecrement() {
    final currentValue = int.tryParse(controller.text) ?? 0;
    if (currentValue > 50) {
      final step = selectedUnit == 'ml' ? 50 : 1;
      controller.text = (currentValue - step).toString();
      onQuantityChanged(controller.text);
    }
  }

  /// Handles increment
  void _handleIncrement() {
    final currentValue = int.tryParse(controller.text) ?? 0;
    final maxValue = selectedUnit == 'ml' ? 2000 : 67;
    if (currentValue < maxValue) {
      final step = selectedUnit == 'ml' ? 50 : 1;
      controller.text = (currentValue + step).toString();
      onQuantityChanged(controller.text);
    }
  }
}

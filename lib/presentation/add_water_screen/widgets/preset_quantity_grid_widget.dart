import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lets_drink/widgets/custom_icon_widget.dart';
import 'package:sizer/sizer.dart';
import 'package:easy_localization/easy_localization.dart';


/// Preset Quantity Grid Widget
///
/// Displays a grid of preset water quantity buttons with visual feedback
/// Features:
/// - 5 preset quantities (100ml, 250ml, 500ml, 750ml, 1L)
/// - Proportional water glass icons
/// - Selection state with haptic feedback
/// - Unit conversion support
class PresetQuantityGridWidget extends StatelessWidget {
  const PresetQuantityGridWidget({
    super.key,
    required this.selectedQuantity,
    required this.selectedUnit,
    required this.onQuantitySelected,
  });

  final int? selectedQuantity;
  final String selectedUnit;
  final ValueChanged<int> onQuantitySelected;

  // Preset quantities in ml
  static const List<int> _presetQuantities = [100, 250, 500, 750, 1000];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 3.w,
        mainAxisSpacing: 2.h,
        childAspectRatio: 0.85,
      ),
      itemCount: _presetQuantities.length,
      itemBuilder: (context, index) {
        final quantity = _presetQuantities[index];
        final isSelected = selectedQuantity == quantity;

        return _buildPresetButton(context, theme, quantity, isSelected);
      },
    );
  }

  /// Builds individual preset button
  Widget _buildPresetButton(
    BuildContext context,
    ThemeData theme,
    int quantity,
    bool isSelected,
  ) {
    // Calculate icon size based on quantity
    final iconSize = _getIconSize(quantity);
    final displayQuantity = _getDisplayQuantity(quantity);
    final displayUnit = _getDisplayUnit(quantity);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onQuantitySelected(quantity);
        },
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: isSelected
                ? theme.colorScheme.primary.withValues(alpha: 0.1)
                : theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outline.withValues(alpha: 0.12),
              width: isSelected ? 2 : 1,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: theme.colorScheme.primary.withValues(alpha: 0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: theme.colorScheme.shadow.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Water glass icon
              CustomIconWidget(
                iconName: 'local_drink',
                size: iconSize,
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
              ),

              SizedBox(height: 1.h),

              // Quantity text
              Text(
                displayQuantity,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: isSelected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurface,
                ),
              ),

              // Unit text
              Text(
                displayUnit,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isSelected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Gets icon size based on quantity
  double _getIconSize(int quantity) {
    if (quantity <= 100) return 32;
    if (quantity <= 250) return 36;
    if (quantity <= 500) return 40;
    if (quantity <= 750) return 44;
    return 48;
  }

  /// Gets display quantity based on selected unit
  String _getDisplayQuantity(int quantity) {
    if (selectedUnit == 'ml') {
      return quantity >= 1000 ? '1' : quantity.toString();
    } else {
      final flOz = (quantity / 29.5735).round();
      return flOz.toString();
    }
  }

  /// Gets display unit based on quantity and selected unit
  String _getDisplayUnit(int quantity) {
    if (selectedUnit == 'ml') {
      // AUDIT: Menggunakan key dari JSON
      return quantity >= 1000 ? 'liter_unit'.tr() : 'milliliters'.tr();
    } else {
      // AUDIT: Menggunakan key dari JSON
      return 'fl_oz_unit'.tr();
    }
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lets_drink/widgets/custom_icon_widget.dart';
import 'package:sizer/sizer.dart';
import 'package:easy_localization/easy_localization.dart'; 


/// Quick add buttons widget for preset water amounts
///
/// Provides quick access to add water in preset amounts:
/// - 250ml (1 glass)
/// - 500ml (2 glasses)
/// - 750ml (3 glasses)
/// - Custom amount
class QuickAddButtonsWidget extends StatelessWidget {
  final Function(double) onAddWater;
  final VoidCallback onCustomAdd;

  const QuickAddButtonsWidget({
    super.key,
    required this.onAddWater,
    required this.onCustomAdd,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'quick_add_title'.tr(),
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),

        SizedBox(height: 2.h),

        Row(
          children: [
            Expanded(
              child: _buildQuickAddButton(
                context: context,
                amount: 250.0,
                label: '250ml',
                subtitle: 'glass_count'.tr(namedArgs: {'count': '1'}),
                icon: 'local_drink',
              ),
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: _buildQuickAddButton(
                context: context,
                amount: 500.0,
                label: '500ml',
                subtitle: 'glass_count_plural'.tr(namedArgs: {'count': '2'}),
                icon: 'local_drink',
              ),
            ),
          ],
        ),

        SizedBox(height: 2.h),

        Row(
          children: [
            Expanded(
              child: _buildQuickAddButton(
                context: context,
                amount: 750.0,
                label: '750ml',
                subtitle: 'glass_count_plural'.tr(namedArgs: {'count': '3'}),
                icon: 'local_drink',
              ),
            ),
            SizedBox(width: 3.w),
            Expanded(child: _buildCustomButton(context)),
          ],
        ),
      ],
    );
  }

  /// Builds a quick add button for preset amounts
  Widget _buildQuickAddButton({
    required BuildContext context,
    required double amount,
    required String label,
    required String subtitle,
    required String icon,
  }) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.mediumImpact();
          onAddWater(amount);
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 3.w),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.12),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: theme.colorScheme.shadow.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              CustomIconWidget(
                iconName: icon,
                color: theme.colorScheme.primary,
                size: 32,
              ),

              SizedBox(height: 1.h),

              Text(
                label,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
              ),

              SizedBox(height: 0.5.h),

              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Builds custom amount button
  Widget _buildCustomButton(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.mediumImpact();
          onCustomAdd();
        },
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 3.w),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: theme.colorScheme.primary.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Column(
            children: [
              CustomIconWidget(
                iconName: 'add_circle_outline',
                color: theme.colorScheme.primary,
                size: 32,
              ),

              SizedBox(height: 1.h),

              Text(
                'quick_add_custom'.tr(),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.primary,
                ),
              ),

              SizedBox(height: 0.5.h),

              Text(
                'quick_add_any_amount'.tr(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.primary.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

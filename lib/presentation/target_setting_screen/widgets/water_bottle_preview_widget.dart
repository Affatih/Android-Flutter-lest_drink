import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:easy_localization/easy_localization.dart';

/// Water bottle visualization widget showing fill level based on target
class WaterBottlePreviewWidget extends StatelessWidget {
  final double currentTarget;
  final double maxTarget;

  const WaterBottlePreviewWidget({
    super.key,
    required this.currentTarget,
    required this.maxTarget,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fillPercentage = (currentTarget / maxTarget).clamp(0.0, 1.0);

    return Container(
      width: 35.w,
      height: 30.h,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.shadow.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Water bottle container
          Expanded(
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                // Bottle outline
                Container(
                  width: 25.w,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: theme.colorScheme.primary.withValues(alpha: 0.3),
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                // Water fill
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  width: 25.w,
                  height: fillPercentage * 100,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        theme.colorScheme.primary.withValues(alpha: 0.6),
                        theme.colorScheme.primary,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                // Bottle cap
                Positioned(
                  top: 0,
                  child: Container(
                    width: 8.w,
                    height: 3.h,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 2.h),
          // Target value
          Text(
            '${currentTarget.toStringAsFixed(1)}L',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'daily_target_preview'.tr(),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

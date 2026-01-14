import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lets_drink/widgets/custom_icon_widget.dart';
import 'package:sizer/sizer.dart';
import 'package:easy_localization/easy_localization.dart';

/// Drinking timeline widget displaying today's water intake history
///
/// Features:
/// - Chronological list of water intake entries
/// - Time and quantity display
/// - Long-press to delete entries
/// - Smooth animations
class DrinkingTimelineWidget extends StatelessWidget {
  final List<Map<String, dynamic>> timeline;
  final Function(int) onDelete;

  const DrinkingTimelineWidget({
    super.key,
    required this.timeline,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: timeline.length > 5 ? 5 : timeline.length,
      separatorBuilder: (context, index) => SizedBox(height: 1.5.h),
      itemBuilder: (context, index) {
        final entry = timeline[index];
        return _buildTimelineEntry(context, theme, entry);
      },
    );
  }

  /// Builds a single timeline entry
  Widget _buildTimelineEntry(
    BuildContext context,
    ThemeData theme,
    Map<String, dynamic> entry,
  ) {

    final String formattedTime = entry["timestamp"] != null
        ? DateFormat.jm(
            context.locale.toString(),
          ).format(entry["timestamp"] as DateTime)
        : entry["time"] as String;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onLongPress: () {
          HapticFeedback.heavyImpact();
          onDelete(entry["id"] as int);
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.all(3.w),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.12),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              // Icon
              Container(
                width: 12.w,
                height: 12.w,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: CustomIconWidget(
                    iconName: 'water_drop',
                    color: theme.colorScheme.primary,
                    size: 24,
                  ),
                ),
              ),

              SizedBox(width: 3.w),

              // Time and quantity
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      formattedTime,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      '${(entry["quantity"] as double).toInt()}${'milliliters'.tr()}',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Delete hint
              CustomIconWidget(
                iconName: 'more_vert',
                color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

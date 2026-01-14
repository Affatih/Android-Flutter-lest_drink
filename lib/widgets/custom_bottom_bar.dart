import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Navigation item configuration for the bottom navigation bar
enum CustomBottomBarItem {
  dashboard(
    route: '/main-dashboard',
    icon: Icons.home_outlined,
    activeIcon: Icons.home,
    label: 'Home',
  ),
  history(
    route: '/history-screen',
    icon: Icons.history_outlined,
    activeIcon: Icons.history,
    label: 'History',
  ),
  statistics(
    route: '/notification-settings-screen',
    icon: Icons.bar_chart_outlined,
    activeIcon: Icons.bar_chart,
    label: 'Stats',
  ),
  settings(
    route: '/target-setting-screen',
    icon: Icons.settings_outlined,
    activeIcon: Icons.settings,
    label: 'Settings',
  );

  const CustomBottomBarItem({
    required this.route,
    required this.icon,
    required this.activeIcon,
    required this.label,
  });

  final String route;
  final IconData icon;
  final IconData activeIcon;
  final String label;
}

/// A custom bottom navigation bar widget implementing the Hydration Clarity design system.
///
/// This widget provides thumb-friendly navigation positioned in the lower third of the screen
/// for comfortable one-handed operation. It follows the Bottom-Heavy Interaction Design pattern
/// with platform-aware styling and haptic feedback.
///
/// Features:
/// - Adaptive platform integration (iOS/Android)
/// - Haptic feedback on navigation
/// - Smooth 200ms transitions
/// - Badge support for notifications
/// - Minimum 48dp touch targets
///
/// Example usage:
/// ```dart
/// Scaffold(
///   body: _pages[_currentIndex],
///   bottomNavigationBar: CustomBottomBar(
///     currentIndex: _currentIndex,
///     onTap: (index) {
///       setState(() {
///         _currentIndex = index;
///       });
///     },
///   ),
/// )
/// ```
class CustomBottomBar extends StatelessWidget {
  /// Creates a custom bottom navigation bar.
  ///
  /// The [currentIndex] parameter must not be null and must be a valid index
  /// for the navigation items (0-3).
  ///
  /// The [onTap] callback is called when a navigation item is tapped.
  const CustomBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.showBadge = const {},
    this.badgeContent = const {},
    this.elevation = 8.0,
  }) : assert(
         currentIndex >= 0 && currentIndex < 4,
         'currentIndex must be between 0 and 3',
       );

  /// The index of the currently selected navigation item.
  final int currentIndex;

  /// Called when a navigation item is tapped.
  ///
  /// The callback receives the index of the tapped item.
  final ValueChanged<int> onTap;

  /// Map of item indices to show badges on.
  ///
  /// Example: `{1: true, 2: true}` shows badges on History and Stats tabs.
  final Map<int, bool> showBadge;

  /// Map of item indices to badge content (typically numbers).
  ///
  /// Example: `{1: '3', 2: '12'}` shows "3" on History and "12" on Stats.
  final Map<int, String> badgeContent;

  /// The elevation of the bottom navigation bar.
  ///
  /// Defaults to 8.0 for subtle depth without visual heaviness.
  final double elevation;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.2),
            blurRadius: elevation,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(
              CustomBottomBarItem.values.length,
              (index) => _buildNavigationItem(
                context,
                CustomBottomBarItem.values[index],
                index,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Builds a single navigation item with icon, label, and optional badge.
  Widget _buildNavigationItem(
    BuildContext context,
    CustomBottomBarItem item,
    int index,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isSelected = currentIndex == index;
    final showItemBadge = showBadge[index] ?? false;
    final badgeText = badgeContent[index];

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _handleTap(context, index, item.route),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icon with badge
                SizedBox(
                  height: 28,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Icon
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        transitionBuilder: (child, animation) {
                          return ScaleTransition(
                            scale: animation,
                            child: child,
                          );
                        },
                        child: Icon(
                          isSelected ? item.activeIcon : item.icon,
                          key: ValueKey(isSelected),
                          size: 24,
                          color: isSelected
                              ? colorScheme.primary
                              : theme
                                    .bottomNavigationBarTheme
                                    .unselectedItemColor,
                        ),
                      ),

                      // Badge
                      if (showItemBadge)
                        Positioned(
                          right: -6,
                          top: -4,
                          child: Container(
                            padding: badgeText != null
                                ? const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  )
                                : const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: colorScheme.error,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: colorScheme.surface,
                                width: 1.5,
                              ),
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            child: badgeText != null
                                ? Text(
                                    badgeText,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: colorScheme.onError,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      height: 1.0,
                                    ),
                                    textAlign: TextAlign.center,
                                  )
                                : null,
                          ),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 4),

                // Label
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeInOut,
                  style:
                      (isSelected
                          ? theme.bottomNavigationBarTheme.selectedLabelStyle
                          : theme
                                .bottomNavigationBarTheme
                                .unselectedLabelStyle) ??
                      theme.textTheme.labelSmall!,
                  child: Text(
                    item.label,
                    style: TextStyle(
                      color: isSelected
                          ? colorScheme.primary
                          : theme.bottomNavigationBarTheme.unselectedItemColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Handles navigation item tap with haptic feedback and route navigation.
  void _handleTap(BuildContext context, int index, String route) {
    if (currentIndex == index) {
      // Already on this tab, provide light haptic feedback
      HapticFeedback.lightImpact();
      return;
    }

    // Provide selection haptic feedback
    HapticFeedback.selectionClick();

    // Call the onTap callback
    onTap(index);

    // Navigate to the route if it's different from current
    final currentRoute = ModalRoute.of(context)?.settings.name;
    if (currentRoute != route) {
      Navigator.pushReplacementNamed(context, route);
    }
  }
}

/// Extension to provide convenient access to bottom bar items
extension CustomBottomBarItemExtension on CustomBottomBarItem {
  /// Returns the index of this navigation item
  int get index => CustomBottomBarItem.values.indexOf(this);
}

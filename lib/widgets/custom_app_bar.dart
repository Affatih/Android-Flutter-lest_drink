import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// App bar variant types for different screen contexts
enum CustomAppBarVariant {
  /// Standard app bar with title and optional actions
  standard,

  /// App bar with back button for navigation stack
  withBack,

  /// App bar with close button for modal presentations
  withClose,

  /// Transparent app bar for overlay contexts
  transparent,

  /// App bar with search functionality
  withSearch,
}

/// A custom app bar widget implementing the Hydration Clarity design system.
///
/// This widget provides a clean, minimal app bar with platform-aware styling
/// and various configurations for different screen contexts. It follows the
/// Mindful Minimalism design philosophy with zero elevation by default.
///
/// Features:
/// - Multiple variants (standard, with back, with close, transparent, with search)
/// - Platform-aware styling (iOS/Android)
/// - Haptic feedback on interactions
/// - Flexible action buttons
/// - Optional subtitle support
/// - Adaptive height (standard 56dp, large 112dp)
///
/// Example usage:
/// ```dart
/// Scaffold(
///   appBar: CustomAppBar(
///     title: 'Hydration Tracker',
///     variant: CustomAppBarVariant.standard,
///     actions: [
///       IconButton(
///         icon: Icon(Icons.notifications_outlined),
///         onPressed: () {},
///       ),
///     ],
///   ),
/// )
/// ```
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// Creates a custom app bar.
  ///
  /// The [title] parameter is required for most variants except transparent.
  const CustomAppBar({
    super.key,
    this.title,
    this.subtitle,
    this.variant = CustomAppBarVariant.standard,
    this.actions,
    this.leading,
    this.onLeadingPressed,
    this.centerTitle = true,
    this.elevation = 0.0,
    this.backgroundColor,
    this.foregroundColor,
    this.showDivider = false,
    this.isLarge = false,
    this.searchController,
    this.onSearchChanged,
    this.searchHint = 'Search...',
  });

  /// The primary title text displayed in the app bar.
  final String? title;

  /// Optional subtitle text displayed below the title.
  final String? subtitle;

  /// The variant of the app bar determining its behavior and appearance.
  final CustomAppBarVariant variant;

  /// Action buttons displayed on the right side of the app bar.
  final List<Widget>? actions;

  /// Custom leading widget. If null, uses default based on variant.
  final Widget? leading;

  /// Callback when the leading button is pressed.
  final VoidCallback? onLeadingPressed;

  /// Whether to center the title. Defaults to true.
  final bool centerTitle;

  /// The elevation of the app bar. Defaults to 0.0 for minimal design.
  final double elevation;

  /// Background color of the app bar. If null, uses theme surface color.
  final Color? backgroundColor;

  /// Foreground color for text and icons. If null, uses theme onSurface color.
  final Color? foregroundColor;

  /// Whether to show a bottom divider line.
  final bool showDivider;

  /// Whether to use large app bar height (112dp instead of 56dp).
  final bool isLarge;

  /// Text controller for search variant.
  final TextEditingController? searchController;

  /// Callback when search text changes.
  final ValueChanged<String>? onSearchChanged;

  /// Hint text for search field.
  final String searchHint;

  @override
  Size get preferredSize => Size.fromHeight(isLarge ? 112.0 : 56.0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final effectiveBackgroundColor =
        backgroundColor ??
        (variant == CustomAppBarVariant.transparent
            ? Colors.transparent
            : colorScheme.surface);

    final effectiveForegroundColor = foregroundColor ?? colorScheme.onSurface;

    return Container(
      decoration: BoxDecoration(
        color: effectiveBackgroundColor,
        boxShadow: elevation > 0
            ? [
                BoxShadow(
                  color: colorScheme.shadow.withValues(alpha: 0.2),
                  blurRadius: elevation,
                  offset: Offset(0, elevation / 2),
                ),
              ]
            : null,
        border: showDivider
            ? Border(
                bottom: BorderSide(
                  color: colorScheme.outline.withValues(alpha: 0.12),
                  width: 1,
                ),
              )
            : null,
      ),
      child: AppBar(
        title: _buildTitle(context, effectiveForegroundColor),
        leading: _buildLeading(context, effectiveForegroundColor),
        actions: actions,
        centerTitle: centerTitle,
        backgroundColor: Colors.transparent,
        foregroundColor: effectiveForegroundColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: theme.brightness == Brightness.light
              ? Brightness.dark
              : Brightness.light,
        ),
        toolbarHeight: isLarge ? 112.0 : 56.0,
      ),
    );
  }

  /// Builds the title widget based on variant and configuration.
  Widget? _buildTitle(BuildContext context, Color foregroundColor) {
    final theme = Theme.of(context);

    if (variant == CustomAppBarVariant.withSearch) {
      return _buildSearchField(context);
    }

    if (variant == CustomAppBarVariant.transparent && title == null) {
      return null;
    }

    if (subtitle != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: centerTitle
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          Text(
            title ?? '',
            style: theme.appBarTheme.titleTextStyle?.copyWith(
              color: foregroundColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: foregroundColor.withValues(alpha: 0.6),
            ),
          ),
        ],
      );
    }

    return Text(
      title ?? '',
      style: theme.appBarTheme.titleTextStyle?.copyWith(color: foregroundColor),
    );
  }

  /// Builds the leading widget based on variant.
  Widget? _buildLeading(BuildContext context, Color foregroundColor) {
    if (leading != null) {
      return leading;
    }

    switch (variant) {
      case CustomAppBarVariant.withBack:
        return IconButton(
          icon: Icon(Icons.arrow_back, color: foregroundColor),
          onPressed: () {
            HapticFeedback.lightImpact();
            if (onLeadingPressed != null) {
              onLeadingPressed!();
            } else {
              Navigator.of(context).pop();
            }
          },
          tooltip: 'Back',
        );

      case CustomAppBarVariant.withClose:
        return IconButton(
          icon: Icon(Icons.close, color: foregroundColor),
          onPressed: () {
            HapticFeedback.lightImpact();
            if (onLeadingPressed != null) {
              onLeadingPressed!();
            } else {
              Navigator.of(context).pop();
            }
          },
          tooltip: 'Close',
        );

      case CustomAppBarVariant.standard:
      case CustomAppBarVariant.transparent:
      case CustomAppBarVariant.withSearch:
        return null;
    }
  }

  /// Builds the search field for search variant.
  Widget _buildSearchField(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outline.withValues(alpha: 0.12),
          width: 1,
        ),
      ),
      child: TextField(
        controller: searchController,
        onChanged: onSearchChanged,
        style: theme.textTheme.bodyMedium,
        decoration: InputDecoration(
          hintText: searchHint,
          hintStyle: theme.textTheme.bodyMedium?.copyWith(
            color: colorScheme.onSurface.withValues(alpha: 0.38),
          ),
          prefixIcon: Icon(
            Icons.search,
            color: colorScheme.onSurface.withValues(alpha: 0.6),
            size: 20,
          ),
          suffixIcon: searchController?.text.isNotEmpty ?? false
              ? IconButton(
                  icon: Icon(
                    Icons.clear,
                    color: colorScheme.onSurface.withValues(alpha: 0.6),
                    size: 20,
                  ),
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    searchController?.clear();
                    onSearchChanged?.call('');
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          isDense: true,
        ),
      ),
    );
  }
}

/// Pre-configured app bar variants for common use cases
class CustomAppBarPresets {
  CustomAppBarPresets._();

  /// Standard app bar for main screens
  static CustomAppBar standard({required String title, List<Widget>? actions}) {
    return CustomAppBar(
      title: title,
      variant: CustomAppBarVariant.standard,
      actions: actions,
    );
  }

  /// App bar with back button for detail screens
  static CustomAppBar detail({
    required String title,
    String? subtitle,
    List<Widget>? actions,
    VoidCallback? onBack,
  }) {
    return CustomAppBar(
      title: title,
      subtitle: subtitle,
      variant: CustomAppBarVariant.withBack,
      actions: actions,
      onLeadingPressed: onBack,
    );
  }

  /// App bar with close button for modal screens
  static CustomAppBar modal({
    required String title,
    List<Widget>? actions,
    VoidCallback? onClose,
  }) {
    return CustomAppBar(
      title: title,
      variant: CustomAppBarVariant.withClose,
      actions: actions,
      onLeadingPressed: onClose,
    );
  }

  /// Transparent app bar for overlay contexts
  static CustomAppBar transparent({List<Widget>? actions}) {
    return CustomAppBar(
      variant: CustomAppBarVariant.transparent,
      actions: actions,
    );
  }

  /// App bar with search functionality
  static CustomAppBar search({
    required TextEditingController searchController,
    required ValueChanged<String> onSearchChanged,
    String searchHint = 'Search...',
    List<Widget>? actions,
  }) {
    return CustomAppBar(
      variant: CustomAppBarVariant.withSearch,
      searchController: searchController,
      onSearchChanged: onSearchChanged,
      searchHint: searchHint,
      actions: actions,
    );
  }

  /// Large app bar for main dashboard
  static CustomAppBar dashboard({
    required String title,
    String? subtitle,
    List<Widget>? actions,
  }) {
    return CustomAppBar(
      title: title,
      subtitle: subtitle,
      variant: CustomAppBarVariant.standard,
      actions: actions,
      isLarge: true,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:easy_localization/easy_localization.dart'; // Import ini

import '../../services/localization_service.dart'; // Import service Anda
import '../../core/app_export.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/drinking_timeline_widget.dart';
import './widgets/progress_indicator_widget.dart';
import './widgets/quick_add_buttons_widget.dart';

/// Main Dashboard Screen - Primary hub for daily hydration tracking
///
/// Features:
/// - Circular progress indicator with wave animation
/// - Quick-add water buttons (250ml, 500ml, 750ml, custom)
/// - Today's drinking timeline
/// - Pull-to-refresh functionality
/// - Floating action button for custom water entry
/// - Tab bar navigation (Dashboard, History, Statistics, Settings)
class MainDashboard extends StatefulWidget {
  const MainDashboard({super.key});

  @override
  State<MainDashboard> createState() => _MainDashboardState();
}

class _MainDashboardState extends State<MainDashboard>
    with SingleTickerProviderStateMixin {
  int _currentBottomNavIndex = 0;
  double _currentIntake = 1200.0; // ml
  final double _dailyTarget = 2000.0; // ml
  bool _isRefreshing = false;
  late AnimationController _celebrationController;

  // Mock drinking timeline data
  final List<Map<String, dynamic>> _drinkingTimeline = [
    {
      "id": 1,
      "time": "08:30 AM",
      "quantity": 250.0,
      "timestamp": DateTime.now().subtract(const Duration(hours: 4)),
    },
    {
      "id": 2,
      "time": "10:15 AM",
      "quantity": 500.0,
      "timestamp": DateTime.now().subtract(
        const Duration(hours: 2, minutes: 30),
      ),
    },
    {
      "id": 3,
      "time": "12:00 PM",
      "quantity": 250.0,
      "timestamp": DateTime.now().subtract(const Duration(minutes: 45)),
    },
    {
      "id": 4,
      "time": "01:30 PM",
      "quantity": 200.0,
      "timestamp": DateTime.now().subtract(const Duration(minutes: 15)),
    },
  ];

  @override
  void initState() {
    super.initState();
    _celebrationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      LocalizationService.detectAndSetLanguage(context);
    });
  }

  // --- 2. POSISI METHOD INDIKATOR BENDERA (DI DALAM CLASS) ---
  Widget _buildLanguageIndicator(BuildContext context, ThemeData theme) {
    // Ambil locale aktif dari context
    final currentLocale = context.locale;
    // Mapping bendera berdasarkan file yang ada di folder assets/lang lo
    final Map<String, String> flags = {
      'id': '🇮🇩',
      'en': '🇺🇸',
      'ja': '🇯🇵',
      'ko': '🇰🇷',
      'zh': '🇨🇳',
    };

    // Ambil bendera sesuai languageCode, default ke US kalau gak terdaftar
    String flag = flags[currentLocale.languageCode] ?? '🇺🇸';

    return Center(
      child: Container(
        margin: EdgeInsets.only(left: 3.w),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Text(flag, style: TextStyle(fontSize: 18.sp)),
      ),
    );
  }

  @override
  void dispose() {
    _celebrationController.dispose();
    super.dispose();
  }

  /// Handles water intake addition with haptic feedback and celebration
  void _addWaterIntake(double amount) {
    HapticFeedback.mediumImpact();

    setState(() {
      final newIntake = _currentIntake + amount;
      final wasCompleted = _currentIntake >= _dailyTarget;
      final isNowCompleted = newIntake >= _dailyTarget;

      _currentIntake = newIntake;

      // Add to timeline
      _drinkingTimeline.insert(0, {
        "id": _drinkingTimeline.length + 1,
        "time": _formatTime(DateTime.now()),
        "quantity": amount,
        "timestamp": DateTime.now(),
      });

      // Trigger celebration if goal just completed
      if (!wasCompleted && isNowCompleted) {
        _celebrateGoalCompletion();
      }
    });
  }

  /// Celebrates goal completion with animation and notification
  void _celebrateGoalCompletion() {
    _celebrationController.forward(from: 0.0);
    HapticFeedback.heavyImpact();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            CustomIconWidget(
              iconName: 'celebration',
              color: Theme.of(context).colorScheme.onPrimary,
              size: 24,
            ),
            SizedBox(width: 2.w),
            Expanded(
              child: Text(
                'goal_reached'.tr(),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onPrimary,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Handles pull-to-refresh functionality
  Future<void> _handleRefresh() async {
    setState(() => _isRefreshing = true);

    // Simulate data sync
    await Future.delayed(const Duration(milliseconds: 1200));

    if (mounted) {
      setState(() => _isRefreshing = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'sync_success'.tr(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          ),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  /// Handles timeline entry deletion
  void _deleteTimelineEntry(int id) {
    HapticFeedback.lightImpact();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'delete_title'.tr(),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        content: Text(
          'delete_confirm'.tr(),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: Text(
              'cancel_btn'.tr(),
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            ),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                final entry = _drinkingTimeline.firstWhere(
                  (e) => e["id"] == id,
                );
                _currentIntake -= (entry["quantity"] as double);
                _drinkingTimeline.removeWhere((e) => e["id"] == id);
              });
              Navigator.of(context).pop();

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'entry_deleted'.tr(),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  duration: const Duration(seconds: 2),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: Text(
              'delete_btn'.tr(),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
  }

  /// Formats time for display
  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour > 12 ? dateTime.hour - 12 : dateTime.hour;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = dateTime.hour >= 12 ? 'PM' : 'AM';
    return '$hour:$minute $period';
  }

  /// Gets greeting based on time of day
  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'morning'.tr(); // AUDIT: Sudah i18n
    if (hour < 17) return 'afternoon'.tr(); // AUDIT: Sudah i18n
    return 'evening'.tr(); // AUDIT: Sudah i18n
  }

  /// Gets current date formatted
  String _getCurrentDate() {
    return DateFormat.yMMMMd(context.locale.toString()).format(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: CustomAppBar(
        leading: _buildLanguageIndicator(context, theme),
        title: 'app_name'.tr(),
        variant: CustomAppBarVariant.standard,
        actions: [
          IconButton(
            icon: CustomIconWidget(
              iconName: 'notifications_outlined',
              color: theme.colorScheme.onSurface,
              size: 24,
            ),
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.pushNamed(context, '/notification-settings-screen');
            },
            tooltip: 'notifications'.tr(),
          ),
          SizedBox(width: 2.w),
        ],
      ),
      // --- PERBAIKAN DI SINI ---
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _handleRefresh,
          color: theme.colorScheme.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 2.h),
                _buildHeader(theme),
                SizedBox(height: 3.h),
                ProgressIndicatorWidget(
                  currentIntake: _currentIntake,
                  dailyTarget: _dailyTarget,
                  celebrationController: _celebrationController,
                ),
                SizedBox(height: 4.h),
                QuickAddButtonsWidget(
                  onAddWater: _addWaterIntake,
                  onCustomAdd: () {
                    HapticFeedback.lightImpact();
                    Navigator.pushNamed(context, '/add-water-screen');
                  },
                ),
                SizedBox(height: 4.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'timeline_title'.tr(),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        Navigator.pushNamed(context, '/history-screen');
                      },
                      child: Text(
                        'view_all'.tr(),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),
                _drinkingTimeline.isEmpty
                    ? _buildEmptyTimeline(theme)
                    : DrinkingTimelineWidget(
                        timeline: _drinkingTimeline,
                        onDelete: _deleteTimelineEntry,
                      ),
                // JARAK WAJIB AGAR TIDAK OVERFLOW DENGAN FAB
                SizedBox(height: 16.h),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          HapticFeedback.mediumImpact();
          Navigator.pushNamed(context, '/add-water-screen');
        },
        icon: CustomIconWidget(
          iconName: 'add',
          color: theme.colorScheme.onPrimary,
          size: 24,
        ),
        label: Text(
          'add_water'.tr(),
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onPrimary,
          ),
        ),
        backgroundColor: theme.colorScheme.primary,
      ),
      bottomNavigationBar: CustomBottomBar(
        currentIndex: _currentBottomNavIndex,
        onTap: (index) {
          setState(() => _currentBottomNavIndex = index);
        },
      ),
    );
  }

  /// Builds header with greeting and date
  Widget _buildHeader(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _getGreeting(),
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurface,
          ),
        ),
        SizedBox(height: 0.5.h),
        Text(
          _getCurrentDate(),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      ],
    );
  }

  /// Builds empty timeline state
  Widget _buildEmptyTimeline(ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 4.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.12),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          CustomIconWidget(
            iconName: 'water_drop_outlined',
            color: theme.colorScheme.primary.withValues(alpha: 0.5),
            size: 48,
          ),
          SizedBox(height: 2.h),
          Text(
            'no_data_title'.tr(),
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            'no_data_subtitle'.tr(),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/active_hours_section.dart';
import './widgets/advanced_settings_section.dart';
import './widgets/days_selector_section.dart';
import './widgets/notification_style_section.dart';
import './widgets/reminder_frequency_section.dart';
import './widgets/smart_reminders_section.dart';

/// Notification Settings Screen for comprehensive water drinking reminder customization
///
/// Features:
/// - Master notification toggle with permission status
/// - Reminder frequency configuration (preset and custom intervals)
/// - Active hours to prevent nighttime interruptions
/// - Days of week customization
/// - Notification style (sound, vibration, message)
/// - Smart reminders (location-based, activity detection)
/// - Advanced settings (snooze, escalation, achievements)
class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  // Master notification toggle
  bool _notificationsEnabled = true;
  final bool _permissionGranted = true;

  // Reminder frequency
  String _selectedFrequency = '1hr';
  TimeOfDay _customReminderTime = const TimeOfDay(hour: 1, minute: 0);

  // Active hours
  TimeOfDay _startTime = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 22, minute: 0);

  // Days of week
  final Map<String, bool> _selectedDays = {
    'Monday': true,
    'Tuesday': true,
    'Wednesday': true,
    'Thursday': true,
    'Friday': true,
    'Saturday': true,
    'Sunday': true,
  };

  // Notification style
  String _selectedSound = 'Default';
  bool _vibrationEnabled = true;
  String _notificationMessage = 'default_reminder_msg'.tr();

  // Smart reminders
  bool _locationBasedPause = false;
  bool _activityDetection = false;

  // Advanced settings
  int _snoozeDuration = 10; // minutes
  bool _reminderEscalation = false;
  bool _achievementNotifications = true;

  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: CustomAppBar(
        title: 'notification_settings_title'.tr(),
        variant: CustomAppBarVariant.withBack,
        actions: [
          TextButton(
            onPressed: _isSaving ? null : _saveSettings,
            child: _isSaving
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        theme.colorScheme.primary,
                      ),
                    ),
                  )
                : Text(
                    'save_btn'.tr(),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
          SizedBox(width: 2.w),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Master toggle section
                _buildMasterToggleSection(theme),

                SizedBox(height: 3.h),

                // Reminder frequency section
                ReminderFrequencySection(
                  enabled: _notificationsEnabled,
                  selectedFrequency: _selectedFrequency,
                  customReminderTime: _customReminderTime,
                  onFrequencyChanged: (value) {
                    setState(() => _selectedFrequency = value);
                  },
                  onCustomTimeChanged: (time) {
                    setState(() => _customReminderTime = time);
                  },
                ),

                SizedBox(height: 3.h),

                // Active hours section
                ActiveHoursSection(
                  enabled: _notificationsEnabled,
                  startTime: _startTime,
                  endTime: _endTime,
                  onStartTimeChanged: (time) {
                    setState(() => _startTime = time);
                  },
                  onEndTimeChanged: (time) {
                    setState(() => _endTime = time);
                  },
                ),

                SizedBox(height: 3.h),

                // Days selector section
                DaysSelectorSection(
                  enabled: _notificationsEnabled,
                  selectedDays: _selectedDays,
                  onDayToggled: (day, value) {
                    setState(() => _selectedDays[day] = value);
                  },
                ),

                SizedBox(height: 3.h),

                // Notification style section
                NotificationStyleSection(
                  enabled: _notificationsEnabled,
                  selectedSound: _selectedSound,
                  vibrationEnabled: _vibrationEnabled,
                  notificationMessage: _notificationMessage,
                  onSoundChanged: (value) {
                    setState(() => _selectedSound = value);
                  },
                  onVibrationToggled: (value) {
                    setState(() => _vibrationEnabled = value);
                  },
                  onMessageChanged: (value) {
                    setState(() => _notificationMessage = value);
                  },
                  onPreview: _previewNotification,
                ),

                SizedBox(height: 3.h),

                // Smart reminders section
                SmartRemindersSection(
                  enabled: _notificationsEnabled,
                  locationBasedPause: _locationBasedPause,
                  activityDetection: _activityDetection,
                  onLocationToggled: (value) {
                    setState(() => _locationBasedPause = value);
                  },
                  onActivityToggled: (value) {
                    setState(() => _activityDetection = value);
                  },
                ),

                SizedBox(height: 3.h),

                // Advanced settings section
                AdvancedSettingsSection(
                  enabled: _notificationsEnabled,
                  snoozeDuration: _snoozeDuration,
                  reminderEscalation: _reminderEscalation,
                  achievementNotifications: _achievementNotifications,
                  onSnoozeDurationChanged: (value) {
                    setState(() => _snoozeDuration = value);
                  },
                  onEscalationToggled: (value) {
                    setState(() => _reminderEscalation = value);
                  },
                  onAchievementToggled: (value) {
                    setState(() => _achievementNotifications = value);
                  },
                ),

                SizedBox(height: 4.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Builds the master toggle section with permission status
  Widget _buildMasterToggleSection(ThemeData theme) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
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
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: CustomIconWidget(
                  iconName: 'notifications_active',
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'water_reminders_label'.tr(),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 0.5.h),
                    Text(
                      _notificationsEnabled
                          ? 'reminders_active'.tr() // AUDIT: i18n
                          : 'reminders_paused'.tr(), // AUDIT: i18n
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: _notificationsEnabled,
                onChanged: (value) {
                  setState(() => _notificationsEnabled = value);
                },
              ),
            ],
          ),

          _permissionGranted
              ? Container()
              : Column(
                  children: [
                    SizedBox(height: 2.h),
                    Container(
                      padding: EdgeInsets.all(3.w),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: theme.colorScheme.error.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          CustomIconWidget(
                            iconName: 'warning',
                            color: theme.colorScheme.error,
                            size: 20,
                          ),
                          SizedBox(width: 2.w),
                          Expanded(
                            child: Text(
                              'permission_not_granted'.tr(),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.error,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: _openSystemSettings,
                            child: Text(
                              'enable_btn'.tr(),
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.error,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ],
      ),
    );
  }

  /// Saves notification settings
  Future<void> _saveSettings() async {
    setState(() => _isSaving = true);

    // Simulate save operation
    await Future.delayed(const Duration(milliseconds: 800));

    setState(() => _isSaving = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'settings_saved_success'.tr(),
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          ),
          backgroundColor: Theme.of(context).colorScheme.surface,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          action: SnackBarAction(
            label: 'ok_btn'.tr(),
            textColor: Theme.of(context).colorScheme.primary,
            onPressed: () {},
          ),
        ),
      );

      // Return to previous screen after short delay
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  /// Opens system settings for notification permissions
  void _openSystemSettings() {
    // In production, this would open system settings
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'opening_settings'.tr(),
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        ),
        backgroundColor: Theme.of(context).colorScheme.surface,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  /// Previews notification with current settings
  void _previewNotification() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            CustomIconWidget(
              iconName: 'water_drop',
              color: Theme.of(context).colorScheme.primary,
              size: 20,
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Text(
                _notificationMessage,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.surface,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

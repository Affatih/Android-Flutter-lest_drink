import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

/// Widget for configuring notification style (sound, vibration, message)
class NotificationStyleSection extends StatelessWidget {
  final bool enabled;
  final String selectedSound;
  final bool vibrationEnabled;
  final String notificationMessage;
  final ValueChanged<String> onSoundChanged;
  final ValueChanged<bool> onVibrationToggled;
  final ValueChanged<String> onMessageChanged;
  final VoidCallback onPreview;

  const NotificationStyleSection({
    super.key,
    required this.enabled,
    required this.selectedSound,
    required this.vibrationEnabled,
    required this.notificationMessage,
    required this.onSoundChanged,
    required this.onVibrationToggled,
    required this.onMessageChanged,
    required this.onPreview,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
              CustomIconWidget(
                iconName: 'notifications',
                color: enabled
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant.withValues(
                        alpha: 0.38,
                      ),
                size: 20,
              ),
              SizedBox(width: 2.w),
              Text(
                'notification_style_title'.tr(),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: enabled
                      ? theme.colorScheme.onSurface
                      : theme.colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.38,
                        ),
                ),
              ),
            ],
          ),

          SizedBox(height: 2.h),

          // Sound selection
          InkWell(
            onTap: enabled ? () => _showSoundPicker(context) : null,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: theme.colorScheme.outline.withValues(alpha: 0.12),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      CustomIconWidget(
                        iconName: 'volume_up',
                        color: enabled
                            ? theme.colorScheme.onSurface
                            : theme.colorScheme.onSurfaceVariant.withValues(
                                alpha: 0.38,
                              ),
                        size: 20,
                      ),
                      SizedBox(width: 3.w),
                      Text(
                        'sound_label'.tr(),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: enabled
                              ? theme.colorScheme.onSurface
                              : theme.colorScheme.onSurfaceVariant.withValues(
                                  alpha: 0.38,
                                ),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        _getSoundLabel(selectedSound),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 2.w),
                      CustomIconWidget(
                        iconName: 'chevron_right',
                        color: theme.colorScheme.onSurfaceVariant,
                        size: 20,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 1.5.h),

          // Vibration toggle
          Container(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: theme.colorScheme.outline.withValues(alpha: 0.12),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CustomIconWidget(
                      iconName: 'vibration',
                      color: enabled
                          ? theme.colorScheme.onSurface
                          : theme.colorScheme.onSurfaceVariant.withValues(
                              alpha: 0.38,
                            ),
                      size: 20,
                    ),
                    SizedBox(width: 3.w),
                    Text(
                      'vibration_label'.tr(),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: enabled
                            ? theme.colorScheme.onSurface
                            : theme.colorScheme.onSurfaceVariant.withValues(
                                alpha: 0.38,
                              ),
                      ),
                    ),
                  ],
                ),
                Switch(
                  value: vibrationEnabled,
                  onChanged: enabled ? onVibrationToggled : null,
                ),
              ],
            ),
          ),

          SizedBox(height: 1.5.h),

          // Message customization
          TextField(
            enabled: enabled,
            controller: TextEditingController(text: notificationMessage),
            onChanged: onMessageChanged,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: 'notif_msg_label'.tr(), // AUDIT: i18n
              hintText: 'notif_msg_hint'.tr(),
              prefixIcon: Padding(
                padding: EdgeInsets.all(3.w),
                child: CustomIconWidget(
                  iconName: 'message',
                  color: enabled
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.38,
                        ),
                  size: 20,
                ),
              ),
            ),
          ),

          SizedBox(height: 2.h),

          // Preview button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: enabled ? onPreview : null,
              icon: CustomIconWidget(
                iconName: 'preview',
                color: enabled
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant.withValues(
                        alpha: 0.38,
                      ),
                size: 20,
              ),
              label: Text('preview_notif_btn'.tr()),
            ),
          ),
        ],
      ),
    );
  }

String _getSoundLabel(String soundId) {
    switch (soundId) {
      case 'Default': return 'sound_default'.tr();
      case 'Water Drop': return 'sound_water_drop'.tr();
      case 'Gentle Bell': return 'sound_bell'.tr();
      case 'Chime': return 'sound_chime'.tr();
      case 'None': return 'sound_none'.tr();
      default: return soundId;
    }
  }

  void _showSoundPicker(BuildContext context) {
    final theme = Theme.of(context);
    final sounds = ['Default', 'Water Drop', 'Gentle Bell', 'Chime', 'None'];

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: EdgeInsets.symmetric(vertical: 2.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12.w,
                height: 0.5.h,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurfaceVariant.withValues(
                    alpha: 0.3,
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              SizedBox(height: 2.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Text('select_sound_title'.tr(),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              SizedBox(height: 2.h),
              ...sounds.map((sound) {
                final isSelected = selectedSound == sound;
                return ListTile(
                  leading: CustomIconWidget(
                    iconName: isSelected
                        ? 'check_circle'
                        : 'radio_button_unchecked',
                    color: isSelected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurfaceVariant,
                    size: 24,
                  ),
                  title: Text(
                    _getSoundLabel(sound),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: isSelected
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurface,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                  onTap: () {
                    onSoundChanged(sound);
                    Navigator.pop(context);
                  },
                );
              }),
              SizedBox(height: 2.h),
            ],
          ),
        );
      },
    );
  }
}

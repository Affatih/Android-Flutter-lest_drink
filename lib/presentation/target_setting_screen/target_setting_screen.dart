import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/profile_input_section_widget.dart';
import './widgets/quick_preset_buttons_widget.dart';
import './widgets/recommendation_card_widget.dart';
import './widgets/target_slider_widget.dart';
import './widgets/water_bottle_preview_widget.dart';

/// Target Setting Screen for configuring daily water intake goals
class TargetSettingScreen extends StatefulWidget {
  const TargetSettingScreen({super.key});

  @override
  State<TargetSettingScreen> createState() => _TargetSettingScreenState();
}

class _TargetSettingScreenState extends State<TargetSettingScreen> {
  double _currentTarget = 2.5;
  final double _minTarget = 1.0;
  final double _maxTarget = 4.0;
  final double _recommendedTarget = 2.5;

  final TextEditingController _weightController = TextEditingController();
  String? _selectedActivityLevel;
  String? _selectedClimate;

  bool _isLoading = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadSavedTarget();
  }

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  /// Load saved target from SharedPreferences
  Future<void> _loadSavedTarget() async {
    setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final savedTarget = prefs.getDouble('daily_water_target');
      final savedWeight = prefs.getString('user_weight');
      final savedActivity = prefs.getString('activity_level');
      final savedClimate = prefs.getString('climate');

      if (savedTarget != null) {
        setState(() {
          _currentTarget = savedTarget;
        });
      }

      if (savedWeight != null) {
        _weightController.text = savedWeight;
      }

      if (savedActivity != null) {
        setState(() {
          _selectedActivityLevel = savedActivity;
        });
      }

      if (savedClimate != null) {
        setState(() {
          _selectedClimate = savedClimate;
        });
      }
    } catch (e) {
      debugPrint('Error loading saved target: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  /// Save target to SharedPreferences
  Future<void> _saveTarget() async {
    setState(() => _isSaving = true);
    HapticFeedback.mediumImpact();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble('daily_water_target', _currentTarget);

      if (_weightController.text.isNotEmpty) {
        await prefs.setString('user_weight', _weightController.text);
      }

      if (_selectedActivityLevel != null) {
        await prefs.setString('activity_level', _selectedActivityLevel!);
      }

      if (_selectedClimate != null) {
        await prefs.setString('climate', _selectedClimate!);
      }

      // Simulate save delay for better UX
      await Future.delayed(const Duration(milliseconds: 500));

      HapticFeedback.lightImpact();

      Fluttertoast.showToast(
        msg: "target_save_success".tr(),
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Theme.of(context).colorScheme.primary,
        textColor: Theme.of(context).colorScheme.onPrimary,
      );

      // Navigate back to dashboard
      if (mounted) {
        Navigator.pop(context, _currentTarget);
      }
    } catch (e) {
      debugPrint('Error saving target: $e');
      Fluttertoast.showToast(
        msg: "target_save_failed".tr(),
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Theme.of(context).colorScheme.error,
        textColor: Theme.of(context).colorScheme.onError,
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  /// Reset to recommended target
  void _resetToRecommended() {
    HapticFeedback.lightImpact();
    setState(() {
      _currentTarget = _recommendedTarget;
    });

    Fluttertoast.showToast(
      msg: "target_reset_msg".tr(),
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
    );
  }

  /// Calculate recommended target based on profile
  double _calculateRecommendedTarget() {
    double baseTarget = 2.5;

    // Adjust based on weight
    if (_weightController.text.isNotEmpty) {
      final weight = double.tryParse(_weightController.text);
      if (weight != null) {
        baseTarget = (weight * 0.033).clamp(_minTarget, _maxTarget);
      }
    }

    // Adjust based on activity level
    if (_selectedActivityLevel != null) {
      switch (_selectedActivityLevel) {
        case 'sedentary':
          baseTarget *= 1.0;
          break;
        case 'light':
          baseTarget *= 1.1;
          break;
        case 'moderate':
          baseTarget *= 1.2;
          break;
        case 'active':
          baseTarget *= 1.3;
          break;
        case 'extreme':
          baseTarget *= 1.5;
          break;
      }
    }

    // Adjust based on climate
    if (_selectedClimate != null) {
      switch (_selectedClimate) {
        case 'cold':
          baseTarget *= 0.9;
          break;
        case 'moderate':
          baseTarget *= 1.0;
          break;
        case 'hot':
          baseTarget *= 1.2;
          break;
        case 'very_hot':
          baseTarget *= 1.4;
          break;
      }
    }

    return baseTarget.clamp(_minTarget, _maxTarget);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return Scaffold(
        backgroundColor: theme.colorScheme.surface,
        body: Center(
          child: CircularProgressIndicator(color: theme.colorScheme.primary),
        ),
      );
    }

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: CustomAppBar(
        title: 'set_target_title'.tr(),
        variant: CustomAppBarVariant.withBack,
        onLeadingPressed: () {
          Navigator.pop(context);
        },
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Water bottle preview
              Center(
                child: WaterBottlePreviewWidget(
                  currentTarget: _currentTarget,
                  maxTarget: _maxTarget,
                ),
              ),

              SizedBox(height: 3.h),

              // Target slider
              TargetSliderWidget(
                currentValue: _currentTarget,
                minValue: _minTarget,
                maxValue: _maxTarget,
                onChanged: (value) {
                  setState(() {
                    _currentTarget = value;
                  });
                },
              ),

              SizedBox(height: 2.h),

              // Quick preset buttons
              QuickPresetButtonsWidget(
                selectedValue: _currentTarget,
                onPresetSelected: (value) {
                  setState(() {
                    _currentTarget = value;
                  });
                },
              ),

              SizedBox(height: 2.h),

              // Profile input section
              ProfileInputSectionWidget(
                weightController: _weightController,
                selectedActivityLevel: _selectedActivityLevel,
                selectedClimate: _selectedClimate,
                onActivityLevelChanged: (value) {
                  setState(() {
                    _selectedActivityLevel = value;
                  });
                },
                onClimateChanged: (value) {
                  setState(() {
                    _selectedClimate = value;
                  });
                },
              ),

              SizedBox(height: 2.h),

              // Recommendation cards
              RecommendationCardWidget(
                title: 'rec_activity_title'.tr(),
                description: 'rec_activity_desc'.tr(),
                iconName: 'directions_run',
                recommendations: [
                  'rec_act_1'.tr(),
                  'rec_act_2'.tr(),
                  'rec_act_3'.tr(),
                  'rec_act_4'.tr(),
                  'rec_act_5'.tr(),
                ],
              ),

              RecommendationCardWidget(
                title: 'rec_climate_title'.tr(),
                description: 'rec_climate_desc'.tr(),
                iconName: 'wb_sunny',
                recommendations: [
                  'rec_cli_1'.tr(),
                  'rec_cli_2'.tr(),
                  'rec_cli_3'.tr(),
                  'rec_cli_4'.tr(),
                  'rec_cli_5'.tr(),
                ],
              ),

              RecommendationCardWidget(
                title: 'rec_health_title'.tr(),
                description: 'rec_health_desc'.tr(),
                iconName: 'favorite',
                recommendations: [
                  'rec_hea_1'.tr(),
                  'rec_hea_2'.tr(),
                  'rec_hea_3'.tr(),
                  'rec_hea_4'.tr(),
                  'rec_hea_5'.tr(),
                ],
              ),

              SizedBox(height: 3.h),

              // Save button
              ElevatedButton(
                onPressed: _isSaving ? null : _saveTarget,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 2.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isSaving
                    ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: theme.colorScheme.onPrimary,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CustomIconWidget(
                            iconName: 'check_circle',
                            color: theme.colorScheme.onPrimary,
                            size: 20,
                          ),
                          SizedBox(width: 2.w),
                          Text(
                            'save_target_btn'.tr(),
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.onPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
              ),

              SizedBox(height: 2.h),

              // Reset button
              OutlinedButton(
                onPressed: _isSaving ? null : _resetToRecommended,
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 2.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CustomIconWidget(
                      iconName: 'refresh',
                      color: theme.colorScheme.primary,
                      size: 20,
                    ),
                    SizedBox(width: 2.w),
                    Text(
                      'reset_target_btn'.tr(),
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 2.h),
            ],
          ),
        ),
      ),
    );
  }
}

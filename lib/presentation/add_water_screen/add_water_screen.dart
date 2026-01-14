import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../widgets/custom_app_bar.dart';
import './widgets/custom_quantity_input_widget.dart';
import './widgets/drink_type_selector_widget.dart';
import './widgets/preset_quantity_grid_widget.dart';
import './widgets/time_picker_widget.dart';

/// Add Water Screen - Facilitates quick and precise water intake logging
///
/// Features:
/// - Preset quantity buttons (100ml, 250ml, 500ml, 750ml, 1L)
/// - Custom quantity input with unit toggle (ml/fl oz)
/// - Time picker for delayed logging
/// - Drink type selection affecting hydration calculation
/// - Input validation (50ml - 2L range)
/// - Success animation and haptic feedback
class AddWaterScreen extends StatefulWidget {
  const AddWaterScreen({super.key});

  @override
  State<AddWaterScreen> createState() => _AddWaterScreenState();
}

class _AddWaterScreenState extends State<AddWaterScreen>
    with SingleTickerProviderStateMixin {
  // Controllers and state
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  // Selected values
  int? _selectedPresetQuantity;
  String _selectedUnit = 'ml';
  DateTime _selectedTime = DateTime.now();
  String _selectedDrinkType = 'Water';
  bool _isLoading = false;
  bool _showSuccessAnimation = false;

  // Animation controller
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  // Mock daily progress data
  final double _currentProgress = 1500.0; // ml
  final double _dailyTarget = 2500.0; // ml

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _notesController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  /// Validates quantity input
  bool _isValidQuantity() {
    final quantity =
        _selectedPresetQuantity ?? int.tryParse(_quantityController.text);
    if (quantity == null) return false;

    final quantityInMl = _selectedUnit == 'ml'
        ? quantity
        : (quantity * 29.5735).round();
    return quantityInMl >= 50 && quantityInMl <= 2000;
  }

  /// Converts quantity to ml
  int _getQuantityInMl() {
    final quantity =
        _selectedPresetQuantity ?? int.tryParse(_quantityController.text) ?? 0;
    return _selectedUnit == 'ml' ? quantity : (quantity * 29.5735).round();
  }

  /// Handles add to log action
  Future<void> _handleAddToLog() async {
    if (!_isValidQuantity()) {
      _showErrorMessage('error_invalid_quantity'.tr());
      return;
    }

    setState(() => _isLoading = true);
    HapticFeedback.mediumImpact();

    // Simulate API call
    await Future.delayed(const Duration(milliseconds: 800));

    setState(() {
      _isLoading = false;
      _showSuccessAnimation = true;
    });

    _animationController.forward();
    HapticFeedback.heavyImpact();

    // Wait for animation to complete
    await Future.delayed(const Duration(milliseconds: 1200));

    if (mounted) {
      Navigator.pop(context, {
        'quantity': _getQuantityInMl(),
        'time': _selectedTime,
        'drinkType': _selectedDrinkType,
        'notes': _notesController.text,
      });
    }
  }

  /// Shows error message
  void _showErrorMessage(String message) {
    HapticFeedback.lightImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(4.w),
      ),
    );
  }

  /// Handles preset quantity selection
  void _handlePresetSelection(int quantity) {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedPresetQuantity = quantity;
      _quantityController.clear();
    });
  }

  /// Handles custom quantity input
  void _handleCustomQuantityChange(String value) {
    setState(() {
      _selectedPresetQuantity = null;
    });
  }

  /// Handles unit toggle
  void _handleUnitToggle(String unit) {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedUnit = unit;
      _selectedPresetQuantity = null;
      _quantityController.clear();
    });
  }

  /// Handles time selection
  void _handleTimeSelection(DateTime time) {
    setState(() {
      _selectedTime = time;
    });
  }

  /// Handles drink type selection
  void _handleDrinkTypeSelection(String drinkType) {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedDrinkType = drinkType;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: CustomAppBar(
        title: 'add_water_title'.tr(),
        variant: CustomAppBarVariant.withClose,
        onLeadingPressed: () {
          HapticFeedback.lightImpact();
          Navigator.pop(context);
        },
      ),
      body: Stack(
        children: [
          // Main content
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Progress header
                    _buildProgressHeader(theme),

                    SizedBox(height: 3.h),

                    // Preset quantity grid
                    _buildSectionTitle(theme, 'quick_add_title'.tr()),
                    SizedBox(height: 1.5.h),
                    PresetQuantityGridWidget(
                      selectedQuantity: _selectedPresetQuantity,
                      selectedUnit: _selectedUnit,
                      onQuantitySelected: _handlePresetSelection,
                    ),

                    SizedBox(height: 3.h),

                    // Custom quantity input
                    _buildSectionTitle(theme, 'custom_amount_title'.tr()),
                    SizedBox(height: 1.5.h),
                    CustomQuantityInputWidget(
                      controller: _quantityController,
                      selectedUnit: _selectedUnit,
                      onUnitToggle: _handleUnitToggle,
                      onQuantityChanged: _handleCustomQuantityChange,
                    ),

                    SizedBox(height: 3.h),

                    // Time picker
                    _buildSectionTitle(theme, 'time_title'.tr()),
                    SizedBox(height: 1.5.h),
                    TimePickerWidget(
                      selectedTime: _selectedTime,
                      onTimeSelected: _handleTimeSelection,
                    ),

                    SizedBox(height: 3.h),

                    // Drink type selector
                   _buildSectionTitle(theme, 'drink_type_title'.tr()),
                    SizedBox(height: 1.5.h),
                    DrinkTypeSelectorWidget(
                      selectedDrinkType: _selectedDrinkType,
                      onDrinkTypeSelected: _handleDrinkTypeSelection,
                    ),

                    SizedBox(height: 3.h),

                    // Notes field
                    _buildSectionTitle(theme, 'notes_title'.tr()),
                    SizedBox(height: 1.5.h),
                    _buildNotesField(theme),

                    SizedBox(height: 4.h),

                    // Add button
                    _buildAddButton(theme),

                    SizedBox(height: 2.h),
                  ],
                ),
              ),
            ),
          ),

          // Success animation overlay
          if (_showSuccessAnimation) _buildSuccessAnimation(theme),
        ],
      ),
    );
  }

  /// Builds progress header
  Widget _buildProgressHeader(ThemeData theme) {
    final remainingMl = (_dailyTarget - _currentProgress).round();
    final progressPercentage = (_currentProgress / _dailyTarget).clamp(
      0.0,
      1.0,
    );

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'today_progress_title'.tr(),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${_currentProgress.toInt()}${'milliliters'.tr()} / ${_dailyTarget.toInt()}${'milliliters'.tr()}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          SizedBox(height: 1.5.h),

          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progressPercentage,
              minHeight: 8,
              backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation<Color>(
                theme.colorScheme.primary,
              ),
            ),
          ),

          SizedBox(height: 1.h),

          Text(
            remainingMl > 0
                ? 'remaining_goal'.tr(namedArgs: {'amount': '$remainingMl'}) // AUDIT: Dinamis
                : 'goal_achieved_msg'.tr(), // AUDIT
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds section title
  Widget _buildSectionTitle(ThemeData theme, String title) {
    return Text(
      title,
      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    );
  }

  /// Builds notes field
  Widget _buildNotesField(ThemeData theme) {
    return TextField(
      controller: _notesController,
      maxLines: 3,
      maxLength: 200,
      decoration: InputDecoration(
        hintText: 'notes_hint'.tr(),
        counterText: '',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.12),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.12),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: theme.colorScheme.primary, width: 2),
        ),
      ),
    );
  }

  /// Builds add button
  Widget _buildAddButton(ThemeData theme) {
    final isValid = _isValidQuantity();

    return SizedBox(
      width: double.infinity,
      height: 6.h,
      child: ElevatedButton(
        onPressed: isValid && !_isLoading ? _handleAddToLog : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.colorScheme.primary,
          foregroundColor: theme.colorScheme.onPrimary,
          disabledBackgroundColor: theme.colorScheme.primary.withValues(
            alpha: 0.3,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: _isLoading
            ? SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    theme.colorScheme.onPrimary,
                  ),
                ),
              )
            : Text(
                'add_to_log_btn'.tr(),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }

  /// Builds success animation
  Widget _buildSuccessAnimation(ThemeData theme) {
    return Container(
      color: theme.colorScheme.surface.withValues(alpha: 0.95),
      child: Center(
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Container(
            padding: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check,
              size: 60,
              color: theme.colorScheme.onPrimary,
            ),
          ),
        ),
      ),
    );
  }
}

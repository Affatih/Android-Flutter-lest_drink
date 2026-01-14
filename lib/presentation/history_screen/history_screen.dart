import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sizer/sizer.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/daily_summary_card_widget.dart';
import './widgets/date_picker_widget.dart';
import './widgets/empty_state_widget.dart';
import './widgets/search_filter_widget.dart';
import './widgets/water_entry_card_widget.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  DateTime _selectedDate = DateTime.now();
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _hasActiveFilters = false;
  bool _isLoading = false;

  // Mock data for water intake history
  final List<Map<String, dynamic>> _allEntries = [
    {
      "id": 1,
      "date": DateTime.now(),
      "time": "08:30 AM",
      "quantity": 250,
      "drinkType": "Water",
      "icon": "water_drop",
      "notes": "Morning hydration",
    },
    {
      "id": 2,
      "date": DateTime.now(),
      "time": "10:15 AM",
      "quantity": 300,
      "drinkType": "Green Tea",
      "icon": "local_cafe",
      "notes": null,
    },
    {
      "id": 3,
      "date": DateTime.now(),
      "time": "12:45 PM",
      "quantity": 400,
      "drinkType": "Water",
      "icon": "water_drop",
      "notes": "After lunch",
    },
    {
      "id": 4,
      "date": DateTime.now(),
      "time": "03:20 PM",
      "quantity": 250,
      "drinkType": "Juice",
      "icon": "local_drink",
      "notes": "Orange juice",
    },
    {
      "id": 5,
      "date": DateTime.now(),
      "time": "05:00 PM",
      "quantity": 350,
      "drinkType": "Water",
      "icon": "water_drop",
      "notes": null,
    },
    {
      "id": 6,
      "date": DateTime.now().subtract(const Duration(days: 1)),
      "time": "09:00 AM",
      "quantity": 300,
      "drinkType": "Water",
      "icon": "water_drop",
      "notes": "Morning routine",
    },
    {
      "id": 7,
      "date": DateTime.now().subtract(const Duration(days: 1)),
      "time": "02:30 PM",
      "quantity": 250,
      "drinkType": "Coffee",
      "icon": "coffee",
      "notes": "Afternoon boost",
    },
  ];

  List<Map<String, dynamic>> get _filteredEntries {
    return _allEntries.where((entry) {
      final entryDate = entry['date'] as DateTime;
      final isSameDay =
          entryDate.year == _selectedDate.year &&
          entryDate.month == _selectedDate.month &&
          entryDate.day == _selectedDate.day;

      if (!isSameDay) return false;

      if (_searchQuery.isEmpty) return true;

      final drinkType = (entry['drinkType'] as String).toLowerCase();
      final notes = (entry['notes'] as String?)?.toLowerCase() ?? '';
      final query = _searchQuery.toLowerCase();

      return drinkType.contains(query) || notes.contains(query);
    }).toList();
  }

  int get _totalIntake {
    return _filteredEntries.fold(
      0,
      (sum, entry) => sum + (entry['quantity'] as int),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1));
    setState(() => _isLoading = false);
  }

  void _handleDateChange(DateTime date) {
    setState(() => _selectedDate = date);
  }

  void _handleSearchChanged(String query) {
    setState(() => _searchQuery = query);
  }

  void _handleFilterPressed() {
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: 50.h,
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Container(
                width: 10.w,
                height: 4,
                margin: EdgeInsets.symmetric(vertical: 1.h),
                decoration: BoxDecoration(
                  color: theme.colorScheme.outline.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: EdgeInsets.all(4.w),
                child: Text(
                  'filter_options'.tr(),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  children: [
                    _buildFilterOption('filter_all'.tr(), true),
                    _buildFilterOption('filter_water'.tr(), false),
                    _buildFilterOption('filter_tea_coffee'.tr(), false),
                    _buildFilterOption('filter_juice'.tr(), false),
                    SizedBox(height: 2.h),
                    const Divider(),
                    SizedBox(height: 2.h),
                    _buildFilterOption('filter_today'.tr(), true),
                    _buildFilterOption('filter_last_7'.tr(), false),
                    _buildFilterOption('filter_last_30'.tr(), false),
                    _buildFilterOption('filter_custom'.tr(), false),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.all(4.w),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() => _hasActiveFilters = false);
                          Navigator.pop(context);
                        },
                        child: Text('clear_filters'.tr()),
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          setState(() => _hasActiveFilters = true);
                          Navigator.pop(context);
                        },
                        child: Text('apply_btn'.tr()),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterOption(String label, bool isSelected) {
    final theme = Theme.of(context);

    return ListTile(
      title: Text(label, style: theme.textTheme.bodyLarge),
      trailing: isSelected
          ? CustomIconWidget(
              iconName: 'check_circle',
              color: theme.colorScheme.primary,
              size: 24,
            )
          : null,
      onTap: () {},
    );
  }

  void _handleEditEntry(Map<String, dynamic> entry) {
    Navigator.pushNamed(context, '/add-water-screen');
  }

  void _handleDeleteEntry(Map<String, dynamic> entry) {
    final theme = Theme.of(context);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('delete_title'.tr()),
        content: Text('delete_confirm'.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('cancel_btn'.tr()),
          ),

          TextButton(
            onPressed: () {
              setState(() {
                _allEntries.removeWhere((e) => e['id'] == entry['id']);
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('entry_deleted_success'.tr()),
                  backgroundColor: theme.colorScheme.tertiary,
                ),
              );
            },
            child: Text(
              'delete_btn'.tr(),
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        ],
      ),
    );
  }

  void _handleDuplicateEntry(Map<String, dynamic> entry) {
    final theme = Theme.of(context);

    setState(() {
      _allEntries.add({
        ...entry,
        'id': _allEntries.length + 1,
        'time': TimeOfDay.now().format(context),
      });
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('entry_duplicated'.tr()),
        backgroundColor: theme.colorScheme.tertiary,
      ),
    );
  }

  void _handleShareEntry(Map<String, dynamic> entry) {
    final text = 'share_text'.tr(
      namedArgs: {
        'quantity': entry['quantity'].toString(),
        'type': entry['drinkType'],
        'time': entry['time'],
      },
    );
    Share.share(text);
  }

  void _handleExportData() {
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10.w,
                height: 4,
                margin: EdgeInsets.symmetric(vertical: 1.h),
                decoration: BoxDecoration(
                  color: theme.colorScheme.outline.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              ListTile(
                leading: CustomIconWidget(
                  iconName: 'table_chart',
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
                title: Text('export as CSV', style: theme.textTheme.bodyLarge),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('exporting_csv'.tr())));
                },
              ),
              ListTile(
                leading: CustomIconWidget(
                  iconName: 'picture_as_pdf',
                  color: theme.colorScheme.error,
                  size: 24,
                ),
                title: Text(
                  'export_pdf'.tr(),
                  style: theme.textTheme.bodyLarge,
                ),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('exporting_pdf'.tr())));
                },
              ),
              SizedBox(height: 1.h),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: CustomAppBar(
        title: 'history_title'.tr(),
        variant: CustomAppBarVariant.standard,
        actions: [
          IconButton(
            icon: CustomIconWidget(
              iconName: 'file_download',
              color: theme.colorScheme.onSurface,
              size: 24,
            ),
            onPressed: _handleExportData,
            tooltip: 'export_tooltip'.tr(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: Column(
          children: [
            DatePickerWidget(
              selectedDate: _selectedDate,
              onDateChange: _handleDateChange,
            ),
            SearchFilterWidget(
              searchController: _searchController,
              onSearchChanged: _handleSearchChanged,
              onFilterPressed: _handleFilterPressed,
              hasActiveFilters: _hasActiveFilters,
            ),
            Expanded(
              child: _filteredEntries.isEmpty
                  ? EmptyStateWidget(
                      onStartLogging: () =>
                          Navigator.pushNamed(context, '/add-water-screen'),
                    )
                  : ListView(
                      padding: EdgeInsets.symmetric(vertical: 2.h),
                      children: [
                        DailySummaryCardWidget(
                          totalIntake: _totalIntake,
                          dailyGoal: 2000,
                          streakDays: 5,
                        ),
                        SizedBox(height: 2.h),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4.w),
                          child: Text(
                            'entries_label'.tr(),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        SizedBox(height: 1.h),
                        ..._filteredEntries.map(
                          (entry) => WaterEntryCardWidget(
                            entry: entry,
                            onEdit: () => _handleEditEntry(entry),
                            onDelete: () => _handleDeleteEntry(entry),
                            onDuplicate: () => _handleDuplicateEntry(entry),
                            onShare: () => _handleShareEntry(entry),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/add-water-screen'),
        child: CustomIconWidget(
          iconName: 'add',
          color: theme.colorScheme.onPrimary,
          size: 28,
        ),
      ),
      bottomNavigationBar: CustomBottomBar(
        currentIndex: 1,
        onTap: (index) {
          if (index == 0) {
            Navigator.pushReplacementNamed(context, '/main-dashboard');
          } else if (index == 2) {
            Navigator.pushReplacementNamed(
              context,
              '/notification-settings-screen',
            );
          } else if (index == 3) {
            Navigator.pushReplacementNamed(context, '/target-setting-screen');
          }
        },
      ),
    );
  }
}

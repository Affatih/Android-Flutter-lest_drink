import 'package:flutter/material.dart';
import '../presentation/main_dashboard/main_dashboard.dart';
import '../presentation/splash_screen/splash_screen.dart';
import '../presentation/notification_settings_screen/notification_settings_screen.dart';
import '../presentation/history_screen/history_screen.dart';
import '../presentation/add_water_screen/add_water_screen.dart';
import '../presentation/target_setting_screen/target_setting_screen.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String mainDashboard = '/main-dashboard';
  static const String splash = '/splash-screen';
  static const String notificationSettings = '/notification-settings-screen';
  static const String history = '/history-screen';
  static const String addWater = '/add-water-screen';
  static const String targetSetting = '/target-setting-screen';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const SplashScreen(),
    mainDashboard: (context) => const MainDashboard(),
    splash: (context) => const SplashScreen(),
    notificationSettings: (context) => const NotificationSettingsScreen(),
    history: (context) => const HistoryScreen(),
    addWater: (context) => const AddWaterScreen(),
    targetSetting: (context) => const TargetSettingScreen(),
    // TODO: Add your other routes here
  };
}

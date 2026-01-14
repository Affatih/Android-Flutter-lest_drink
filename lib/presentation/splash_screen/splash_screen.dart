import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import '../../core/app_export.dart';
import '../../widgets/custom_icon_widget.dart';
import '../../services/localization_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  
  // Pakai late tapi langsung di-init biar aman
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  bool _isInitialized = false;
  String _initializationStatus = 'status_initializing';

  @override
  void initState() {
    super.initState();
    
    // 1. Inisialisasi controller SECEPAT MUNGKIN
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    // Default animation (akan diupdate di didChangeDependencies)
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    // 2. Jalankan proses background
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _animationController.forward();
        _initializeApp();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    // Update teks translasi kalau bahasa berubah
    _initializationStatus = 'status_initializing'.tr();

    // 3. Update animasi berdasarkan preferensi aksesibilitas user (Reduced Motion)
    final reducedMotion = MediaQuery.of(context).disableAnimations;
    if (reducedMotion) {
      _scaleAnimation = AlwaysStoppedAnimation(1.0);
      _animationController.duration = const Duration(milliseconds: 500);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _initializeApp() async {
    try {
      await Future.wait([
        _checkLocationPermissions(),
        _loadUserPreferences(),
        _loadDrinkingHistory(),
        _prepareNotificationServices(),
      ]);

      if (mounted) {
        setState(() {
          _isInitialized = true;
          _initializationStatus = 'status_ready'.tr();
        });
      }

      await Future.delayed(const Duration(milliseconds: 2000));
      _navigateToNextScreen();
    } catch (e) {
      if (mounted) {
        setState(() => _initializationStatus = 'status_failed'.tr());
      }
      await Future.delayed(const Duration(milliseconds: 1500));
      _navigateToNextScreen();
    }
  }

  Future<void> _checkLocationPermissions() async {
    await LocalizationService.detectAndSetLanguage(context);
    await Future.delayed(const Duration(milliseconds: 200));
  }

  Future<void> _loadUserPreferences() async => await Future.delayed(const Duration(milliseconds: 500));
  Future<void> _loadDrinkingHistory() async => await Future.delayed(const Duration(milliseconds: 500));
  Future<void> _prepareNotificationServices() async => await Future.delayed(const Duration(milliseconds: 500));

  void _navigateToNextScreen() {
    if (!mounted) return;
    
    // Logika routing kamu (bisa disesuaikan)
    const nextRoute = '/main-dashboard'; 
    Navigator.pushReplacementNamed(context, nextRoute);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
        ),
        child: Container(
          width: 100.w,
          height: 100.h,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                theme.colorScheme.primary,
                theme.colorScheme.primaryContainer,
                theme.colorScheme.secondary,
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(flex: 3),
                _buildAnimatedLogo(theme),
                SizedBox(height: 3.h),
                _buildAppName(theme),
                const Spacer(flex: 2),
                _buildLoadingIndicator(theme),
                SizedBox(height: 2.h),
                _buildStatusText(theme),
                SizedBox(height: 4.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedLogo(ThemeData theme) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          width: 35.w,
          height: 35.w,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: CustomIconWidget(
              iconName: 'water_drop',
              size: 18.w,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAppName(ThemeData theme) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Column(
        children: [
          Text(
            'app_name'.tr(),
            style: theme.textTheme.headlineLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'splash_tagline'.tr(),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingIndicator(ThemeData theme) {
    return SizedBox(
      width: 6.w,
      height: 6.w,
      child: const CircularProgressIndicator(
        strokeWidth: 2,
        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
      ),
    );
  }

  Widget _buildStatusText(ThemeData theme) {
    return Text(
      _initializationStatus,
      style: theme.textTheme.bodySmall?.copyWith(color: Colors.white60),
    );
  }
}
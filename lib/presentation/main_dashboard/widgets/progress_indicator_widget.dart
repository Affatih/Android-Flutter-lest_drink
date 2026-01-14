import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lets_drink/widgets/custom_icon_widget.dart';
import 'package:sizer/sizer.dart';


/// Circular progress indicator widget with wave animation
///
/// Displays current water intake progress with:
/// - Animated circular progress ring
/// - Wave fill effect
/// - Percentage completion
/// - Current vs target intake display
class ProgressIndicatorWidget extends StatefulWidget {
  final double currentIntake;
  final double dailyTarget;
  final AnimationController celebrationController;

  const ProgressIndicatorWidget({
    super.key,
    required this.currentIntake,
    required this.dailyTarget,
    required this.celebrationController,
  });

  @override
  State<ProgressIndicatorWidget> createState() =>
      _ProgressIndicatorWidgetState();
}

class _ProgressIndicatorWidgetState extends State<ProgressIndicatorWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _waveController;
  late Animation<double> _waveAnimation;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _waveAnimation = Tween<double>(
      begin: 0,
      end: 2 * math.pi,
    ).animate(_waveController);
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  double get _progress =>
      (widget.currentIntake / widget.dailyTarget).clamp(0.0, 1.0);
  int get _percentage => (_progress * 100).round();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Container(
        width: 70.w,
        height: 70.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: theme.colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: theme.colorScheme.shadow.withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Background circle
            SizedBox(
              width: 65.w,
              height: 65.w,
              child: CircularProgressIndicator(
                value: 1.0,
                strokeWidth: 12,
                backgroundColor: theme.colorScheme.primary.withValues(
                  alpha: 0.1,
                ),
                valueColor: AlwaysStoppedAnimation<Color>(
                  theme.colorScheme.primary.withValues(alpha: 0.1),
                ),
              ),
            ),

            // Progress circle
            SizedBox(
              width: 65.w,
              height: 65.w,
              child: TweenAnimationBuilder<double>(
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeInOut,
                tween: Tween<double>(begin: 0, end: _progress),
                builder: (context, value, child) {
                  return CircularProgressIndicator(
                    value: value,
                    strokeWidth: 12,
                    backgroundColor: Colors.transparent,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _progress >= 1.0
                          ? theme.colorScheme.tertiary
                          : theme.colorScheme.primary,
                    ),
                    strokeCap: StrokeCap.round,
                  );
                },
              ),
            ),

            // Wave animation
            ClipOval(
              child: SizedBox(
                width: 55.w,
                height: 55.w,
                child: AnimatedBuilder(
                  animation: _waveAnimation,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: _WavePainter(
                        wavePhase: _waveAnimation.value,
                        progress: _progress,
                        color: theme.colorScheme.primary.withValues(alpha: 0.2),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Center content
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Percentage
                Text(
                  '$_percentage%',
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurface,
                  ),
                ),

                SizedBox(height: 1.h),

                // Current vs target
                Text(
                  '${(widget.currentIntake / 1000).toStringAsFixed(1)}${'liters'.tr()} / ${(widget.dailyTarget / 1000).toStringAsFixed(1)}${'liters'.tr()}',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    fontWeight: FontWeight.w500,
                  ),
                ),

                SizedBox(height: 0.5.h),

                // Status text
                Text(
                  _progress >= 1.0 ? 'goal_achieved'.tr() : 'keep_going'.tr(),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: _progress >= 1.0
                        ? theme.colorScheme.tertiary
                        : theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            // Celebration animation
            if (_progress >= 1.0)
              AnimatedBuilder(
                animation: widget.celebrationController,
                builder: (context, child) {
                  return Opacity(
                    opacity: 1.0 - widget.celebrationController.value,
                    child: Transform.scale(
                      scale: 1.0 + (widget.celebrationController.value * 0.5),
                      child: CustomIconWidget(
                        iconName: 'celebration',
                        color: theme.colorScheme.tertiary,
                        size: 48,
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

/// Custom painter for wave animation
class _WavePainter extends CustomPainter {
  final double wavePhase;
  final double progress;
  final Color color;

  _WavePainter({
    required this.wavePhase,
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    final waveHeight = size.height * 0.05;
    final waterLevel = size.height * (1 - progress);

    path.moveTo(0, waterLevel);

    for (double x = 0; x <= size.width; x++) {
      final y =
          waterLevel +
          math.sin((x / size.width * 2 * math.pi) + wavePhase) * waveHeight;
      path.lineTo(x, y);
    }

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_WavePainter oldDelegate) {
    return oldDelegate.wavePhase != wavePhase ||
        oldDelegate.progress != progress;
  }
}

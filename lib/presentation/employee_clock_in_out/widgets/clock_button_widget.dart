import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ClockButtonWidget extends StatefulWidget {
  final bool isClockedIn;
  final bool isOnBreak;
  final VoidCallback onClockInOut;
  final VoidCallback onBreakToggle;
  final bool isLoading;

  const ClockButtonWidget({
    Key? key,
    required this.isClockedIn,
    required this.isOnBreak,
    required this.onClockInOut,
    required this.onBreakToggle,
    this.isLoading = false,
  }) : super(key: key);

  @override
  State<ClockButtonWidget> createState() => _ClockButtonWidgetState();
}

class _ClockButtonWidgetState extends State<ClockButtonWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 0.1,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _animationController.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _animationController.reverse();
  }

  void _onTapCancel() {
    _animationController.reverse();
  }

  void _handleClockAction() {
    HapticFeedback.mediumImpact();
    widget.onClockInOut();
  }

  void _handleBreakAction() {
    HapticFeedback.lightImpact();
    widget.onBreakToggle();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Main Clock In/Out Button
        AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: Transform.rotate(
                angle: _rotationAnimation.value,
                child: GestureDetector(
                  onTapDown: _onTapDown,
                  onTapUp: _onTapUp,
                  onTapCancel: _onTapCancel,
                  onTap: widget.isLoading ? null : _handleClockAction,
                  child: Container(
                    width: 50.w,
                    height: 50.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: widget.isClockedIn
                            ? [
                                AppTheme.lightTheme.colorScheme.error,
                                AppTheme.lightTheme.colorScheme.error
                                    .withValues(alpha: 0.8),
                              ]
                            : [
                                AppTheme.getSuccessColor(true),
                                AppTheme.getSuccessColor(true)
                                    .withValues(alpha: 0.8),
                              ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: (widget.isClockedIn
                                  ? AppTheme.lightTheme.colorScheme.error
                                  : AppTheme.getSuccessColor(true))
                              .withValues(alpha: 0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: widget.isLoading
                        ? Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CustomIconWidget(
                                iconName:
                                    widget.isClockedIn ? 'logout' : 'login',
                                color: Colors.white,
                                size: 12.w,
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                widget.isClockedIn
                                    ? 'POINTER\nSORTIE'
                                    : 'POINTER\nENTRÉE',
                                textAlign: TextAlign.center,
                                style: AppTheme.lightTheme.textTheme.titleMedium
                                    ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.2,
                                  height: 1.2,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            );
          },
        ),

        SizedBox(height: 4.h),

        // Break Button (only visible when clocked in)
        if (widget.isClockedIn) ...[
          GestureDetector(
            onTap: widget.isLoading ? null : _handleBreakAction,
            child: Container(
              width: 70.w,
              padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 6.w),
              decoration: BoxDecoration(
                color: widget.isOnBreak
                    ? AppTheme.getSuccessColor(true).withValues(alpha: 0.1)
                    : AppTheme.getWarningColor(true).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8.w),
                border: Border.all(
                  color: widget.isOnBreak
                      ? AppTheme.getSuccessColor(true)
                      : AppTheme.getWarningColor(true),
                  width: 2,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomIconWidget(
                    iconName: widget.isOnBreak ? 'work' : 'coffee',
                    color: widget.isOnBreak
                        ? AppTheme.getSuccessColor(true)
                        : AppTheme.getWarningColor(true),
                    size: 5.w,
                  ),
                  SizedBox(width: 3.w),
                  Flexible(
                    child: Text(
                      widget.isOnBreak
                          ? 'REPRENDRE LE TRAVAIL'
                          : 'COMMENCER LA PAUSE',
                      style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                        color: widget.isOnBreak
                            ? AppTheme.getSuccessColor(true)
                            : AppTheme.getWarningColor(true),
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

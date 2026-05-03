import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ClockStatusWidget extends StatelessWidget {
  final bool isClockedIn;
  final DateTime? clockInTime;
  final DateTime? breakStartTime;
  final bool isOnBreak;

  const ClockStatusWidget({
    Key? key,
    required this.isClockedIn,
    this.clockInTime,
    this.breakStartTime,
    required this.isOnBreak,
  }) : super(key: key);

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String twoDigitMinutes = twoDigits(duration.inMinutes.remainder(60));
    String twoDigitSeconds = twoDigits(duration.inSeconds.remainder(60));
    return "${twoDigits(duration.inHours)}:$twoDigitMinutes:$twoDigitSeconds";
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 90.w,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(3.w),
        border: Border.all(
          color: isClockedIn
              ? AppTheme.getSuccessColor(true).withValues(alpha: 0.3)
              : AppTheme.lightTheme.colorScheme.outline,
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          // Status Icon and Text
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: isClockedIn
                      ? AppTheme.getSuccessColor(true).withValues(alpha: 0.1)
                      : AppTheme.lightTheme.colorScheme.outline
                          .withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: CustomIconWidget(
                  iconName: isClockedIn ? 'work' : 'work_off',
                  color: isClockedIn
                      ? AppTheme.getSuccessColor(true)
                      : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  size: 6.w,
                ),
              ),
              SizedBox(width: 3.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isClockedIn
                          ? 'Actuellement au travail'
                          : 'Prêt à pointer',
                      style:
                          AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                        color: isClockedIn
                            ? AppTheme.getSuccessColor(true)
                            : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (isClockedIn && clockInTime != null) ...[
                      SizedBox(height: 0.5.h),
                      Text(
                        'Depuis ${clockInTime!.hour.toString().padLeft(2, '0')}:${clockInTime!.minute.toString().padLeft(2, '0')}',
                        style:
                            AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                          color:
                              AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),

          // Working Time Display
          if (isClockedIn && clockInTime != null) ...[
            SizedBox(height: 3.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 4.w),
              decoration: BoxDecoration(
                color: AppTheme.getSuccessColor(true).withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(2.w),
                border: Border.all(
                  color: AppTheme.getSuccessColor(true).withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    'Temps de travail',
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 1.h),
                  StreamBuilder<DateTime>(
                    stream: Stream.periodic(
                        const Duration(seconds: 1), (_) => DateTime.now()),
                    builder: (context, snapshot) {
                      final now = snapshot.data ?? DateTime.now();
                      final workingDuration = now.difference(clockInTime!);

                      return Text(
                        _formatDuration(workingDuration),
                        style: AppTheme.getMonospaceTextStyle(
                          isLight: true,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                        ).copyWith(
                          color: AppTheme.getSuccessColor(true),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],

          // Break Time Display
          if (isOnBreak && breakStartTime != null) ...[
            SizedBox(height: 2.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 1.5.h, horizontal: 3.w),
              decoration: BoxDecoration(
                color: AppTheme.getWarningColor(true).withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(2.w),
                border: Border.all(
                  color: AppTheme.getWarningColor(true).withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomIconWidget(
                    iconName: 'coffee',
                    color: AppTheme.getWarningColor(true),
                    size: 4.w,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    'En pause depuis ',
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.getWarningColor(true),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  StreamBuilder<DateTime>(
                    stream: Stream.periodic(
                        const Duration(seconds: 1), (_) => DateTime.now()),
                    builder: (context, snapshot) {
                      final now = snapshot.data ?? DateTime.now();
                      final breakDuration = now.difference(breakStartTime!);

                      return Text(
                        _formatDuration(breakDuration),
                        style: AppTheme.getMonospaceTextStyle(
                          isLight: true,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                        ).copyWith(
                          color: AppTheme.getWarningColor(true),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

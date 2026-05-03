import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class AlertBanner extends StatelessWidget {
  final String message;
  final String type; // 'overtime', 'break', 'warning'
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;

  const AlertBanner({
    Key? key,
    required this.message,
    required this.type,
    this.onTap,
    this.onDismiss,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor = _getBackgroundColor();
    final Color textColor = _getTextColor();
    final String iconName = _getIconName();

    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: textColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          CustomIconWidget(
            iconName: iconName,
            color: textColor,
            size: 20,
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: GestureDetector(
              onTap: onTap,
              child: Text(
                message,
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          if (onDismiss != null) ...[
            SizedBox(width: 2.w),
            GestureDetector(
              onTap: onDismiss,
              child: CustomIconWidget(
                iconName: 'close',
                color: textColor.withValues(alpha: 0.7),
                size: 18,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _getBackgroundColor() {
    switch (type) {
      case 'overtime':
        return AppTheme.getWarningColor(true).withValues(alpha: 0.1);
      case 'break':
        return AppTheme.lightTheme.colorScheme.secondary.withValues(alpha: 0.1);
      case 'warning':
        return AppTheme.lightTheme.colorScheme.error.withValues(alpha: 0.1);
      default:
        return AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.1);
    }
  }

  Color _getTextColor() {
    switch (type) {
      case 'overtime':
        return AppTheme.getWarningColor(true);
      case 'break':
        return AppTheme.lightTheme.colorScheme.secondary;
      case 'warning':
        return AppTheme.lightTheme.colorScheme.error;
      default:
        return AppTheme.lightTheme.colorScheme.primary;
    }
  }

  String _getIconName() {
    switch (type) {
      case 'overtime':
        return 'timer';
      case 'break':
        return 'coffee';
      case 'warning':
        return 'warning';
      default:
        return 'info';
    }
  }
}

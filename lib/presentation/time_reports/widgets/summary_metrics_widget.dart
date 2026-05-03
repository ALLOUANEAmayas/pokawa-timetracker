import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SummaryMetricsWidget extends StatelessWidget {
  final double totalHours;
  final double overtimeHours;
  final double estimatedPayroll;
  final double attendanceRate;
  final bool isLoading;

  const SummaryMetricsWidget({
    Key? key,
    required this.totalHours,
    required this.overtimeHours,
    required this.estimatedPayroll,
    required this.attendanceRate,
    this.isLoading = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Résumé de la période',
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 2.h),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 3.w,
            mainAxisSpacing: 2.h,
            childAspectRatio: 1.2,
            children: [
              _buildMetricCard(
                title: 'Heures totales',
                value: isLoading ? '--' : '${totalHours.toStringAsFixed(1)}h',
                icon: 'access_time',
                color: AppTheme.lightTheme.primaryColor,
                isLoading: isLoading,
              ),
              _buildMetricCard(
                title: 'Heures supplémentaires',
                value:
                    isLoading ? '--' : '${overtimeHours.toStringAsFixed(1)}h',
                icon: 'schedule',
                color: AppTheme.getWarningColor(true),
                isLoading: isLoading,
              ),
              _buildMetricCard(
                title: 'Coût estimé',
                value: isLoading
                    ? '--'
                    : '${estimatedPayroll.toStringAsFixed(0)}€',
                icon: 'euro',
                color: AppTheme.getSuccessColor(true),
                isLoading: isLoading,
              ),
              _buildMetricCard(
                title: 'Taux de présence',
                value: isLoading
                    ? '--'
                    : '${(attendanceRate * 100).toStringAsFixed(0)}%',
                icon: 'people',
                color: AppTheme.lightTheme.colorScheme.secondary,
                progress: isLoading ? 0.0 : attendanceRate,
                isLoading: isLoading,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String icon,
    required Color color,
    double? progress,
    bool isLoading = false,
  }) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightTheme.shadowColor,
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
              Container(
                padding: EdgeInsets.all(2.w),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: CustomIconWidget(
                  iconName: icon,
                  color: color,
                  size: 20,
                ),
              ),
              const Spacer(),
              if (isLoading)
                SizedBox(
                  width: 4.w,
                  height: 4.w,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
            ],
          ),
          SizedBox(height: 2.h),
          Text(
            title,
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 0.5.h),
          Text(
            value,
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (progress != null) ...[
            SizedBox(height: 1.h),
            LinearProgressIndicator(
              value: isLoading ? null : progress,
              backgroundColor: color.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 4,
            ),
          ],
        ],
      ),
    );
  }
}

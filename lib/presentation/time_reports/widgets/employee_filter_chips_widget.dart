import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class EmployeeFilterChipsWidget extends StatelessWidget {
  final String selectedFilter;
  final Function(String) onFilterChanged;

  const EmployeeFilterChipsWidget({
    Key? key,
    required this.selectedFilter,
    required this.onFilterChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> filters = [
      {
        'key': 'all',
        'label': 'Tous les employés',
        'icon': 'people',
        'count': null,
      },
      {
        'key': 'overtime',
        'label': 'Heures sup.',
        'icon': 'schedule',
        'count': 3,
      },
      {
        'key': 'perfect',
        'label': 'Présence parfaite',
        'icon': 'star',
        'count': 2,
      },
      {
        'key': 'late',
        'label': 'Retards',
        'icon': 'warning',
        'count': 1,
      },
    ];

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Filtrer par',
            style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 1.h),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: filters.map((filter) {
                return Padding(
                  padding: EdgeInsets.only(right: 2.w),
                  child: _buildFilterChip(
                    key: filter['key'] as String,
                    label: filter['label'] as String,
                    icon: filter['icon'] as String,
                    count: filter['count'] as int?,
                    isSelected: selectedFilter == filter['key'],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String key,
    required String label,
    required String icon,
    int? count,
    required bool isSelected,
  }) {
    Color chipColor;
    Color textColor;
    Color iconColor;

    if (isSelected) {
      chipColor = AppTheme.lightTheme.primaryColor;
      textColor = AppTheme.lightTheme.colorScheme.onPrimary;
      iconColor = AppTheme.lightTheme.colorScheme.onPrimary;
    } else {
      chipColor = AppTheme.lightTheme.colorScheme.surface;
      textColor = AppTheme.lightTheme.colorScheme.onSurface;
      iconColor = _getIconColor(key);
    }

    return GestureDetector(
      onTap: () => onFilterChanged(key),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
        decoration: BoxDecoration(
          color: chipColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppTheme.lightTheme.primaryColor
                : AppTheme.lightTheme.colorScheme.outline
                    .withValues(alpha: 0.3),
            width: 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color:
                        AppTheme.lightTheme.primaryColor.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomIconWidget(
              iconName: icon,
              color: iconColor,
              size: 16,
            ),
            SizedBox(width: 1.w),
            Text(
              label,
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: textColor,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
            if (count != null) ...[
              SizedBox(width: 1.w),
              Container(
                padding:
                    EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 0.2.h),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppTheme.lightTheme.colorScheme.onPrimary
                          .withValues(alpha: 0.2)
                      : _getBadgeColor(key).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  count.toString(),
                  style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                    color: isSelected
                        ? AppTheme.lightTheme.colorScheme.onPrimary
                        : _getBadgeColor(key),
                    fontWeight: FontWeight.w600,
                    fontSize: 10.sp,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getIconColor(String key) {
    switch (key) {
      case 'overtime':
        return AppTheme.getWarningColor(true);
      case 'perfect':
        return AppTheme.getSuccessColor(true);
      case 'late':
        return AppTheme.lightTheme.colorScheme.error;
      default:
        return AppTheme.lightTheme.colorScheme.onSurfaceVariant;
    }
  }

  Color _getBadgeColor(String key) {
    switch (key) {
      case 'overtime':
        return AppTheme.getWarningColor(true);
      case 'perfect':
        return AppTheme.getSuccessColor(true);
      case 'late':
        return AppTheme.lightTheme.colorScheme.error;
      default:
        return AppTheme.lightTheme.primaryColor;
    }
  }
}

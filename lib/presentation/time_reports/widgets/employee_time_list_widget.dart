import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class EmployeeTimeListWidget extends StatefulWidget {
  final List<Map<String, dynamic>> employees;
  final String selectedFilter;
  final DateTime startDate;
  final DateTime endDate;
  final Function(Map<String, dynamic>) onEmployeeTap;

  const EmployeeTimeListWidget({
    Key? key,
    required this.employees,
    required this.selectedFilter,
    required this.startDate,
    required this.endDate,
    required this.onEmployeeTap,
  }) : super(key: key);

  @override
  State<EmployeeTimeListWidget> createState() => _EmployeeTimeListWidgetState();
}

class _EmployeeTimeListWidgetState extends State<EmployeeTimeListWidget> {
  String _expandedEmployeeId = '';
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get _filteredEmployees {
    List<Map<String, dynamic>> filtered = widget.employees;

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((employee) {
        final name = (employee['name'] as String).toLowerCase();
        final position = (employee['position'] as String).toLowerCase();
        return name.contains(_searchQuery.toLowerCase()) ||
            position.contains(_searchQuery.toLowerCase());
      }).toList();
    }

    // Apply category filter
    switch (widget.selectedFilter) {
      case 'overtime':
        filtered = filtered
            .where((employee) => (employee['overtimeHours'] as double) > 0)
            .toList();
        break;
      case 'perfect':
        filtered = filtered
            .where((employee) => (employee['attendanceRate'] as double) >= 1.0)
            .toList();
        break;
      case 'late':
        filtered = filtered
            .where((employee) => (employee['lateArrivals'] as int) > 0)
            .toList();
        break;
      default:
        break;
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildSearchBar(),
        SizedBox(height: 2.h),
        _buildEmployeeList(),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
        decoration: InputDecoration(
          hintText: 'Rechercher un employé...',
          prefixIcon: Padding(
            padding: EdgeInsets.all(3.w),
            child: CustomIconWidget(
              iconName: 'search',
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 20,
            ),
          ),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                    });
                  },
                  icon: CustomIconWidget(
                    iconName: 'clear',
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    size: 20,
                  ),
                )
              : null,
          filled: true,
          fillColor: AppTheme.lightTheme.colorScheme.surface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: AppTheme.lightTheme.colorScheme.outline
                  .withValues(alpha: 0.3),
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: AppTheme.lightTheme.colorScheme.outline
                  .withValues(alpha: 0.3),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              color: AppTheme.lightTheme.primaryColor,
              width: 2,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmployeeList() {
    final filteredEmployees = _filteredEmployees;

    if (filteredEmployees.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: filteredEmployees.length,
      itemBuilder: (context, index) {
        final employee = filteredEmployees[index];
        final isExpanded = _expandedEmployeeId == employee['id'].toString();

        return _buildEmployeeCard(employee, isExpanded);
      },
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: EdgeInsets.all(8.w),
      child: Column(
        children: [
          CustomIconWidget(
            iconName: 'search_off',
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            size: 48,
          ),
          SizedBox(height: 2.h),
          Text(
            'Aucun employé trouvé',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 1.h),
          Text(
            'Essayez de modifier vos filtres ou votre recherche',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEmployeeCard(Map<String, dynamic> employee, bool isExpanded) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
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
        children: [
          _buildEmployeeHeader(employee, isExpanded),
          if (isExpanded) _buildEmployeeDetails(employee),
        ],
      ),
    );
  }

  Widget _buildEmployeeHeader(Map<String, dynamic> employee, bool isExpanded) {
    return InkWell(
      onTap: () {
        setState(() {
          _expandedEmployeeId = isExpanded ? '' : employee['id'].toString();
        });
        widget.onEmployeeTap(employee);
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.all(4.w),
        child: Row(
          children: [
            CircleAvatar(
              radius: 6.w,
              backgroundColor:
                  AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
              child: employee['avatar'] != null
                  ? CustomImageWidget(
                      imageUrl: employee['avatar'] as String,
                      width: 12.w,
                      height: 12.w,
                      fit: BoxFit.cover,
                    )
                  : Text(
                      (employee['name'] as String)
                          .substring(0, 1)
                          .toUpperCase(),
                      style:
                          AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                        color: AppTheme.lightTheme.primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    employee['name'] as String,
                    style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppTheme.lightTheme.colorScheme.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    employee['position'] as String,
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${(employee['totalHours'] as double).toStringAsFixed(1)}h',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.lightTheme.primaryColor,
                  ),
                ),
                SizedBox(height: 0.5.h),
                _buildStatusBadge(employee),
              ],
            ),
            SizedBox(width: 2.w),
            AnimatedRotation(
              turns: isExpanded ? 0.5 : 0,
              duration: const Duration(milliseconds: 200),
              child: CustomIconWidget(
                iconName: 'keyboard_arrow_down',
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                size: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(Map<String, dynamic> employee) {
    final attendanceRate = employee['attendanceRate'] as double;
    final overtimeHours = employee['overtimeHours'] as double;
    final lateArrivals = employee['lateArrivals'] as int;

    String status;
    Color statusColor;

    if (attendanceRate >= 1.0) {
      status = 'Parfait';
      statusColor = AppTheme.getSuccessColor(true);
    } else if (overtimeHours > 0) {
      status = 'Heures sup.';
      statusColor = AppTheme.getWarningColor(true);
    } else if (lateArrivals > 0) {
      status = 'Retards';
      statusColor = AppTheme.lightTheme.colorScheme.error;
    } else {
      status = 'Normal';
      statusColor = AppTheme.lightTheme.colorScheme.onSurfaceVariant;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
          color: statusColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildEmployeeDetails(Map<String, dynamic> employee) {
    final dailyHours = employee['dailyHours'] as List<Map<String, dynamic>>;

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface.withValues(alpha: 0.5),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(12),
          bottomRight: Radius.circular(12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildDetailItem(
                'Heures sup.',
                '${(employee['overtimeHours'] as double).toStringAsFixed(1)}h',
                AppTheme.getWarningColor(true),
              ),
              SizedBox(width: 4.w),
              _buildDetailItem(
                'Retards',
                '${employee['lateArrivals']}',
                AppTheme.lightTheme.colorScheme.error,
              ),
              SizedBox(width: 4.w),
              _buildDetailItem(
                'Présence',
                '${((employee['attendanceRate'] as double) * 100).toStringAsFixed(0)}%',
                AppTheme.getSuccessColor(true),
              ),
            ],
          ),
          SizedBox(height: 2.h),
          Text(
            'Détail des heures',
            style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: 1.h),
          SizedBox(
            height: 12.h,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: dailyHours.length,
              itemBuilder: (context, index) {
                final dayData = dailyHours[index];
                return _buildDayCard(dayData);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          SizedBox(height: 0.5.h),
          Text(
            label,
            style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDayCard(Map<String, dynamic> dayData) {
    final date = dayData['date'] as DateTime;
    final hours = dayData['hours'] as double;
    final isManualAdjustment = dayData['isManualAdjustment'] as bool;
    final breakTime = dayData['breakTime'] as double;

    return Container(
      width: 20.w,
      margin: EdgeInsets.only(right: 2.w),
      padding: EdgeInsets.all(2.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: isManualAdjustment
            ? Border.all(
                color: AppTheme.getWarningColor(true),
                width: 2,
              )
            : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '${date.day}/${date.month}',
            style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 0.5.h),
          Text(
            '${hours.toStringAsFixed(1)}h',
            style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: hours > 8
                  ? AppTheme.getWarningColor(true)
                  : AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          if (breakTime > 0) ...[
            SizedBox(height: 0.5.h),
            Text(
              'Pause: ${breakTime.toStringAsFixed(1)}h',
              style: AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                fontSize: 8.sp,
              ),
            ),
          ],
          if (isManualAdjustment) ...[
            SizedBox(height: 0.5.h),
            CustomIconWidget(
              iconName: 'edit',
              color: AppTheme.getWarningColor(true),
              size: 12,
            ),
          ],
        ],
      ),
    );
  }
}

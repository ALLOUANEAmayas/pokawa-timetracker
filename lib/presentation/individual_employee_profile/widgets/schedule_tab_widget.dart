import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class ScheduleTabWidget extends StatefulWidget {
  final Map<String, dynamic> employee;
  final Function(Map<String, dynamic>) onScheduleUpdate;

  const ScheduleTabWidget({
    Key? key,
    required this.employee,
    required this.onScheduleUpdate,
  }) : super(key: key);

  @override
  State<ScheduleTabWidget> createState() => _ScheduleTabWidgetState();
}

class _ScheduleTabWidgetState extends State<ScheduleTabWidget> {
  late Map<String, Map<String, String>> weeklySchedule;
  final List<String> daysOfWeek = [
    'Lundi',
    'Mardi',
    'Mercredi',
    'Jeudi',
    'Vendredi',
    'Samedi',
    'Dimanche'
  ];

  @override
  void initState() {
    super.initState();
    weeklySchedule = Map<String, Map<String, String>>.from(
      widget.employee['schedule'] ??
          {
            'Lundi': {'start': '09:00', 'end': '17:00', 'break': '12:00-13:00'},
            'Mardi': {'start': '09:00', 'end': '17:00', 'break': '12:00-13:00'},
            'Mercredi': {
              'start': '09:00',
              'end': '17:00',
              'break': '12:00-13:00'
            },
            'Jeudi': {'start': '09:00', 'end': '17:00', 'break': '12:00-13:00'},
            'Vendredi': {
              'start': '09:00',
              'end': '17:00',
              'break': '12:00-13:00'
            },
            'Samedi': {'start': 'Repos', 'end': '', 'break': ''},
            'Dimanche': {'start': 'Repos', 'end': '', 'break': ''},
          },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.all(4.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildScheduleCard(),
          SizedBox(height: 3.h),
          _buildRecurringPatternsCard(),
          SizedBox(height: 3.h),
          _buildWeeklyStatsCard(),
        ],
      ),
    );
  }

  Widget _buildScheduleCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightTheme.colorScheme.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Planning hebdomadaire',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.lightTheme.primaryColor,
                ),
              ),
              GestureDetector(
                onTap: _showEditScheduleDialog,
                child: Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color:
                        AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: CustomIconWidget(
                    iconName: 'edit',
                    color: AppTheme.lightTheme.primaryColor,
                    size: 4.w,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          ...daysOfWeek.map((day) => _buildScheduleRow(day)).toList(),
        ],
      ),
    );
  }

  Widget _buildScheduleRow(String day) {
    final schedule =
        weeklySchedule[day] ?? {'start': 'Repos', 'end': '', 'break': ''};
    final isWorkDay = schedule['start'] != 'Repos';

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: isWorkDay
            ? AppTheme.lightTheme.primaryColor.withValues(alpha: 0.05)
            : AppTheme.lightTheme.colorScheme.onSurfaceVariant
                .withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isWorkDay
              ? AppTheme.lightTheme.primaryColor.withValues(alpha: 0.2)
              : AppTheme.lightTheme.colorScheme.onSurfaceVariant
                  .withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 20.w,
            child: Text(
              day,
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: isWorkDay
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${schedule['start']} - ${schedule['end']}',
                        style:
                            AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (schedule['break']?.isNotEmpty == true) ...[
                        SizedBox(height: 0.5.h),
                        Text(
                          'Pause: ${schedule['break']}',
                          style:
                              AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                            color: AppTheme
                                .lightTheme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  )
                : Text(
                    'Jour de repos',
                    style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
          ),
          CustomIconWidget(
            iconName: isWorkDay ? 'work' : 'weekend',
            color: isWorkDay
                ? AppTheme.lightTheme.primaryColor
                : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            size: 5.w,
          ),
        ],
      ),
    );
  }

  Widget _buildRecurringPatternsCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightTheme.colorScheme.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Modèles récurrents',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.lightTheme.primaryColor,
            ),
          ),
          SizedBox(height: 3.h),
          _buildPatternOption('Temps plein (35h)', '09:00-17:00, Lun-Ven'),
          _buildPatternOption('Temps partiel (20h)', '09:00-13:00, Lun-Ven'),
          _buildPatternOption('Weekend', '10:00-18:00, Sam-Dim'),
          _buildPatternOption('Soirée', '17:00-22:00, Mar-Sam'),
        ],
      ),
    );
  }

  Widget _buildPatternOption(String title, String description) {
    return GestureDetector(
      onTap: () => _applyPattern(title),
      child: Container(
        margin: EdgeInsets.only(bottom: 2.h),
        padding: EdgeInsets.all(3.w),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AppTheme.lightTheme.colorScheme.outline,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    description,
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            CustomIconWidget(
              iconName: 'arrow_forward_ios',
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              size: 4.w,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklyStatsCard() {
    int totalHours = 0;
    int workDays = 0;

    for (String day in daysOfWeek) {
      final schedule = weeklySchedule[day];
      if (schedule != null && schedule['start'] != 'Repos') {
        workDays++;
        // Simple calculation for demo
        totalHours += 8;
      }
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: AppTheme.lightTheme.colorScheme.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Résumé hebdomadaire',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.lightTheme.primaryColor,
            ),
          ),
          SizedBox(height: 3.h),
          Row(
            children: [
              Expanded(
                child: _buildStatItem(
                    'Heures totales', '${totalHours}h', 'schedule'),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: _buildStatItem('Jours travaillés', '$workDays', 'today'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, String iconName) {
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          CustomIconWidget(
            iconName: iconName,
            color: AppTheme.lightTheme.primaryColor,
            size: 6.w,
          ),
          SizedBox(height: 1.h),
          Text(
            value,
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              color: AppTheme.lightTheme.primaryColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            label,
            style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showEditScheduleDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Modifier le planning'),
          content: Text('Fonctionnalité d\'édition du planning à implémenter'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Fermer'),
            ),
          ],
        );
      },
    );
  }

  void _applyPattern(String patternTitle) {
    // Apply predefined patterns
    Map<String, Map<String, String>> newSchedule = {};

    switch (patternTitle) {
      case 'Temps plein (35h)':
        for (String day in [
          'Lundi',
          'Mardi',
          'Mercredi',
          'Jeudi',
          'Vendredi'
        ]) {
          newSchedule[day] = {
            'start': '09:00',
            'end': '17:00',
            'break': '12:00-13:00'
          };
        }
        newSchedule['Samedi'] = {'start': 'Repos', 'end': '', 'break': ''};
        newSchedule['Dimanche'] = {'start': 'Repos', 'end': '', 'break': ''};
        break;
      case 'Temps partiel (20h)':
        for (String day in [
          'Lundi',
          'Mardi',
          'Mercredi',
          'Jeudi',
          'Vendredi'
        ]) {
          newSchedule[day] = {'start': '09:00', 'end': '13:00', 'break': ''};
        }
        newSchedule['Samedi'] = {'start': 'Repos', 'end': '', 'break': ''};
        newSchedule['Dimanche'] = {'start': 'Repos', 'end': '', 'break': ''};
        break;
      default:
        return;
    }

    setState(() {
      weeklySchedule = newSchedule;
    });

    widget.onScheduleUpdate({'schedule': weeklySchedule});
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class EmployeeCardWidget extends StatelessWidget {
  final Map<String, dynamic> employee;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onViewSchedule;
  final VoidCallback? onTimeHistory;
  final VoidCallback? onArchive;
  final VoidCallback? onSendMessage;
  final VoidCallback? onExportData;
  final VoidCallback? onResetPin;

  const EmployeeCardWidget({
    Key? key,
    required this.employee,
    this.onTap,
    this.onEdit,
    this.onViewSchedule,
    this.onTimeHistory,
    this.onArchive,
    this.onSendMessage,
    this.onExportData,
    this.onResetPin,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      child: Slidable(
        key: ValueKey(employee['id']),
        startActionPane: ActionPane(
          motion: const ScrollMotion(),
          children: [
            SlidableAction(
              onPressed: (_) => onEdit?.call(),
              backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
              foregroundColor: Colors.white,
              icon: Icons.edit,
              label: 'Modifier',
              borderRadius: BorderRadius.circular(12),
            ),
            SlidableAction(
              onPressed: (_) => onViewSchedule?.call(),
              backgroundColor: AppTheme.getAccentColor(!isDarkMode),
              foregroundColor: Colors.black,
              icon: Icons.schedule,
              label: 'Planning',
              borderRadius: BorderRadius.circular(12),
            ),
            SlidableAction(
              onPressed: (_) => onTimeHistory?.call(),
              backgroundColor: AppTheme.getSuccessColor(!isDarkMode),
              foregroundColor: Colors.white,
              icon: Icons.history,
              label: 'Historique',
              borderRadius: BorderRadius.circular(12),
            ),
          ],
        ),
        endActionPane: ActionPane(
          motion: const ScrollMotion(),
          children: [
            SlidableAction(
              onPressed: (_) => onArchive?.call(),
              backgroundColor: AppTheme.getWarningColor(!isDarkMode),
              foregroundColor: Colors.white,
              icon: Icons.archive,
              label: 'Archiver',
              borderRadius: BorderRadius.circular(12),
            ),
          ],
        ),
        child: GestureDetector(
          onTap: onTap,
          onLongPress: () => _showContextMenu(context),
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Container(
              padding: EdgeInsets.all(4.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Hero(
                        tag: 'employee_${employee['id']}',
                        child: CircleAvatar(
                          radius: 6.w,
                          child: employee['profilePhoto'] != null
                              ? CustomImageWidget(
                                  imageUrl: employee['profilePhoto'] as String,
                                  width: 12.w,
                                  height: 12.w,
                                  fit: BoxFit.cover,
                                )
                              : CustomIconWidget(
                                  iconName: 'person',
                                  color:
                                      Theme.of(context).colorScheme.onPrimary,
                                  size: 6.w,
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
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: 0.5.h),
                            Text(
                              employee['role'] as String,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      _buildStatusIndicator(context),
                    ],
                  ),
                  SizedBox(height: 2.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Heures cette semaine',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                            ),
                            SizedBox(height: 0.5.h),
                            Text(
                              '${employee['weeklyHours']}h',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color:
                                        AppTheme.lightTheme.colorScheme.primary,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Dernière activité',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurfaceVariant,
                                  ),
                            ),
                            SizedBox(height: 0.5.h),
                            Text(
                              employee['lastActivity'] as String,
                              style: Theme.of(context).textTheme.bodySmall,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusIndicator(BuildContext context) {
    final String status = employee['status'] as String;
    Color statusColor;
    IconData statusIcon;

    switch (status.toLowerCase()) {
      case 'actif':
        statusColor = AppTheme.getSuccessColor(
            Theme.of(context).brightness == Brightness.light);
        statusIcon = Icons.check_circle;
        break;
      case 'en pause':
        statusColor = AppTheme.getWarningColor(
            Theme.of(context).brightness == Brightness.light);
        statusIcon = Icons.pause_circle;
        break;
      case 'absent':
        statusColor = Theme.of(context).colorScheme.error;
        statusIcon = Icons.cancel;
        break;
      default:
        statusColor = Theme.of(context).colorScheme.onSurfaceVariant;
        statusIcon = Icons.radio_button_unchecked;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomIconWidget(
            iconName: statusIcon.codePoint.toString(),
            color: statusColor,
            size: 3.w,
          ),
          SizedBox(width: 1.w),
          Text(
            status,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: statusColor,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }

  void _showContextMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .onSurfaceVariant
                    .withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              employee['name'] as String,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            SizedBox(height: 2.h),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'message',
                color: Theme.of(context).colorScheme.primary,
                size: 6.w,
              ),
              title: Text('Envoyer un message'),
              onTap: () {
                Navigator.pop(context);
                onSendMessage?.call();
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'download',
                color: Theme.of(context).colorScheme.primary,
                size: 6.w,
              ),
              title: Text('Exporter les données'),
              onTap: () {
                Navigator.pop(context);
                onExportData?.call();
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'lock_reset',
                color: Theme.of(context).colorScheme.primary,
                size: 6.w,
              ),
              title: Text('Réinitialiser le PIN'),
              onTap: () {
                Navigator.pop(context);
                onResetPin?.call();
              },
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }
}

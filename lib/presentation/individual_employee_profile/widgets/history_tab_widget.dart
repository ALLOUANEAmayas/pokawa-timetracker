import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class HistoryTabWidget extends StatefulWidget {
  final Map<String, dynamic> employee;
  final Function(Map<String, dynamic>) onHistoryUpdate;

  const HistoryTabWidget({
    Key? key,
    required this.employee,
    required this.onHistoryUpdate,
  }) : super(key: key);

  @override
  State<HistoryTabWidget> createState() => _HistoryTabWidgetState();
}

class _HistoryTabWidgetState extends State<HistoryTabWidget> {
  List<Map<String, dynamic>> attendanceHistory = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadAttendanceHistory();
  }

  void _loadAttendanceHistory() {
    // Mock attendance history data
    attendanceHistory = [
      {
        'id': 1,
        'date': '13/09/2024',
        'clockIn': '08:45',
        'clockOut': '17:15',
        'totalHours': '8h30',
        'breakTime': '1h00',
        'overtime': '0h30',
        'notes': 'Arrivé en avance pour préparer l\'ouverture',
        'status': 'completed',
      },
      {
        'id': 2,
        'date': '12/09/2024',
        'clockIn': '09:00',
        'clockOut': '17:00',
        'totalHours': '8h00',
        'breakTime': '1h00',
        'overtime': '0h00',
        'notes': '',
        'status': 'completed',
      },
      {
        'id': 3,
        'date': '11/09/2024',
        'clockIn': '09:15',
        'clockOut': '17:30',
        'totalHours': '8h15',
        'breakTime': '1h00',
        'overtime': '0h15',
        'notes': 'Retard dû aux transports',
        'status': 'completed',
      },
      {
        'id': 4,
        'date': '10/09/2024',
        'clockIn': '08:30',
        'clockOut': '16:30',
        'totalHours': '8h00',
        'breakTime': '1h00',
        'overtime': '0h00',
        'notes': 'Départ anticipé autorisé',
        'status': 'completed',
      },
      {
        'id': 5,
        'date': '09/09/2024',
        'clockIn': '09:00',
        'clockOut': '18:00',
        'totalHours': '9h00',
        'breakTime': '1h00',
        'overtime': '1h00',
        'notes': 'Service prolongé pour événement spécial',
        'status': 'completed',
      },
      {
        'id': 6,
        'date': '08/09/2024',
        'clockIn': '09:00',
        'clockOut': '',
        'totalHours': '',
        'breakTime': '',
        'overtime': '',
        'notes': 'Absence maladie',
        'status': 'absent',
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _refreshHistory,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFilterSection(),
            SizedBox(height: 3.h),
            _buildHistoryList(),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterSection() {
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
            'Filtres',
            style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppTheme.lightTheme.primaryColor,
            ),
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              Expanded(
                child: _buildFilterChip('Cette semaine', true),
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: _buildFilterChip('Ce mois', false),
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: _buildFilterChip('Tout', false),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected) {
    return GestureDetector(
      onTap: () => _applyFilter(label),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 1.5.h, horizontal: 3.w),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.lightTheme.primaryColor
              : AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppTheme.lightTheme.primaryColor
                : AppTheme.lightTheme.colorScheme.outline,
          ),
        ),
        child: Text(
          label,
          style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
            color: isSelected
                ? Colors.white
                : AppTheme.lightTheme.colorScheme.onSurface,
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildHistoryList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Historique des présences',
          style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppTheme.lightTheme.primaryColor,
          ),
        ),
        SizedBox(height: 2.h),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: attendanceHistory.length,
          separatorBuilder: (context, index) => SizedBox(height: 2.h),
          itemBuilder: (context, index) {
            final record = attendanceHistory[index];
            return _buildHistoryCard(record);
          },
        ),
      ],
    );
  }

  Widget _buildHistoryCard(Map<String, dynamic> record) {
    final bool isAbsent = record['status'] == 'absent';
    final bool hasOvertime =
        record['overtime'] != null && record['overtime'] != '0h00';

    return GestureDetector(
      onLongPress: () => _showContextMenu(record),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isAbsent
                ? AppTheme.errorLight.withValues(alpha: 0.3)
                : hasOvertime
                    ? AppTheme.warningLight.withValues(alpha: 0.3)
                    : AppTheme.lightTheme.colorScheme.outline
                        .withValues(alpha: 0.2),
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.lightTheme.colorScheme.shadow,
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(2.w),
                      decoration: BoxDecoration(
                        color: isAbsent
                            ? AppTheme.errorLight.withValues(alpha: 0.1)
                            : AppTheme.lightTheme.primaryColor
                                .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: CustomIconWidget(
                        iconName: isAbsent ? 'cancel' : 'access_time',
                        color: isAbsent
                            ? AppTheme.errorLight
                            : AppTheme.lightTheme.primaryColor,
                        size: 5.w,
                      ),
                    ),
                    SizedBox(width: 3.w),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          record['date'],
                          style: AppTheme.lightTheme.textTheme.titleSmall
                              ?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (!isAbsent) ...[
                          SizedBox(height: 0.5.h),
                          Text(
                            '${record['clockIn']} - ${record['clockOut']}',
                            style: AppTheme.lightTheme.textTheme.bodySmall
                                ?.copyWith(
                              color: AppTheme
                                  .lightTheme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
                if (!isAbsent) ...[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        record['totalHours'],
                        style:
                            AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppTheme.lightTheme.primaryColor,
                        ),
                      ),
                      if (hasOvertime) ...[
                        SizedBox(height: 0.5.h),
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 2.w, vertical: 0.5.h),
                          decoration: BoxDecoration(
                            color: AppTheme.warningLight.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '+${record['overtime']}',
                            style: AppTheme.lightTheme.textTheme.bodySmall
                                ?.copyWith(
                              color: AppTheme.warningLight,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
            if (!isAbsent) ...[
              SizedBox(height: 2.h),
              Row(
                children: [
                  Expanded(
                    child: _buildDetailItem(
                        'Pause', record['breakTime'], 'coffee'),
                  ),
                  SizedBox(width: 4.w),
                  Expanded(
                    child: _buildDetailItem(
                        'Heures sup.', record['overtime'], 'trending_up'),
                  ),
                ],
              ),
            ],
            if (record['notes']?.isNotEmpty == true) ...[
              SizedBox(height: 2.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(3.w),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomIconWidget(
                      iconName: 'note',
                      color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      size: 4.w,
                    ),
                    SizedBox(width: 2.w),
                    Expanded(
                      child: Text(
                        record['notes'],
                        style:
                            AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                          color:
                              AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(String label, String value, String iconName) {
    return Row(
      children: [
        CustomIconWidget(
          iconName: iconName,
          color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
          size: 4.w,
        ),
        SizedBox(width: 2.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              value,
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _refreshHistory() async {
    setState(() {
      isLoading = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      isLoading = false;
    });
  }

  void _applyFilter(String filter) {
    // Apply filter logic here
    setState(() {
      // Update filter state
    });
  }

  void _showContextMenu(Map<String, dynamic> record) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: EdgeInsets.all(4.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12.w,
                height: 0.5.h,
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(height: 3.h),
              Text(
                'Actions pour ${record['date']}',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 3.h),
              _buildContextMenuItem('Modifier les heures', 'edit', () {
                Navigator.pop(context);
                _editTimeEntry(record);
              }),
              _buildContextMenuItem('Ajouter une note', 'note_add', () {
                Navigator.pop(context);
                _addNote(record);
              }),
              _buildContextMenuItem('Voir les détails', 'info', () {
                Navigator.pop(context);
                _showDetails(record);
              }),
              SizedBox(height: 2.h),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContextMenuItem(
      String title, String iconName, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(4.w),
        margin: EdgeInsets.only(bottom: 2.h),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppTheme.lightTheme.colorScheme.outline,
          ),
        ),
        child: Row(
          children: [
            CustomIconWidget(
              iconName: iconName,
              color: AppTheme.lightTheme.primaryColor,
              size: 5.w,
            ),
            SizedBox(width: 4.w),
            Text(
              title,
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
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

  void _editTimeEntry(Map<String, dynamic> record) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Modifier les heures'),
          content:
              Text('Fonctionnalité de modification des heures à implémenter'),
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

  void _addNote(Map<String, dynamic> record) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Ajouter une note'),
          content: TextField(
            decoration: InputDecoration(
              hintText: 'Saisir une note...',
            ),
            maxLines: 3,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Sauvegarder'),
            ),
          ],
        );
      },
    );
  }

  void _showDetails(Map<String, dynamic> record) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Détails du ${record['date']}'),
          content: Text('Affichage détaillé des informations de présence'),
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
}

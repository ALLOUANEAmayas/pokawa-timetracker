import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/employee_header_widget.dart';
import './widgets/history_tab_widget.dart';
import './widgets/personal_info_tab_widget.dart';
import './widgets/photo_edit_dialog_widget.dart';
import './widgets/quick_stats_card_widget.dart';
import './widgets/schedule_tab_widget.dart';

class IndividualEmployeeProfile extends StatefulWidget {
  const IndividualEmployeeProfile({Key? key}) : super(key: key);

  @override
  State<IndividualEmployeeProfile> createState() =>
      _IndividualEmployeeProfileState();
}

class _IndividualEmployeeProfileState extends State<IndividualEmployeeProfile>
    with TickerProviderStateMixin {
  late TabController _tabController;
  bool isOwnerView = true; // Mock owner access

  // Mock employee data
  Map<String, dynamic> employeeData = {
    'id': 1,
    'name': 'Marie Dubois',
    'role': 'Serveuse',
    'photo':
        'https://images.unsplash.com/photo-1494790108755-2616b612b786?w=400&h=400&fit=crop&crop=face',
    'startDate': '15/03/2024',
    'email': 'marie.dubois@pokawa.fr',
    'phone': '+33 6 12 34 56 78',
    'address': '123 Rue de la Paix, 75001 Paris',
    'birthDate': '15/08/1995',
    'hourlyRate': 12.50,
    'contractType': 'CDI',
    'department': 'Service',
    'emergencyContactName': 'Pierre Dubois',
    'emergencyContactPhone': '+33 6 87 65 43 21',
    'emergencyContactRelation': 'Époux',
    'socialSecurityNumber': '2 95 08 75 001 234 56',
    'nationality': 'Française',
    'maritalStatus': 'Mariée',
    'schedule': {
      'Lundi': {'start': '09:00', 'end': '17:00', 'break': '12:00-13:00'},
      'Mardi': {'start': '09:00', 'end': '17:00', 'break': '12:00-13:00'},
      'Mercredi': {'start': '09:00', 'end': '17:00', 'break': '12:00-13:00'},
      'Jeudi': {'start': '09:00', 'end': '17:00', 'break': '12:00-13:00'},
      'Vendredi': {'start': '09:00', 'end': '17:00', 'break': '12:00-13:00'},
      'Samedi': {'start': 'Repos', 'end': '', 'break': ''},
      'Dimanche': {'start': 'Repos', 'end': '', 'break': ''},
    },
  };

  // Mock quick stats data
  Map<String, dynamic> quickStats = {
    'totalHours': 38,
    'overtimeHours': 3,
    'attendanceRate': 95,
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      body: Column(
        children: [
          EmployeeHeaderWidget(
            employee: employeeData,
            onEditPhoto: _showPhotoEditDialog,
          ),
          QuickStatsCardWidget(stats: quickStats),
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                PersonalInfoTabWidget(
                  employee: employeeData,
                  isOwnerView: isOwnerView,
                ),
                ScheduleTabWidget(
                  employee: employeeData,
                  onScheduleUpdate: _updateEmployeeSchedule,
                ),
                HistoryTabWidget(
                  employee: employeeData,
                  onHistoryUpdate: _updateEmployeeHistory,
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: _buildContextualFAB(),
      appBar: AppBar(
        backgroundColor: AppTheme.lightTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: EdgeInsets.all(2.w),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: CustomIconWidget(
              iconName: 'arrow_back',
              color: Colors.white,
              size: 5.w,
            ),
          ),
        ),
        title: Text(
          'Profil employé',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          GestureDetector(
            onTap: _showExportOptions,
            child: Container(
              margin: EdgeInsets.all(2.w),
              padding: EdgeInsets.all(2.w),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: CustomIconWidget(
                iconName: 'file_download',
                color: Colors.white,
                size: 5.w,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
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
      child: TabBar(
        controller: _tabController,
        labelColor: AppTheme.lightTheme.primaryColor,
        unselectedLabelColor: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
        indicatorColor: AppTheme.lightTheme.primaryColor,
        indicatorWeight: 3,
        indicatorSize: TabBarIndicatorSize.label,
        labelStyle: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle:
            AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w400,
        ),
        tabs: const [
          Tab(text: 'Personnel'),
          Tab(text: 'Planning'),
          Tab(text: 'Historique'),
        ],
      ),
    );
  }

  Widget _buildContextualFAB() {
    String label;
    IconData icon;
    VoidCallback onPressed;

    switch (_tabController.index) {
      case 0: // Personal tab
        label = 'Modifier';
        icon = Icons.edit;
        onPressed = _editPersonalInfo;
        break;
      case 1: // Schedule tab
        label = 'Planning';
        icon = Icons.add_alarm;
        onPressed = _addSchedule;
        break;
      case 2: // History tab
        label = 'Saisie';
        icon = Icons.add_circle;
        onPressed = _manualEntry;
        break;
      default:
        label = 'Action';
        icon = Icons.add;
        onPressed = () {};
    }

    return FloatingActionButton.extended(
      onPressed: onPressed,
      backgroundColor: AppTheme.lightTheme.colorScheme.tertiary,
      foregroundColor: Colors.black,
      label: Text(
        label,
        style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: Colors.black,
        ),
      ),
      icon: CustomIconWidget(
        iconName: icon.toString().split('.').last,
        color: Colors.black,
        size: 5.w,
      ),
    );
  }

  void _showPhotoEditDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return PhotoEditDialogWidget(
          currentPhotoUrl: employeeData['photo'] ?? '',
          onPhotoUpdated: (String newPhotoUrl) {
            setState(() {
              employeeData['photo'] = newPhotoUrl;
            });
          },
        );
      },
    );
  }

  void _updateEmployeeSchedule(Map<String, dynamic> scheduleData) {
    setState(() {
      employeeData.addAll(scheduleData);
    });
  }

  void _updateEmployeeHistory(Map<String, dynamic> historyData) {
    setState(() {
      employeeData.addAll(historyData);
    });
  }

  void _editPersonalInfo() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Modifier les informations'),
          content: Text(
              'Fonctionnalité de modification des informations personnelles à implémenter'),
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

  void _addSchedule() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Ajouter au planning'),
          content: Text(
              'Fonctionnalité d\'ajout de créneaux au planning à implémenter'),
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

  void _manualEntry() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Saisie manuelle'),
          content: Text(
              'Fonctionnalité de saisie manuelle des heures à implémenter'),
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

  void _showExportOptions() {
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
                'Options d\'export',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 3.h),
              _buildExportOption(
                'Exporter le profil (PDF)',
                'picture_as_pdf',
                () {
                  Navigator.pop(context);
                  _exportProfile();
                },
              ),
              _buildExportOption(
                'Exporter l\'historique (CSV)',
                'table_chart',
                () {
                  Navigator.pop(context);
                  _exportHistory();
                },
              ),
              SizedBox(height: 2.h),
            ],
          ),
        );
      },
    );
  }

  Widget _buildExportOption(String title, String iconName, VoidCallback onTap) {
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

  void _exportProfile() {
    // Mock export functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Profil exporté avec succès'),
        backgroundColor: AppTheme.successLight,
      ),
    );
  }

  void _exportHistory() {
    // Mock export functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Historique exporté avec succès'),
        backgroundColor: AppTheme.successLight,
      ),
    );
  }
}

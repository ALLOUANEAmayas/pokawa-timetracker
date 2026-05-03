import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../services/employee_service.dart';
import '../../services/time_entry_service.dart';
import '../../models/employee_model.dart';
import '../../models/time_entry_model.dart';
import './widgets/attendance_summary_card.dart';
import './widgets/daily_totals_card.dart';
import './widgets/employee_status_card.dart';

class DashboardOverviewDB extends StatefulWidget {
  const DashboardOverviewDB({Key? key}) : super(key: key);

  @override
  State<DashboardOverviewDB> createState() => _DashboardOverviewDBState();
}

class _DashboardOverviewDBState extends State<DashboardOverviewDB> {
  final EmployeeService _employeeService = EmployeeService();
  final TimeEntryService _timeEntryService = TimeEntryService();

  bool _isLoading = true;
  List<TimeEntryModel> _todaysEntries = [];
  Map<String, dynamic> _dailyStats = {};
  List<EmployeeModel> _activeEmployees = [];

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final entries = await _timeEntryService.getTodaysTimeEntries();
      final stats = await _timeEntryService.getDailyStats(DateTime.now());
      final employees = await _employeeService.getActiveEmployees();

      setState(() {
        _todaysEntries = entries;
        _dailyStats = stats;
        _activeEmployees = employees;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur de chargement: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      appBar: AppBar(
        title: Text('Dashboard POKAWA'),
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        foregroundColor: AppTheme.lightTheme.colorScheme.onPrimary,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loadDashboardData,
          ),
        ],
      ),
      drawer: _buildDrawer(),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadDashboardData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bienvenue',
                      style: AppTheme.lightTheme.textTheme.headlineSmall,
                    ),
                    SizedBox(height: 1.h),
                    Text(
                      'Tableau de bord du ${_formatDate(DateTime.now())}',
                      style: AppTheme.lightTheme.textTheme.bodyMedium,
                    ),
                    SizedBox(height: 3.h),

                    // Daily Totals
                    DailyTotalsCard(
                      totalHours: (_dailyStats['total_hours'] ?? 0.0).toDouble(),
                      overtimeHours: 0.0,
                      estimatedPayroll: 0.0,
                    ),

                    SizedBox(height: 3.h),

                    // Attendance Summary
                    AttendanceSummaryCard(
                      totalEmployees: _activeEmployees.length,
                      presentEmployees: (_dailyStats['clocked_in'] ?? 0) as int,
                      absentEmployees: _activeEmployees.length - ((_dailyStats['clocked_in'] ?? 0) as int),
                      lastUpdated: DateTime.now(),
                    ),

                    SizedBox(height: 3.h),

                    // Active Employees Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Employés actifs aujourd\'hui',
                          style: AppTheme.lightTheme.textTheme.titleMedium,
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.pushNamed(
                                context, AppRoutes.employeeManagement);
                          },
                          child: Text('Voir tous'),
                        ),
                      ],
                    ),

                    SizedBox(height: 2.h),

                    // Today's Employee Status Cards
                    if (_todaysEntries.isEmpty)
                      Container(
                        padding: EdgeInsets.all(4.w),
                        decoration: BoxDecoration(
                          color: AppTheme
                              .lightTheme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Column(
                            children: [
                              Icon(
                                Icons.people_outline,
                                size: 48,
                                color: AppTheme
                                    .lightTheme.colorScheme.onSurfaceVariant,
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                'Aucun employé pointé aujourd\'hui',
                                style:
                                    AppTheme.lightTheme.textTheme.titleMedium,
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: _todaysEntries.length,
                        itemBuilder: (context, index) {
                          final entry = _todaysEntries[index];
                          return EmployeeStatusCard(
                            employee: {
                              'name': entry.employeeFullName,
                              'position': entry.employeePosition ?? 'Employé',
                              'status': _getStatusText(entry.status),
                              'clockInTime': entry.clockIn,
                              'profileImage': entry.employeePhotoUrl,
                              'hoursWorked': (entry.totalHours ?? 0.0).toStringAsFixed(1),
                            },
                            onTap: () {},
                            onViewDetails: () {},
                            onManualEntry: () {},
                            onSendReminder: () {},
                          );
                        },
                      ),

                    SizedBox(height: 4.h),

                    // Quick Actions
                    Text(
                      'Actions rapides',
                      style: AppTheme.lightTheme.textTheme.titleMedium,
                    ),

                    SizedBox(height: 2.h),

                    GridView.count(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 2.w,
                      crossAxisSpacing: 2.w,
                      childAspectRatio: 1.5,
                      children: [
                        _buildQuickActionCard(
                          'Gestion employés',
                          Icons.people,
                          () => Navigator.pushNamed(
                              context, AppRoutes.employeeManagement),
                        ),
                        _buildQuickActionCard(
                          'Rapports',
                          Icons.bar_chart,
                          () =>
                              Navigator.pushNamed(context, AppRoutes.timeReports),
                        ),
                        _buildQuickActionCard(
                          'Pointage',
                          Icons.access_time,
                          () => Navigator.pushNamed(
                              context, AppRoutes.employeeClockInOut),
                        ),
                        _buildQuickActionCard(
                          'Paramètres',
                          Icons.settings,
                          () => ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('À venir')),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildQuickActionCard(
      String title, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 40,
              color: AppTheme.lightTheme.colorScheme.primary,
            ),
            SizedBox(height: 1.h),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTheme.lightTheme.textTheme.titleSmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.primary,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  'POKAWA',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Time Tracker',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          ListTile(
            leading: Icon(Icons.dashboard),
            title: Text('Dashboard'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: Icon(Icons.access_time),
            title: Text('Pointage'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.employeeClockInOut);
            },
          ),
          ListTile(
            leading: Icon(Icons.people),
            title: Text('Gestion employés'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.employeeManagement);
            },
          ),
          ListTile(
            leading: Icon(Icons.bar_chart),
            title: Text('Rapports'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.timeReports);
            },
          ),
          Divider(),
          ListTile(
            leading: Icon(Icons.logout),
            title: Text('Déconnexion'),
            onTap: () {
              Navigator.pushReplacementNamed(context, AppRoutes.biometricLogin);
            },
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'janvier',
      'février',
      'mars',
      'avril',
      'mai',
      'juin',
      'juillet',
      'août',
      'septembre',
      'octobre',
      'novembre',
      'décembre'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'clocked_in':
        return 'Pointé';
      case 'on_break':
        return 'En pause';
      case 'clocked_out':
        return 'Sorti';
      default:
        return status;
    }
  }
}

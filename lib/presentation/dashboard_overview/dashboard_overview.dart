import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/alert_banner.dart';
import './widgets/attendance_summary_card.dart';
import './widgets/daily_totals_card.dart';
import './widgets/employee_status_card.dart';
import './widgets/quick_clock_in_modal.dart';

class DashboardOverview extends StatefulWidget {
  const DashboardOverview({Key? key}) : super(key: key);

  @override
  State<DashboardOverview> createState() => _DashboardOverviewState();
}

class _DashboardOverviewState extends State<DashboardOverview>
    with TickerProviderStateMixin {
  late TabController _tabController;
  DateTime _lastUpdated = DateTime.now();
  bool _isRefreshing = false;
  bool _showOvertimeAlert = true;
  bool _showBreakAlert = true;

  // Mock data for employees
  final List<Map<String, dynamic>> _employees = [
    {
      "id": 1,
      "name": "Marie Dubois",
      "position": "Serveuse",
      "status": "clocked_in",
      "hoursWorked": "6.5",
      "profileImage":
          "https://images.pexels.com/photos/774909/pexels-photo-774909.jpeg?auto=compress&cs=tinysrgb&w=400",
      "clockInTime": "08:30",
      "hourlyRate": 12.50,
    },
    {
      "id": 2,
      "name": "Jean Martin",
      "position": "Cuisinier",
      "status": "clocked_in",
      "hoursWorked": "7.2",
      "profileImage":
          "https://images.pexels.com/photos/1222271/pexels-photo-1222271.jpeg?auto=compress&cs=tinysrgb&w=400",
      "clockInTime": "08:00",
      "hourlyRate": 15.00,
    },
    {
      "id": 3,
      "name": "Sophie Laurent",
      "position": "Manager",
      "status": "clocked_in",
      "hoursWorked": "8.0",
      "profileImage":
          "https://images.pexels.com/photos/1239291/pexels-photo-1239291.jpeg?auto=compress&cs=tinysrgb&w=400",
      "clockInTime": "07:30",
      "hourlyRate": 18.00,
    },
    {
      "id": 4,
      "name": "Pierre Moreau",
      "position": "Barista",
      "status": "clocked_out",
      "hoursWorked": "0.0",
      "profileImage":
          "https://images.pexels.com/photos/1681010/pexels-photo-1681010.jpeg?auto=compress&cs=tinysrgb&w=400",
      "clockInTime": "",
      "hourlyRate": 11.50,
    },
    {
      "id": 5,
      "name": "Emma Bernard",
      "position": "Caissière",
      "status": "clocked_in",
      "hoursWorked": "5.8",
      "profileImage":
          "https://images.pexels.com/photos/1130626/pexels-photo-1130626.jpeg?auto=compress&cs=tinysrgb&w=400",
      "clockInTime": "09:00",
      "hourlyRate": 12.00,
    },
    {
      "id": 6,
      "name": "Lucas Petit",
      "position": "Aide-cuisinier",
      "status": "clocked_out",
      "hoursWorked": "0.0",
      "profileImage":
          "https://images.pexels.com/photos/1043471/pexels-photo-1043471.jpeg?auto=compress&cs=tinysrgb&w=400",
      "clockInTime": "",
      "hourlyRate": 10.50,
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _startAutoRefresh();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _startAutoRefresh() {
    Future.delayed(const Duration(seconds: 30), () {
      if (mounted) {
        _refreshData(showToast: false);
        _startAutoRefresh();
      }
    });
  }

  Future<void> _refreshData({bool showToast = true}) async {
    if (_isRefreshing) return;

    setState(() {
      _isRefreshing = true;
    });

    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _lastUpdated = DateTime.now();
      _isRefreshing = false;
    });

    if (showToast) {
      Fluttertoast.showToast(
        msg: "Données mises à jour",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
      );
    }
  }

  int get _presentEmployees =>
      _employees.where((e) => e['status'] == 'clocked_in').length;

  int get _absentEmployees =>
      _employees.where((e) => e['status'] == 'clocked_out').length;

  double get _totalHours => _employees.fold(
      0.0, (sum, e) => sum + double.parse(e['hoursWorked'] as String));

  double get _overtimeHours => _employees.fold(0.0, (sum, e) {
        final hours = double.parse(e['hoursWorked'] as String);
        return sum + (hours > 8 ? hours - 8 : 0);
      });

  double get _estimatedPayroll => _employees.fold(0.0, (sum, e) {
        final hours = double.parse(e['hoursWorked'] as String);
        final rate = e['hourlyRate'] as double;
        return sum + (hours * rate);
      });

  void _handleEmployeeTap(Map<String, dynamic> employee) {
    Navigator.pushNamed(context, '/individual-employee-profile',
        arguments: employee);
  }

  void _handleViewDetails(Map<String, dynamic> employee) {
    Navigator.pushNamed(context, '/individual-employee-profile',
        arguments: employee);
  }

  void _handleManualEntry(Map<String, dynamic> employee) {
    Navigator.pushNamed(context, '/employee-clock-in-out', arguments: employee);
  }

  void _handleSendReminder(Map<String, dynamic> employee) {
    Fluttertoast.showToast(
      msg: "Rappel envoyé à ${employee['name']}",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
    );
  }

  void _handleQuickClockIn(String employeeName) {
    Fluttertoast.showToast(
      msg: "$employeeName a été pointé avec succès",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
    );
  }

  void _showQuickClockInModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => QuickClockInModal(
        onClockIn: _handleQuickClockIn,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        foregroundColor: AppTheme.lightTheme.colorScheme.onPrimary,
        elevation: 2,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "POKAWA TimeTracker",
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              "${DateTime.now().day.toString().padLeft(2, '0')}/${DateTime.now().month.toString().padLeft(2, '0')}/${DateTime.now().year}",
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onPrimary
                    .withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: EdgeInsets.only(right: 4.w),
            child: Row(
              children: [
                if (_isRefreshing)
                  SizedBox(
                    width: 4.w,
                    height: 4.w,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppTheme.lightTheme.colorScheme.onPrimary,
                      ),
                    ),
                  )
                else
                  Container(
                    width: 2.w,
                    height: 2.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.getSuccessColor(true),
                    ),
                  ),
                SizedBox(width: 2.w),
                Text(
                  "Sync",
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onPrimary
                        .withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.lightTheme.colorScheme.onPrimary,
          unselectedLabelColor:
              AppTheme.lightTheme.colorScheme.onPrimary.withValues(alpha: 0.7),
          indicatorColor: AppTheme.lightTheme.colorScheme.onPrimary,
          tabs: const [
            Tab(text: "Tableau"),
            Tab(text: "Employés"),
            Tab(text: "Rapports"),
            Tab(text: "Réglages"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Dashboard Tab
          RefreshIndicator(
            onRefresh: _refreshData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  SizedBox(height: 2.h),
                  // Attendance Summary
                  AttendanceSummaryCard(
                    totalEmployees: _employees.length,
                    presentEmployees: _presentEmployees,
                    absentEmployees: _absentEmployees,
                    lastUpdated: _lastUpdated,
                  ),
                  // Alert Banners
                  if (_showOvertimeAlert)
                    AlertBanner(
                      message: "Jean Martin dépasse 8h de travail aujourd'hui",
                      type: "overtime",
                      onTap: () => _handleViewDetails(_employees[1]),
                      onDismiss: () =>
                          setState(() => _showOvertimeAlert = false),
                    ),
                  if (_showBreakAlert)
                    AlertBanner(
                      message: "Sophie Laurent n'a pas pris de pause depuis 4h",
                      type: "break",
                      onTap: () => _handleViewDetails(_employees[2]),
                      onDismiss: () => setState(() => _showBreakAlert = false),
                    ),
                  // Employee Status Cards
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _employees.length,
                    itemBuilder: (context, index) {
                      final employee = _employees[index];
                      return EmployeeStatusCard(
                        employee: employee,
                        onTap: () => _handleEmployeeTap(employee),
                        onViewDetails: () => _handleViewDetails(employee),
                        onManualEntry: () => _handleManualEntry(employee),
                        onSendReminder: () => _handleSendReminder(employee),
                      );
                    },
                  ),
                  // Daily Totals
                  DailyTotalsCard(
                    totalHours: _totalHours,
                    overtimeHours: _overtimeHours,
                    estimatedPayroll: _estimatedPayroll,
                  ),
                  SizedBox(height: 10.h),
                ],
              ),
            ),
          ),
          // Employees Tab
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomIconWidget(
                  iconName: 'people',
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 48,
                ),
                SizedBox(height: 2.h),
                Text(
                  "Gestion des employés",
                  style: AppTheme.lightTheme.textTheme.titleLarge,
                ),
                SizedBox(height: 1.h),
                ElevatedButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, '/employee-management'),
                  child: const Text("Accéder"),
                ),
              ],
            ),
          ),
          // Reports Tab
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomIconWidget(
                  iconName: 'assessment',
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 48,
                ),
                SizedBox(height: 2.h),
                Text(
                  "Rapports de temps",
                  style: AppTheme.lightTheme.textTheme.titleLarge,
                ),
                SizedBox(height: 1.h),
                ElevatedButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, '/time-reports'),
                  child: const Text("Voir rapports"),
                ),
              ],
            ),
          ),
          // Settings Tab
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomIconWidget(
                  iconName: 'settings',
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 48,
                ),
                SizedBox(height: 2.h),
                Text(
                  "Paramètres",
                  style: AppTheme.lightTheme.textTheme.titleLarge,
                ),
                SizedBox(height: 1.h),
                ElevatedButton(
                  onPressed: () =>
                      Navigator.pushNamed(context, '/biometric-login-screen'),
                  child: const Text("Connexion biométrique"),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: _tabController.index == 0
          ? FloatingActionButton.extended(
              onPressed: _showQuickClockInModal,
              backgroundColor: AppTheme.getAccentColor(true),
              foregroundColor: Colors.black,
              icon: CustomIconWidget(
                iconName: 'add',
                color: Colors.black,
                size: 24,
              ),
              label: const Text(
                "Pointer",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
            )
          : null,
    );
  }
}

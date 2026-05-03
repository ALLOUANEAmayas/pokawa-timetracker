
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/date_range_selector_widget.dart';
import './widgets/employee_filter_chips_widget.dart';
import './widgets/employee_time_list_widget.dart';
import './widgets/summary_metrics_widget.dart';
import './widgets/weekly_trends_chart_widget.dart';

class TimeReports extends StatefulWidget {
  const TimeReports({Key? key}) : super(key: key);

  @override
  State<TimeReports> createState() => _TimeReportsState();
}

class _TimeReportsState extends State<TimeReports>
    with TickerProviderStateMixin {
  late TabController _tabController;
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 7));
  DateTime _endDate = DateTime.now();
  String _selectedFilter = 'all';
  bool _isLoading = false;
  bool _isRefreshing = false;

  // Mock data for employees
  final List<Map<String, dynamic>> _employeesData = [
    {
      "id": 1,
      "name": "Marie Dubois",
      "position": "Chef de cuisine",
      "avatar":
          "https://images.unsplash.com/photo-1494790108755-2616b612b786?w=150&h=150&fit=crop&crop=face",
      "totalHours": 42.5,
      "overtimeHours": 2.5,
      "attendanceRate": 1.0,
      "lateArrivals": 0,
      "dailyHours": [
        {
          "date": DateTime.now().subtract(const Duration(days: 6)),
          "hours": 8.0,
          "breakTime": 1.0,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now().subtract(const Duration(days: 5)),
          "hours": 8.5,
          "breakTime": 1.0,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now().subtract(const Duration(days: 4)),
          "hours": 8.0,
          "breakTime": 1.0,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now().subtract(const Duration(days: 3)),
          "hours": 9.0,
          "breakTime": 1.0,
          "isManualAdjustment": true,
        },
        {
          "date": DateTime.now().subtract(const Duration(days: 2)),
          "hours": 8.0,
          "breakTime": 1.0,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now().subtract(const Duration(days: 1)),
          "hours": 9.0,
          "breakTime": 1.0,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now(),
          "hours": 2.0,
          "breakTime": 0.0,
          "isManualAdjustment": false,
        },
      ],
    },
    {
      "id": 2,
      "name": "Pierre Martin",
      "position": "Serveur",
      "avatar":
          "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=150&h=150&fit=crop&crop=face",
      "totalHours": 38.0,
      "overtimeHours": 0.0,
      "attendanceRate": 0.95,
      "lateArrivals": 1,
      "dailyHours": [
        {
          "date": DateTime.now().subtract(const Duration(days: 6)),
          "hours": 7.5,
          "breakTime": 0.5,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now().subtract(const Duration(days: 5)),
          "hours": 8.0,
          "breakTime": 0.5,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now().subtract(const Duration(days: 4)),
          "hours": 7.0,
          "breakTime": 0.5,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now().subtract(const Duration(days: 3)),
          "hours": 8.0,
          "breakTime": 0.5,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now().subtract(const Duration(days: 2)),
          "hours": 7.5,
          "breakTime": 0.5,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now().subtract(const Duration(days: 1)),
          "hours": 0.0,
          "breakTime": 0.0,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now(),
          "hours": 0.0,
          "breakTime": 0.0,
          "isManualAdjustment": false,
        },
      ],
    },
    {
      "id": 3,
      "name": "Sophie Laurent",
      "position": "Caissière",
      "avatar":
          "https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=150&h=150&fit=crop&crop=face",
      "totalHours": 35.0,
      "overtimeHours": 0.0,
      "attendanceRate": 1.0,
      "lateArrivals": 0,
      "dailyHours": [
        {
          "date": DateTime.now().subtract(const Duration(days: 6)),
          "hours": 7.0,
          "breakTime": 0.5,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now().subtract(const Duration(days: 5)),
          "hours": 7.0,
          "breakTime": 0.5,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now().subtract(const Duration(days: 4)),
          "hours": 7.0,
          "breakTime": 0.5,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now().subtract(const Duration(days: 3)),
          "hours": 7.0,
          "breakTime": 0.5,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now().subtract(const Duration(days: 2)),
          "hours": 7.0,
          "breakTime": 0.5,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now().subtract(const Duration(days: 1)),
          "hours": 0.0,
          "breakTime": 0.0,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now(),
          "hours": 0.0,
          "breakTime": 0.0,
          "isManualAdjustment": false,
        },
      ],
    },
    {
      "id": 4,
      "name": "Lucas Moreau",
      "position": "Commis de cuisine",
      "avatar":
          "https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?w=150&h=150&fit=crop&crop=face",
      "totalHours": 40.0,
      "overtimeHours": 5.0,
      "attendanceRate": 0.9,
      "lateArrivals": 2,
      "dailyHours": [
        {
          "date": DateTime.now().subtract(const Duration(days: 6)),
          "hours": 8.0,
          "breakTime": 1.0,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now().subtract(const Duration(days: 5)),
          "hours": 9.0,
          "breakTime": 1.0,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now().subtract(const Duration(days: 4)),
          "hours": 8.5,
          "breakTime": 1.0,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now().subtract(const Duration(days: 3)),
          "hours": 9.5,
          "breakTime": 1.0,
          "isManualAdjustment": true,
        },
        {
          "date": DateTime.now().subtract(const Duration(days: 2)),
          "hours": 5.0,
          "breakTime": 0.5,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now().subtract(const Duration(days: 1)),
          "hours": 0.0,
          "breakTime": 0.0,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now(),
          "hours": 0.0,
          "breakTime": 0.0,
          "isManualAdjustment": false,
        },
      ],
    },
    {
      "id": 5,
      "name": "Emma Rousseau",
      "position": "Serveuse",
      "avatar":
          "https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=150&h=150&fit=crop&crop=face",
      "totalHours": 32.0,
      "overtimeHours": 0.0,
      "attendanceRate": 1.0,
      "lateArrivals": 0,
      "dailyHours": [
        {
          "date": DateTime.now().subtract(const Duration(days: 6)),
          "hours": 6.0,
          "breakTime": 0.5,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now().subtract(const Duration(days: 5)),
          "hours": 6.5,
          "breakTime": 0.5,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now().subtract(const Duration(days: 4)),
          "hours": 6.0,
          "breakTime": 0.5,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now().subtract(const Duration(days: 3)),
          "hours": 6.5,
          "breakTime": 0.5,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now().subtract(const Duration(days: 2)),
          "hours": 7.0,
          "breakTime": 0.5,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now().subtract(const Duration(days: 1)),
          "hours": 0.0,
          "breakTime": 0.0,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now(),
          "hours": 0.0,
          "breakTime": 0.0,
          "isManualAdjustment": false,
        },
      ],
    },
    {
      "id": 6,
      "name": "Thomas Bernard",
      "position": "Manager",
      "avatar":
          "https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=150&h=150&fit=crop&crop=face",
      "totalHours": 45.0,
      "overtimeHours": 5.0,
      "attendanceRate": 1.0,
      "lateArrivals": 0,
      "dailyHours": [
        {
          "date": DateTime.now().subtract(const Duration(days: 6)),
          "hours": 9.0,
          "breakTime": 1.0,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now().subtract(const Duration(days: 5)),
          "hours": 9.0,
          "breakTime": 1.0,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now().subtract(const Duration(days: 4)),
          "hours": 8.0,
          "breakTime": 1.0,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now().subtract(const Duration(days: 3)),
          "hours": 9.5,
          "breakTime": 1.0,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now().subtract(const Duration(days: 2)),
          "hours": 9.5,
          "breakTime": 1.0,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now().subtract(const Duration(days: 1)),
          "hours": 0.0,
          "breakTime": 0.0,
          "isManualAdjustment": false,
        },
        {
          "date": DateTime.now(),
          "hours": 0.0,
          "breakTime": 0.0,
          "isManualAdjustment": false,
        },
      ],
    },
  ];

  // Mock data for weekly trends
  final List<Map<String, dynamic>> _weeklyTrendsData = [
    {
      "weekLabel": "S1",
      "totalHours": 180.0,
      "overtimeHours": 8.0,
      "attendanceRate": 0.95,
    },
    {
      "weekLabel": "S2",
      "totalHours": 195.0,
      "overtimeHours": 12.0,
      "attendanceRate": 0.92,
    },
    {
      "weekLabel": "S3",
      "totalHours": 175.0,
      "overtimeHours": 5.0,
      "attendanceRate": 0.98,
    },
    {
      "weekLabel": "S4",
      "totalHours": 210.0,
      "overtimeHours": 15.0,
      "attendanceRate": 0.90,
    },
    {
      "weekLabel": "S5",
      "totalHours": 192.5,
      "overtimeHours": 12.5,
      "attendanceRate": 0.96,
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this, initialIndex: 0);
    _loadReportData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadReportData() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate API call
    await Future.delayed(const Duration(milliseconds: 1500));

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _refreshData() async {
    setState(() {
      _isRefreshing = true;
    });

    // Simulate refresh
    await Future.delayed(const Duration(milliseconds: 1000));

    setState(() {
      _isRefreshing = false;
    });
  }

  void _onDateRangeChanged(DateTime startDate, DateTime endDate) {
    setState(() {
      _startDate = startDate;
      _endDate = endDate;
    });
    _loadReportData();
  }

  void _onFilterChanged(String filter) {
    setState(() {
      _selectedFilter = filter;
    });
  }

  void _onEmployeeTap(Map<String, dynamic> employee) {
    Navigator.pushNamed(
      context,
      '/individual-employee-profile',
      arguments: employee,
    );
  }

  Future<void> _exportData() async {
    try {
      final reportData = _generateReportData();
      final csvContent = _generateCSVContent(reportData);

      await Share.share(
        csvContent,
        subject: 'Rapport de temps POKAWA - ${_formatDateRange()}',
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de l\'export: ${e.toString()}'),
          backgroundColor: AppTheme.lightTheme.colorScheme.error,
        ),
      );
    }
  }

  Map<String, dynamic> _generateReportData() {
    final totalHours = _employeesData.fold<double>(
      0.0,
      (sum, employee) => sum + (employee['totalHours'] as double),
    );

    final totalOvertimeHours = _employeesData.fold<double>(
      0.0,
      (sum, employee) => sum + (employee['overtimeHours'] as double),
    );

    final averageAttendanceRate = _employeesData.fold<double>(
          0.0,
          (sum, employee) => sum + (employee['attendanceRate'] as double),
        ) /
        _employeesData.length;

    final estimatedPayroll = totalHours * 15.0; // 15€/hour base rate

    return {
      'totalHours': totalHours,
      'overtimeHours': totalOvertimeHours,
      'estimatedPayroll': estimatedPayroll,
      'attendanceRate': averageAttendanceRate,
      'employees': _employeesData,
      'dateRange':
          '${_startDate.day}/${_startDate.month}/${_startDate.year} - ${_endDate.day}/${_endDate.month}/${_endDate.year}',
    };
  }

  String _generateCSVContent(Map<String, dynamic> reportData) {
    final buffer = StringBuffer();

    // Header
    buffer.writeln('Rapport de temps POKAWA');
    buffer.writeln('Période: ${reportData['dateRange']}');
    buffer.writeln(
        'Généré le: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}');
    buffer.writeln('');

    // Summary
    buffer.writeln('RÉSUMÉ');
    buffer.writeln(
        'Heures totales,${(reportData['totalHours'] as double).toStringAsFixed(1)}');
    buffer.writeln(
        'Heures supplémentaires,${(reportData['overtimeHours'] as double).toStringAsFixed(1)}');
    buffer.writeln(
        'Coût estimé,${(reportData['estimatedPayroll'] as double).toStringAsFixed(0)}€');
    buffer.writeln(
        'Taux de présence,${((reportData['attendanceRate'] as double) * 100).toStringAsFixed(1)}%');
    buffer.writeln('');

    // Employee details
    buffer.writeln('DÉTAIL PAR EMPLOYÉ');
    buffer
        .writeln('Nom,Poste,Heures totales,Heures sup.,Taux présence,Retards');

    for (final employee
        in reportData['employees'] as List<Map<String, dynamic>>) {
      buffer.writeln(
          '${employee['name']},${employee['position']},${(employee['totalHours'] as double).toStringAsFixed(1)},${(employee['overtimeHours'] as double).toStringAsFixed(1)},${((employee['attendanceRate'] as double) * 100).toStringAsFixed(1)}%,${employee['lateArrivals']}');
    }

    return buffer.toString();
  }

  String _formatDateRange() {
    return '${_startDate.day}/${_startDate.month}/${_startDate.year} - ${_endDate.day}/${_endDate.month}/${_endDate.year}';
  }

  @override
  Widget build(BuildContext context) {
    final reportData = _generateReportData();

    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: _buildAppBar(),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        color: AppTheme.lightTheme.primaryColor,
        child: Column(
          children: [
            _buildTabBar(),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildReportsTab(reportData),
                  _buildChartsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(
        'Rapports de temps',
        style: AppTheme.lightTheme.appBarTheme.titleTextStyle,
      ),
      backgroundColor: AppTheme.lightTheme.appBarTheme.backgroundColor,
      foregroundColor: AppTheme.lightTheme.appBarTheme.foregroundColor,
      elevation: AppTheme.lightTheme.appBarTheme.elevation,
      actions: [
        IconButton(
          onPressed: _exportData,
          icon: CustomIconWidget(
            iconName: 'share',
            color: AppTheme.lightTheme.appBarTheme.foregroundColor!,
            size: 24,
          ),
          tooltip: 'Exporter les données',
        ),
        IconButton(
          onPressed: () => Navigator.pushNamed(context, '/dashboard-overview'),
          icon: CustomIconWidget(
            iconName: 'dashboard',
            color: AppTheme.lightTheme.appBarTheme.foregroundColor!,
            size: 24,
          ),
          tooltip: 'Tableau de bord',
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: AppTheme.lightTheme.colorScheme.surface,
      child: TabBar(
        controller: _tabController,
        labelColor: AppTheme.lightTheme.tabBarTheme.labelColor,
        unselectedLabelColor:
            AppTheme.lightTheme.tabBarTheme.unselectedLabelColor,
        indicatorColor: AppTheme.lightTheme.tabBarTheme.indicatorColor,
        labelStyle: AppTheme.lightTheme.tabBarTheme.labelStyle,
        unselectedLabelStyle:
            AppTheme.lightTheme.tabBarTheme.unselectedLabelStyle,
        tabs: const [
          Tab(text: 'Rapports'),
          Tab(text: 'Graphiques'),
        ],
      ),
    );
  }

  Widget _buildReportsTab(Map<String, dynamic> reportData) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 2.h),
          DateRangeSelectorWidget(
            onDateRangeChanged: _onDateRangeChanged,
            initialStartDate: _startDate,
            initialEndDate: _endDate,
          ),
          SizedBox(height: 2.h),
          SummaryMetricsWidget(
            totalHours: reportData['totalHours'] as double,
            overtimeHours: reportData['overtimeHours'] as double,
            estimatedPayroll: reportData['estimatedPayroll'] as double,
            attendanceRate: reportData['attendanceRate'] as double,
            isLoading: _isLoading || _isRefreshing,
          ),
          SizedBox(height: 2.h),
          EmployeeFilterChipsWidget(
            selectedFilter: _selectedFilter,
            onFilterChanged: _onFilterChanged,
          ),
          SizedBox(height: 2.h),
          EmployeeTimeListWidget(
            employees: _employeesData,
            selectedFilter: _selectedFilter,
            startDate: _startDate,
            endDate: _endDate,
            onEmployeeTap: _onEmployeeTap,
          ),
          SizedBox(height: 4.h),
        ],
      ),
    );
  }

  Widget _buildChartsTab() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Column(
        children: [
          SizedBox(height: 2.h),
          WeeklyTrendsChartWidget(
            weeklyData: _weeklyTrendsData,
            isLoading: _isLoading || _isRefreshing,
          ),
          SizedBox(height: 4.h),
        ],
      ),
    );
  }
}
